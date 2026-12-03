import { prisma } from "../lib/prisma";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";
import { ConflitoError, NaoEncontradoError } from "../lib/erros";

export async function criar(
  responsavelId: number,
  criancaId: number,
  dados: { descricao: string; valorCentavos: number }
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.tarefa.create({
    data: {
      criancaId,
      descricao: dados.descricao,
      valorCentavos: dados.valorCentavos,
    },
  });
}

export async function listarPorCrianca(responsavelId: number, criancaId: number) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  return prisma.tarefa.findMany({
    where: { criancaId },
    orderBy: { criadoEm: "desc" },
  });
}

async function buscarTarefaDoResponsavelOuFalhar(responsavelId: number, tarefaId: number) {
  const tarefa = await prisma.tarefa.findUnique({ where: { id: tarefaId } });
  if (!tarefa) {
    throw new NaoEncontradoError("Tarefa não encontrada");
  }

  await buscarDoResponsavelOuFalhar(tarefa.criancaId, responsavelId);

  return tarefa;
}

export async function editar(
  responsavelId: number,
  tarefaId: number,
  dados: { descricao: string; valorCentavos: number }
) {
  await buscarTarefaDoResponsavelOuFalhar(responsavelId, tarefaId);

  return prisma.tarefa.update({
    where: { id: tarefaId },
    data: { descricao: dados.descricao, valorCentavos: dados.valorCentavos },
  });
}

export async function excluir(responsavelId: number, tarefaId: number) {
  await buscarTarefaDoResponsavelOuFalhar(responsavelId, tarefaId);

  await prisma.tarefa.delete({ where: { id: tarefaId } });
}

// Lista pra tela de Tarefas do device — pendentes e as que a própria criança
// já marcou como feitas mas ainda aguardam aprovação do responsável (ver
// concluirPeloDispositivo). Ordem crescente: funciona como uma fila.
export async function listarPendentesPorDispositivo(criancaId: number) {
  return prisma.tarefa.findMany({
    where: { criancaId, status: { in: ["PENDENTE", "CONCLUIDA"] } },
    orderBy: { criadoEm: "asc" },
  });
}

// A criança só AVISA que fez a tarefa — nenhum dinheiro se move aqui. Quem
// credita continua sendo o responsável, via concluir() abaixo, com os
// próprios olhos confirmando que a tarefa foi feita de verdade (Seção 1:
// nenhuma decisão sobre dinheiro sem checagem confiável). Por não mexer no
// ledger, essa transição é idempotente por natureza — não precisa de
// idempotencyKey nem de proteção extra contra reenvio.
export async function concluirPeloDispositivo(criancaId: number, tarefaId: number) {
  const tarefa = await prisma.tarefa.findUnique({ where: { id: tarefaId } });
  if (!tarefa || tarefa.criancaId !== criancaId) {
    throw new NaoEncontradoError("Tarefa não encontrada");
  }

  if (tarefa.status !== "PENDENTE") {
    return tarefa;
  }

  return prisma.tarefa.update({
    where: { id: tarefaId },
    data: { status: "CONCLUIDA", concluidoEm: new Date() },
  });
}

/**
 * Devolve a tarefa para "em aberto" quando a criança avisou que fez, mas não
 * fez. Nasceu do primeiro teste de campo: o responsável via o aviso e não
 * tinha como dizer "ainda não".
 *
 * Só desfaz CONCLUIDA -> PENDENTE. Uma tarefa RECOMPENSADA já virou dinheiro
 * no extrato, e o ledger é imutável por princípio: desfazer ali exigiria uma
 * transação de estorno, que é outra decisão de produto (e outra conversa com
 * a criança). Aqui a resposta honesta é recusar.
 */
export async function reabrir(responsavelId: number, tarefaId: number) {
  const tarefa = await buscarTarefaDoResponsavelOuFalhar(responsavelId, tarefaId);

  if (tarefa.status === "RECOMPENSADA") {
    throw new ConflitoError(
      "Esta tarefa já foi recompensada; o valor está no extrato da criança"
    );
  }

  if (tarefa.status === "PENDENTE") {
    return tarefa; // idempotente: já está em aberto
  }

  return prisma.tarefa.update({
    where: { id: tarefaId },
    data: { status: "PENDENTE", concluidoEm: null },
  });
}

// Marca a tarefa como concluída e credita a recompensa, seguindo o padrão de
// crédito idempotente da Seção 6.3: se a tarefa já foi recompensada, devolve a
// transação existente em vez de creditar de novo. A restrição
// @@unique([criancaId, origemTipo, origemId]) barra qualquer duplicidade que
// escape à checagem em memória (ex.: duas requisições concorrentes).
export async function concluir(responsavelId: number, tarefaId: number) {
  const tarefa = await buscarTarefaDoResponsavelOuFalhar(responsavelId, tarefaId);

  return prisma.$transaction(async (tx) => {
    const existente = await tx.transacao.findFirst({
      where: { criancaId: tarefa.criancaId, origemTipo: "tarefa", origemId: tarefa.id },
    });

    if (existente) {
      return { jaProcessada: true, tarefa, transacao: existente };
    }

    const transacao = await tx.transacao.create({
      data: {
        criancaId: tarefa.criancaId,
        tipo: "RECOMPENSA_TAREFA",
        valorCentavos: tarefa.valorCentavos,
        descricao: tarefa.descricao,
        origemTipo: "tarefa",
        origemId: tarefa.id,
      },
    });

    const tarefaAtualizada = await tx.tarefa.update({
      where: { id: tarefa.id },
      // Preserva o concluidoEm original se a criança já tinha avisado pelo
      // device (status CONCLUIDA) — é o momento real em que a tarefa foi
      // feita, não o momento em que o responsável aprovou.
      data: { status: "RECOMPENSADA", concluidoEm: tarefa.concluidoEm ?? new Date() },
    });

    return { jaProcessada: false, tarefa: tarefaAtualizada, transacao };
  });
}
