import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  saldoController,
  extratoController,
  criarDepositoController,
  criarGastoController,
} from "../controllers/transacao.controller";

export const transacaoRoutes = Router();

/**
 * @openapi
 * /criancas/{id}/saldo:
 *   get:
 *     tags: [Transações]
 *     summary: Saldo atual da criança (derivado da soma do ledger)
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Saldo em centavos
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Saldo' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
transacaoRoutes.get("/criancas/:id/saldo", autenticarResponsavel, asyncHandler(saldoController));

/**
 * @openapi
 * /criancas/{id}/extrato:
 *   get:
 *     tags: [Transações]
 *     summary: Lista as transações da criança, mais recentes primeiro
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Extrato de transações
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/Transacao' } }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
transacaoRoutes.get("/criancas/:id/extrato", autenticarResponsavel, asyncHandler(extratoController));

/**
 * @openapi
 * /criancas/{id}/depositos:
 *   post:
 *     tags: [Transações]
 *     summary: Registra um depósito (mesada, etc.) para a criança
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
 *             required: [valorCentavos]
 *             properties:
 *               valorCentavos: { type: integer, minimum: 1 }
 *               descricao: { type: string }
 *     responses:
 *       201:
 *         description: Depósito registrado
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Transacao' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
transacaoRoutes.post(
  "/criancas/:id/depositos",
  autenticarResponsavel,
  asyncHandler(criarDepositoController)
);

/**
 * @openapi
 * /criancas/{id}/gastos:
 *   post:
 *     tags: [Transações]
 *     summary: Registra um gasto (saída) para a criança
 *     description: Recusa se o valor for maior que o saldo atual (Seção 6.2).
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
 *             required: [valorCentavos, descricao]
 *             properties:
 *               valorCentavos: { type: integer, minimum: 1 }
 *               descricao: { type: string }
 *     responses:
 *       201:
 *         description: Gasto registrado
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Transacao' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       409: { description: Saldo insuficiente, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
transacaoRoutes.post("/criancas/:id/gastos", autenticarResponsavel, asyncHandler(criarGastoController));
