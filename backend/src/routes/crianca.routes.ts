import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import { listarController, criarController, editarController } from "../controllers/crianca.controller";

export const criancaRoutes = Router();

/**
 * @openapi
 * /criancas:
 *   get:
 *     tags: [Crianças]
 *     summary: Lista as crianças do responsável autenticado
 *     security: [{ responsavelAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de crianças
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/Crianca' } }
 *       401: { description: Não autenticado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
criancaRoutes.get("/criancas", autenticarResponsavel, asyncHandler(listarController));

/**
 * @openapi
 * /criancas:
 *   post:
 *     tags: [Crianças]
 *     summary: Cadastra uma criança para o responsável autenticado
 *     security: [{ responsavelAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [nome, dataNasc]
 *             properties:
 *               nome: { type: string }
 *               dataNasc: { type: string, format: date }
 *     responses:
 *       201:
 *         description: Criança criada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Crianca' }
 *       400: { description: Dados inválidos, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
criancaRoutes.post("/criancas", autenticarResponsavel, asyncHandler(criarController));

/**
 * @openapi
 * /criancas/{id}:
 *   put:
 *     tags: [Crianças]
 *     summary: Edita os dados de uma criança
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
 *             required: [nome, dataNasc]
 *             properties:
 *               nome: { type: string }
 *               dataNasc: { type: string, format: date }
 *               corAvatar: { type: string, pattern: '^#[0-9A-Fa-f]{6}$', example: '#2563EB' }
 *     responses:
 *       200:
 *         description: Criança atualizada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Crianca' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
criancaRoutes.put("/criancas/:id", autenticarResponsavel, asyncHandler(editarController));
