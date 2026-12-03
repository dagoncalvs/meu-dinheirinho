import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  criarController,
  listarController,
  editarController,
  excluirController,
  concluirController,
  reabrirController,
} from "../controllers/tarefa.controller";

export const tarefaRoutes = Router();

/**
 * @openapi
 * /criancas/{id}/tarefas:
 *   post:
 *     tags: [Tarefas]
 *     summary: Cria uma tarefa doméstica com recompensa para a criança
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [descricao, valorCentavos]
 *             properties:
 *               descricao: { type: string }
 *               valorCentavos: { type: integer, minimum: 0 }
 *     responses:
 *       201:
 *         description: Tarefa criada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Tarefa' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.post("/criancas/:id/tarefas", autenticarResponsavel, asyncHandler(criarController));

/**
 * @openapi
 * /criancas/{id}/tarefas:
 *   get:
 *     tags: [Tarefas]
 *     summary: Lista as tarefas da criança, mais recentes primeiro
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Lista de tarefas
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/Tarefa' } }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.get("/criancas/:id/tarefas", autenticarResponsavel, asyncHandler(listarController));

/**
 * @openapi
 * /tarefas/{id}:
 *   put:
 *     tags: [Tarefas]
 *     summary: Edita a descrição e/ou o valor de recompensa da tarefa
 *     description: >
 *       Editar o valor não altera transações já creditadas — o ledger é
 *       imutável (Seção 2.2). A mudança só vale para futuras conclusões.
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [descricao, valorCentavos]
 *             properties:
 *               descricao: { type: string }
 *               valorCentavos: { type: integer, minimum: 0 }
 *     responses:
 *       200:
 *         description: Tarefa atualizada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Tarefa' }
 *       404: { description: Tarefa não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.put("/tarefas/:id", autenticarResponsavel, asyncHandler(editarController));

/**
 * @openapi
 * /tarefas/{id}:
 *   delete:
 *     tags: [Tarefas]
 *     summary: Exclui uma tarefa
 *     description: >
 *       Seguro mesmo para tarefas já recompensadas — a transação de crédito
 *       não depende da tarefa continuar existindo (não há FK entre elas).
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       204: { description: Excluída com sucesso }
 *       404: { description: Tarefa não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.delete("/tarefas/:id", autenticarResponsavel, asyncHandler(excluirController));

/**
 * @openapi
 * /tarefas/{id}/concluir:
 *   patch:
 *     tags: [Tarefas]
 *     summary: Marca a tarefa como concluída e credita a recompensa (idempotente)
 *     description: >
 *       Se a tarefa já havia sido recompensada antes, devolve a transação existente
 *       em vez de creditar de novo (a restrição única do banco garante isso mesmo
 *       sob requisições concorrentes).
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Tarefa concluída (ou já processada anteriormente)
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/ConcluirTarefaResposta' }
 *       404: { description: Tarefa não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.patch("/tarefas/:id/concluir", autenticarResponsavel, asyncHandler(concluirController));

/**
 * @openapi
 * /tarefas/{id}/reabrir:
 *   patch:
 *     tags: [Tarefas]
 *     summary: Devolve a tarefa para "em aberto" (a criança avisou, mas não fez)
 *     description: >
 *       Desfaz apenas o aviso da criança (CONCLUIDA -> PENDENTE). Recusa com 409
 *       se a tarefa já foi recompensada, porque o valor já está no extrato e o
 *       lançamento é imutável.
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200: { description: Tarefa de volta em aberto }
 *       409: { description: Tarefa já recompensada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       404: { description: Tarefa não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
tarefaRoutes.patch("/tarefas/:id/reabrir", autenticarResponsavel, asyncHandler(reabrirController));
