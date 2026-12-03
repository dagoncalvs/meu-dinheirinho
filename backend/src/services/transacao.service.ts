import { prisma } from "../lib/prisma";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";
import { calcularSaldo } from "./saldo.service";
import { ConflitoError } from "../lib/erros";

export async function consultarSaldo(responsavelId: number, criancaId: number) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);
  const saldoCentavos = await calcularSaldo(criancaId);
  return { criancaId, saldoCentavos };
}

export async function listarExtrato(responsavelId: number, criancaId: number) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.transacao.findMany({
    where: { criancaId },
    orderBy: { criadoEm: "desc" },
  });
}

// Tipo e sinal são sempre definidos pelo servidor — o cliente nunca escolhe o
// tipo da transação nem o sinal do valor (Seção 6.2).
export async function registrarDeposito(
  responsavelId: number,
  criancaId: number,
  dados: { valorCentavos: number; descricao?: string }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.transacao.create({
    data: {
      criancaId,
      tipo: "DEPOSITO",
      valorCentavos: dados.valorCentavos,
      descricao: dados.descricao,
    },
  });
}

// Um GASTO nunca deixa o saldo negativo (Seção 6.2) — validado no servidor,
// dentro de uma transação de banco para não haver corrida com outro crédito
// ou gasto simultâneo.
export async function registrarGasto(
  responsavelId: number,
  criancaId: number,
  dados: { valorCentavos: number; descricao: string }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.$transaction(async (tx) => {
    const resultado = await tx.transacao.aggregate({
      where: { criancaId },
      _sum: { valorCentavos: true },
    });
    const saldoAtual = resultado._sum.valorCentavos ?? 0;

    if (saldoAtual < dados.valorCentavos) {
      throw new ConflitoError("Saldo insuficiente para este gasto");
    }

    return tx.transacao.create({
      data: {
        criancaId,
        tipo: "GASTO",
        valorCentavos: -dados.valorCentavos,
        descricao: dados.descricao,
      },
    });
  });
}

// Extrato enxuto pro display do device — sem idempotencyKey/origemTipo/
// origemId, campos internos que não fazem sentido pro firmware exibir.
export async function listarExtratoPorDispositivo(criancaId: number, limite: number) {
  return prisma.transacao.findMany({
    where: { criancaId },
    orderBy: { criadoEm: "desc" },
    take: limite,
    select: { tipo: true, valorCentavos: true, descricao: true, criadoEm: true },
  });
}

const DIAS_RESUMO = 7;

// Resumo pra tela de repouso do device: delta da última semana e uma série
// diária de saldo acumulado, pronta pro sparkline — o firmware não precisa
// somar histórico nenhum.
export async function obterResumoPorDispositivo(criancaId: number) {
  const hoje = new Date();
  const inicioHoje = new Date(hoje.getFullYear(), hoje.getMonth(), hoje.getDate());
  const inicioSerie = new Date(inicioHoje);
  inicioSerie.setDate(inicioSerie.getDate() - (DIAS_RESUMO - 1));

  const [antes, recentes] = await Promise.all([
    prisma.transacao.aggregate({
      where: { criancaId, criadoEm: { lt: inicioSerie } },
      _sum: { valorCentavos: true },
    }),
    prisma.transacao.findMany({
      where: { criancaId, criadoEm: { gte: inicioSerie } },
      select: { valorCentavos: true, criadoEm: true },
    }),
  ]);

  const saldoAntesDaSerie = antes._sum.valorCentavos ?? 0;
  let saldoAcumulado = saldoAntesDaSerie;
  const serie: { data: string; saldoCentavos: number }[] = [];

  for (let i = 0; i < DIAS_RESUMO; i++) {
    const diaAtual = new Date(inicioSerie);
    diaAtual.setDate(diaAtual.getDate() + i);
    const proximoDia = new Date(diaAtual);
    proximoDia.setDate(proximoDia.getDate() + 1);

    saldoAcumulado += recentes
      .filter((t) => t.criadoEm >= diaAtual && t.criadoEm < proximoDia)
      .reduce((soma, t) => soma + t.valorCentavos, 0);

    serie.push({ data: diaAtual.toISOString().slice(0, 10), saldoCentavos: saldoAcumulado });
  }

  return {
    saldoCentavos: saldoAcumulado,
    deltaSemanaCentavos: saldoAcumulado - saldoAntesDaSerie,
    serie,
  };
}
