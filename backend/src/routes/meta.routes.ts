import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  criarController,
  listarController,
  editarController,
  excluirController,
  resgatarController,
} from "../controllers/meta.controller";

export const metaRoutes = Router();

/**
 * @openapi
 * /criancas/{id}/metas:
 *   post:
 *     tags: [Metas]
 *     summary: Cria uma meta de poupança de longo prazo para a criança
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
 *             required: [descricao, valorAlvoCentavos]
 *             properties:
 *               descricao: { type: string }
 *               valorAlvoCentavos: { type: integer, minimum: 1 }
 *     responses:
 *       201:
 *         description: Meta criada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Meta' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
metaRoutes.post("/criancas/:id/metas", autenticarResponsavel, asyncHandler(criarController));

/**
 * @openapi
 * /criancas/{id}/metas:
 *   get:
 *     tags: [Metas]
 *     summary: Lista as metas da criança, com progresso
 *     description: >
 *       O progresso (`percentualAtingido`) é sempre o saldo atual em relação
 *       ao valor-alvo — não existe um "pote" reservado por meta (Seção 2.2).
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Metas com progresso
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/MetaComProgresso' } }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
metaRoutes.get("/criancas/:id/metas", autenticarResponsavel, asyncHandler(listarController));

/**
 * @openapi
 * /metas/{id}:
 *   put:
 *     tags: [Metas]
 *     summary: Edita descrição, valor-alvo e/ou emoji de uma meta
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
 *             required: [descricao, valorAlvoCentavos]
 *             properties:
 *               descricao: { type: string }
 *               valorAlvoCentavos: { type: integer, minimum: 1 }
 *               emoji: { type: string, example: '🎯' }
 *     responses:
 *       200:
 *         description: Meta atualizada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Meta' }
 *       404: { description: Meta não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
metaRoutes.put("/metas/:id", autenticarResponsavel, asyncHandler(editarController));

/**
 * @openapi
 * /metas/{id}:
 *   delete:
 *     tags: [Metas]
 *     summary: Exclui uma meta
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       204: { description: Excluída com sucesso }
 *       404: { description: Meta não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
metaRoutes.delete("/metas/:id", autenticarResponsavel, asyncHandler(excluirController));

/**
 * @openapi
 * /metas/{id}/resgatar:
 *   post:
 *     tags: [Metas]
 *     summary: Confirma o resgate da meta, debitando o valor-alvo do saldo
 *     description: >
 *       Gera uma transação GASTO no valor-alvo da meta. Recusa se o saldo
 *       atual for menor que o valor-alvo (Seção 6.2 — um gasto nunca deixa o
 *       saldo negativo), ou se a meta já tiver sido resgatada.
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Meta resgatada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Meta' }
 *       404: { description: Meta não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       409: { description: Saldo insuficiente ou meta já resgatada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
metaRoutes.post("/metas/:id/resgatar", autenticarResponsavel, asyncHandler(resgatarController));
