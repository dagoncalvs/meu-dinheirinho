import { prisma } from "../lib/prisma";

// Saldo NÃO é um campo — é sempre a soma das transações do ledger (Seção 2.2).
export async function calcularSaldo(criancaId: number): Promise<number> {
  const resultado = await prisma.transacao.aggregate({
    where: { criancaId },
    _sum: { valorCentavos: true },
  });

  return resultado._sum.valorCentavos ?? 0;
}
