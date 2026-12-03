import { randomBytes } from "crypto";
import { prisma } from "../lib/prisma";
import { sha256Hex } from "../lib/hash";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";
import { NaoEncontradoError } from "../lib/erros";

const JANELA_ONLINE_MS = 5 * 60 * 1000;

function calcularStatus(ultimoAcessoEm: Date | null): "online" | "offline" {
  if (!ultimoAcessoEm) return "offline";
  return Date.now() - ultimoAcessoEm.getTime() <= JANELA_ONLINE_MS ? "online" : "offline";
}

export async function parear(
  responsavelId: number,
  criancaId: number,
  dados: { apelido?: string }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  const tokenPlano = randomBytes(32).toString("base64url");

  const dispositivo = await prisma.dispositivo.create({
    data: {
      criancaId,
      tokenHash: sha256Hex(tokenPlano),
      apelido: dados.apelido,
    },
  });

  // O token em texto puro só existe nesta resposta — a partir daqui a API
  // guarda apenas o hash (Seção 5.2). O ESP32 deve gravá-lo no NVS agora.
  // qrData é o mesmo token, só pensado para virar um QR na tela de pareamento
  // — não é um segundo credencial, então não abre nenhuma superfície nova.
  return {
    id: dispositivo.id,
    apelido: dispositivo.apelido,
    token: tokenPlano,
    qrData: tokenPlano,
  };
}

async function buscarDispositivoDoResponsavelOuFalhar(responsavelId: number, dispositivoId: number) {
  const dispositivo = await prisma.dispositivo.findUnique({
    where: { id: dispositivoId },
    include: { crianca: true },
  });

  if (!dispositivo || dispositivo.crianca.responsavelId !== responsavelId) {
    throw new NaoEncontradoError("Dispositivo não encontrado");
  }

  return dispositivo;
}

export async function desparear(responsavelId: number, dispositivoId: number) {
  const dispositivo = await buscarDispositivoDoResponsavelOuFalhar(responsavelId, dispositivoId);

  if (dispositivo.revogadoEm) {
    return dispositivo;
  }

  return prisma.dispositivo.update({
    where: { id: dispositivoId },
    data: { revogadoEm: new Date() },
  });
}

// Lista os cofrinhos pareados a qualquer criança do responsável (aba
// Dispositivos do app) — dispositivos despareados não aparecem.
export async function listarPorResponsavel(responsavelId: number) {
  const dispositivos = await prisma.dispositivo.findMany({
    where: { crianca: { responsavelId }, revogadoEm: null },
    orderBy: { pareadoEm: "asc" },
  });

  return dispositivos.map((dispositivo) => ({
    id: dispositivo.id,
    criancaId: dispositivo.criancaId,
    apelido: dispositivo.apelido,
    volume: dispositivo.volume,
    brilho: dispositivo.brilho,
    status: calcularStatus(dispositivo.ultimoAcessoEm),
    ultimaSincronia: dispositivo.ultimoAcessoEm,
  }));
}

export async function editar(
  responsavelId: number,
  dispositivoId: number,
  dados: { apelido?: string; volume?: number; brilho?: number }
) {
  await buscarDispositivoDoResponsavelOuFalhar(responsavelId, dispositivoId);

  const dispositivo = await prisma.dispositivo.update({
    where: { id: dispositivoId },
    data: dados,
  });

  // Nunca devolve tokenHash na resposta — não há razão para o cliente vê-lo.
  return {
    id: dispositivo.id,
    criancaId: dispositivo.criancaId,
    apelido: dispositivo.apelido,
    volume: dispositivo.volume,
    brilho: dispositivo.brilho,
    status: calcularStatus(dispositivo.ultimoAcessoEm),
    ultimaSincronia: dispositivo.ultimoAcessoEm,
  };
}

// ─────────────────────────────────────────────
// Config do próprio dispositivo (autenticado por token de dispositivo, não
// pelo responsável) — usada pela tela de configuração no display do ESP32.
// ─────────────────────────────────────────────

export async function obterConfigDevice(dispositivoId: number, criancaId: number) {
  const [crianca, dispositivo] = await Promise.all([
    prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } }),
    prisma.dispositivo.findUniqueOrThrow({ where: { id: dispositivoId } }),
  ]);

  return {
    nome: crianca.nome,
    apelido: dispositivo.apelido,
    porquinhoId: crianca.porquinhoId,
    corTema: crianca.corAvatar,
    volume: dispositivo.volume,
    brilho: dispositivo.brilho,
  };
}

// nome não é editável por aqui — a criança não pode trocar o próprio nome
// sem o responsável (Seção 5.2, escopo mínimo do token de dispositivo).
export async function atualizarConfigDevice(
  dispositivoId: number,
  criancaId: number,
  dados: { apelido?: string; porquinhoId?: number; corTema?: string }
) {
  const atualizacoes: Promise<unknown>[] = [];

  if (dados.apelido !== undefined) {
    atualizacoes.push(
      prisma.dispositivo.update({ where: { id: dispositivoId }, data: { apelido: dados.apelido } })
    );
  }

  if (dados.porquinhoId !== undefined || dados.corTema !== undefined) {
    atualizacoes.push(
      prisma.crianca.update({
        where: { id: criancaId },
        data: {
          ...(dados.porquinhoId !== undefined ? { porquinhoId: dados.porquinhoId } : {}),
          ...(dados.corTema !== undefined ? { corAvatar: dados.corTema } : {}),
        },
      })
    );
  }

  await Promise.all(atualizacoes);

  return obterConfigDevice(dispositivoId, criancaId);
}
