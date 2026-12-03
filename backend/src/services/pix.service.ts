import { prisma } from "../lib/prisma";
import { NaoEncontradoError } from "../lib/erros";
import { montarBrCode, mascararChave, type TipoChavePix } from "../lib/pix";

/** Visão do responsável: a chave inteira, porque ela é dele. */
export async function obterChave(responsavelId: number) {
  const responsavel = await prisma.responsavel.findUniqueOrThrow({
    where: { id: responsavelId },
  });

  if (!responsavel.chavePixValor || !responsavel.chavePixTipo) {
    return { cadastrada: false as const };
  }

  return {
    cadastrada: true as const,
    tipo: responsavel.chavePixTipo as TipoChavePix,
    chave: responsavel.chavePixValor,
    cidade: responsavel.chavePixCidade ?? "",
  };
}

export async function definirChave(
  responsavelId: number,
  dados: { tipo: TipoChavePix; chave: string; cidade: string }
) {
  await prisma.responsavel.update({
    where: { id: responsavelId },
    data: {
      chavePixTipo: dados.tipo,
      chavePixValor: dados.chave,
      chavePixCidade: dados.cidade,
    },
  });
  return obterChave(responsavelId);
}

export async function removerChave(responsavelId: number) {
  await prisma.responsavel.update({
    where: { id: responsavelId },
    data: { chavePixTipo: null, chavePixValor: null, chavePixCidade: null },
  });
}

/**
 * Visão do dispositivo: o BR Code pronto para virar QR na tela, mais o mínimo
 * para a criança conferir o destino. A chave é montada a cada chamada e NUNCA
 * é persistida no cofrinho — ele exibe e esquece.
 */
export async function obterBrCodeParaDispositivo(criancaId: number) {
  const crianca = await prisma.crianca.findUniqueOrThrow({
    where: { id: criancaId },
    include: { responsavel: true },
  });

  const { responsavel } = crianca;
  if (!responsavel.chavePixValor || !responsavel.chavePixTipo) {
    throw new NaoEncontradoError("Responsável ainda não cadastrou uma chave PIX");
  }

  const tipo = responsavel.chavePixTipo as TipoChavePix;
  const payload = montarBrCode({
    chave: responsavel.chavePixValor,
    nomeRecebedor: responsavel.nome ?? "RECEBEDOR",
    cidade: responsavel.chavePixCidade ?? "BRASIL",
  });

  return {
    payload,
    nomeRecebedor: responsavel.nome ?? "Responsável",
    chaveMascarada: mascararChave(tipo, responsavel.chavePixValor),
    tipo,
  };
}
