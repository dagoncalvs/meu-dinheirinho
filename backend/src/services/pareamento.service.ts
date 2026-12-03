import { randomBytes, randomInt } from "node:crypto";
import { prisma } from "../lib/prisma";
import { sha256Hex } from "../lib/hash";
import { ConflitoError, NaoEncontradoError } from "../lib/erros";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";

/**
 * Pareamento por código, no modelo do RFC 8628 (Device Authorization Grant) —
 * o mesmo fluxo de TV, console e qualquer aparelho sem teclado decente.
 *
 * O cofrinho não tem como receber um token de 43 caracteres: não tem câmera
 * para ler QR e digitar na tela de 2,8" seria desumano. Então ele exibe um
 * código curto, o responsável digita no app, e o cofrinho busca o token.
 *
 * O código curto NÃO é credencial: vale poucos minutos, serve uma vez só e
 * sozinho não entrega nada (ver `codigoDispositivo` abaixo). A credencial
 * continua sendo o token opaco de 32 bytes, entregue por TLS.
 */

/** Janela de validade. Curta o bastante para força bruta não compensar. */
const VALIDADE_MINUTOS = 10;

/** De quanto em quanto tempo o cofrinho deve consultar. */
export const INTERVALO_CONSULTA_SEGUNDOS = 3;

/**
 * Sorteia um código de 6 dígitos que não esteja em uso por um pareamento
 * ainda válido. Com 10 minutos de validade a chance de colisão é ínfima, mas
 * "ínfima" não é "impossível" e duas famílias com o mesmo código parearia a
 * criança errada.
 */
async function sortearCodigoUsuario(): Promise<string> {
  for (let tentativa = 0; tentativa < 10; tentativa++) {
    const codigo = randomInt(0, 1_000_000).toString().padStart(6, "0");
    const emUso = await prisma.pareamentoPendente.findFirst({
      where: { codigoUsuario: codigo, expiraEm: { gt: new Date() }, resgatadoEm: null },
    });
    if (!emUso) return codigo;
  }
  throw new ConflitoError("Não consegui gerar um código livre, tente de novo");
}

/**
 * Passo 1 — o cofrinho pede um código. Endpoint público: o dispositivo ainda
 * não tem credencial nenhuma, é justamente o que ele vem buscar.
 */
export async function iniciar() {
  // Limpa o que já venceu. Barato, e evita a tabela crescer para sempre.
  await prisma.pareamentoPendente.deleteMany({
    where: { expiraEm: { lt: new Date() } },
  });

  const codigoUsuario = await sortearCodigoUsuario();
  const codigoDispositivo = randomBytes(32).toString("base64url");
  const expiraEm = new Date(Date.now() + VALIDADE_MINUTOS * 60_000);

  await prisma.pareamentoPendente.create({
    data: {
      codigoUsuario,
      codigoDispositivoHash: sha256Hex(codigoDispositivo),
      expiraEm,
    },
  });

  // O codigoDispositivo em texto puro só existe nesta resposta.
  return { codigoUsuario, codigoDispositivo, expiraEm, intervaloSegundos: INTERVALO_CONSULTA_SEGUNDOS };
}

/**
 * Passo 2 — o responsável, autenticado no app, reivindica o código para uma
 * criança dele. Só vincula; nenhum token é criado ainda.
 */
export async function reivindicar(
  responsavelId: number,
  criancaId: number,
  codigoUsuario: string
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  const pendente = await prisma.pareamentoPendente.findFirst({
    where: { codigoUsuario, expiraEm: { gt: new Date() }, resgatadoEm: null },
  });

  if (!pendente) {
    // Mensagem única para código inexistente, vencido ou já usado: distinguir
    // os casos ajudaria quem está adivinhando código.
    throw new NaoEncontradoError("Código inválido ou expirado");
  }
  if (pendente.criancaId !== null) {
    throw new ConflitoError("Este código já foi usado");
  }

  await prisma.pareamentoPendente.update({
    where: { id: pendente.id },
    data: { criancaId },
  });

  const crianca = await prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } });
  return { vinculado: true, criancaId, nomeCrianca: crianca.nome };
}

/**
 * Passo 3 — o cofrinho consulta usando o código SECRETO. Enquanto o
 * responsável não reivindicou, devolve "aguardando". Quando reivindicou, é
 * AQUI que o dispositivo e o token nascem — antes disso não existe token
 * algum, nem em texto puro nem em hash. Nada sensível fica em repouso à espera.
 */
export async function consultar(codigoDispositivo: string) {
  const pendente = await prisma.pareamentoPendente.findFirst({
    where: { codigoDispositivoHash: sha256Hex(codigoDispositivo) },
  });

  if (!pendente) throw new NaoEncontradoError("Pareamento não encontrado");
  if (pendente.resgatadoEm) throw new NaoEncontradoError("Pareamento já concluído");
  if (pendente.expiraEm < new Date()) {
    return { status: "expirado" as const };
  }
  if (pendente.criancaId === null) {
    return { status: "aguardando" as const, codigoUsuario: pendente.codigoUsuario };
  }

  // Reivindicado: cria o dispositivo e devolve o token UMA vez.
  const criancaId = pendente.criancaId;
  const tokenPlano = randomBytes(32).toString("base64url");

  const resultado = await prisma.$transaction(async (tx) => {
    const dispositivo = await tx.dispositivo.create({
      data: { criancaId, tokenHash: sha256Hex(tokenPlano), apelido: "Cofrinho" },
    });
    // Marcar aqui, dentro da transação, é o que garante uso único: uma segunda
    // consulta com o mesmo código não cria outro dispositivo.
    await tx.pareamentoPendente.update({
      where: { id: pendente.id },
      data: { resgatadoEm: new Date() },
    });
    return dispositivo;
  });

  const crianca = await prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } });

  return {
    status: "pareado" as const,
    token: tokenPlano,
    dispositivoId: resultado.id,
    nomeCrianca: crianca.nome,
  };
}
