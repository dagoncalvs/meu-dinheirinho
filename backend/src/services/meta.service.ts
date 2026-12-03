import { prisma } from "../lib/prisma";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";
import { calcularSaldo } from "./saldo.service";
import { ConflitoError, NaoEncontradoError } from "../lib/erros";

export async function criar(
  responsavelId: number,
  criancaId: number,
  dados: { descricao: string; valorAlvoCentavos: number; emoji?: string }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.meta.create({
    data: {
      criancaId,
      descricao: dados.descricao,
      valorAlvoCentavos: dados.valorAlvoCentavos,
      emoji: dados.emoji,
    },
  });
}

// Progresso exibido no display do ESP32 (Módulo de Jornada e Conquistas,
// Seção 4.2) e na aba Metas do app: o "cofrinho" é um saldo único, então o
// progresso de cada meta é o saldo atual da criança em relação ao valor-alvo
// daquela meta — não existe um "pote" separado por meta (Seção 2.2).
export async function listarProgressoPorCrianca(criancaId: number) {
  const [metas, saldoCentavos] = await Promise.all([
    prisma.meta.findMany({ where: { criancaId }, orderBy: { criadoEm: "asc" } }),
    calcularSaldo(criancaId),
  ]);

  return metas.map((meta) => ({
    id: meta.id,
    descricao: meta.descricao,
    valorAlvoCentavos: meta.valorAlvoCentavos,
    emoji: meta.emoji,

    // Quanto já está juntado para ESTA meta, em centavos.
    //
    // Por que este campo existe: antes a resposta trazia SÓ o percentual
    // inteiro, e o app reconstruía o valor multiplicando de volta pelo alvo.
    // Num alvo de R$ 2.000 cada ponto percentual vale R$ 20, então o erro de
    // arredondamento ficava MAIOR que o saldo da criança: um saldo real de
    // R$ 34,61 virava 2% e voltava como R$ 40,00, e R$ 10,00 num alvo de
    // R$ 3.000 virava 0% e voltava como R$ 0,00 - a tela dizia que a criança
    // não tinha juntado nada. Percentual é para desenhar barra; valor em
    // dinheiro tem que viajar como dinheiro.
    //
    // A regra é a mesma do firmware: não existe "pote" por meta, o guardado é
    // o saldo único limitado ao alvo daquela meta.
    guardadoCentavos: Math.max(0, Math.min(saldoCentavos, meta.valorAlvoCentavos)),

    // Mantido: é com ele que o cofrinho desenha a barra de progresso, e para
    // uma barra o inteiro basta.
    percentualAtingido: Math.min(100, Math.round((saldoCentavos / meta.valorAlvoCentavos) * 100)),
    atingidoEm: meta.atingidoEm,
    resgatadoEm: meta.resgatadoEm,
  }));
}

export async function listarPorResponsavel(responsavelId: number, criancaId: number) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);
  return listarProgressoPorCrianca(criancaId);
}

async function buscarMetaDoResponsavelOuFalhar(responsavelId: number, metaId: number) {
  const meta = await prisma.meta.findUnique({ where: { id: metaId } });
  if (!meta) {
    throw new NaoEncontradoError("Meta não encontrada");
  }

  await buscarDoResponsavelOuFalhar(meta.criancaId, responsavelId);

  return meta;
}

export async function editar(
  responsavelId: number,
  metaId: number,
  dados: { descricao: string; valorAlvoCentavos: number; emoji?: string }
) {
  await buscarMetaDoResponsavelOuFalhar(responsavelId, metaId);

  return prisma.meta.update({
    where: { id: metaId },
    data: {
      descricao: dados.descricao,
      valorAlvoCentavos: dados.valorAlvoCentavos,
      emoji: dados.emoji,
    },
  });
}

export async function excluir(responsavelId: number, metaId: number) {
  await buscarMetaDoResponsavelOuFalhar(responsavelId, metaId);
  await prisma.meta.delete({ where: { id: metaId } });
}

// Resgatar = gerar uma saída (GASTO) do saldo compartilhado no valor-alvo da
// meta. Nunca deixa o saldo negativo (Seção 6.2) e marca a meta como atingida
// e resgatada no mesmo momento.
export async function resgatar(responsavelId: number, metaId: number) {
  const meta = await buscarMetaDoResponsavelOuFalhar(responsavelId, metaId);

  if (meta.resgatadoEm) {
    throw new ConflitoError("Esta meta já foi resgatada");
  }

  return prisma.$transaction(async (tx) => {
    const resultado = await tx.transacao.aggregate({
      where: { criancaId: meta.criancaId },
      _sum: { valorCentavos: true },
    });
    const saldoCentavos = resultado._sum.valorCentavos ?? 0;

    if (saldoCentavos < meta.valorAlvoCentavos) {
      throw new ConflitoError("Saldo insuficiente para resgatar esta meta");
    }

    await tx.transacao.create({
      data: {
        criancaId: meta.criancaId,
        tipo: "GASTO",
        valorCentavos: -meta.valorAlvoCentavos,
        descricao: `Resgate da meta: ${meta.descricao}`,
        origemTipo: "meta",
        origemId: meta.id,
      },
    });

    const agora = new Date();
    return tx.meta.update({
      where: { id: meta.id },
      data: { atingidoEm: meta.atingidoEm ?? agora, resgatadoEm: agora },
    });
  });
}
