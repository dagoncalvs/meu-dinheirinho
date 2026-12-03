import { prisma } from "../lib/prisma";
import { NaoEncontradoError } from "../lib/erros";
import { calcularSaldo } from "./saldo.service";

// A lista vem com a meta ATIVA de cada criança — a mais antiga ainda não
// resgatada. Sem isso o app não tinha de onde tirar quantas metas estão em
// andamento, e o contador da tela inicial ficava preso em zero para todo
// mundo. O "cofrinho" é um saldo único, então o quanto já se juntou para a
// meta é o próprio saldo da criança (Seção 2.2).
export async function listarPorResponsavel(responsavelId: number) {
  const criancas = await prisma.crianca.findMany({
    where: { responsavelId },
    orderBy: { criadoEm: "asc" },
  });

  return Promise.all(
    criancas.map(async (crianca) => {
      const [meta, saldoCentavos] = await Promise.all([
        prisma.meta.findFirst({
          where: { criancaId: crianca.id, resgatadoEm: null },
          orderBy: { criadoEm: "asc" },
        }),
        calcularSaldo(crianca.id),
      ]);

      return {
        ...crianca,
        saldoCentavos,
        metaAtiva: meta && {
          id: meta.id,
          descricao: meta.descricao,
          emoji: meta.emoji,
          valorAlvoCentavos: meta.valorAlvoCentavos,
          valorAtualCentavos: saldoCentavos,
        },
      };
    })
  );
}

export async function criar(
  responsavelId: number,
  dados: { nome: string; dataNasc: Date; corAvatar?: string }
) {
  return prisma.crianca.create({
    data: {
      responsavelId,
      nome: dados.nome,
      dataNasc: dados.dataNasc,
      // undefined deixa o default do schema valer; null apagaria a cor.
      corAvatar: dados.corAvatar,
    },
  });
}

// Garante a segregação de acesso: um responsável só enxerga as próprias
// crianças (Seção 8). Usada por qualquer service que opere sobre uma criança.
export async function buscarDoResponsavelOuFalhar(criancaId: number, responsavelId: number) {
  const crianca = await prisma.crianca.findFirst({
    where: { id: criancaId, responsavelId },
  });

  if (!crianca) {
    throw new NaoEncontradoError("Criança não encontrada");
  }

  return crianca;
}

export async function editar(
  responsavelId: number,
  criancaId: number,
  dados: { nome: string; dataNasc: Date; corAvatar?: string }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.crianca.update({
    where: { id: criancaId },
    data: { nome: dados.nome, dataNasc: dados.dataNasc, corAvatar: dados.corAvatar },
  });
}
