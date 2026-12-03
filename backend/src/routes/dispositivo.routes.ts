import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  parearController,
  desparearController,
  listarController,
  editarController,
} from "../controllers/dispositivo.controller";

export const dispositivoRoutes = Router();

/**
 * @openapi
 * /criancas/{id}/dispositivos:
 *   post:
 *     tags: [Dispositivos]
 *     summary: Pareia um ESP32 à criança e gera o token de dispositivo
 *     description: >
 *       O token em texto puro é devolvido apenas nesta resposta — a API guarda
 *       somente o hash. O ESP32 deve gravá-lo no NVS imediatamente.
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               apelido: { type: string }
 *     responses:
 *       201:
 *         description: Dispositivo pareado
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/DispositivoPareado' }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
dispositivoRoutes.post(
  "/criancas/:id/dispositivos",
  autenticarResponsavel,
  asyncHandler(parearController)
);

/**
 * @openapi
 * /dispositivos/{id}:
 *   delete:
 *     tags: [Dispositivos]
 *     summary: Despareia um dispositivo (revoga o token)
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       204: { description: Revogado com sucesso }
 *       404: { description: Dispositivo não encontrado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
dispositivoRoutes.delete("/dispositivos/:id", autenticarResponsavel, asyncHandler(desparearController));

/**
 * @openapi
 * /dispositivos:
 *   get:
 *     tags: [Dispositivos]
 *     summary: Lista os cofrinhos pareados a qualquer criança do responsável
 *     description: >
 *       `status` é derivado de `ultimaSincronia`: "online" se o dispositivo
 *       autenticou nos últimos 5 minutos, "offline" caso contrário. Não há
 *       `bateria`/`versao` ainda — nenhum endpoint permite o firmware
 *       reportá-los.
 *     security: [{ responsavelAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de dispositivos
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/DispositivoListado' } }
 */
dispositivoRoutes.get("/dispositivos", autenticarResponsavel, asyncHandler(listarController));

/**
 * @openapi
 * /dispositivos/{id}:
 *   put:
 *     tags: [Dispositivos]
 *     summary: Configura apelido, volume e/ou brilho do dispositivo
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               apelido: { type: string }
 *               volume: { type: integer, minimum: 0, maximum: 100 }
 *               brilho: { type: integer, minimum: 0, maximum: 100 }
 *     responses:
 *       200:
 *         description: Dispositivo atualizado
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Dispositivo' }
 *       404: { description: Dispositivo não encontrado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
dispositivoRoutes.put("/dispositivos/:id", autenticarResponsavel, asyncHandler(editarController));
