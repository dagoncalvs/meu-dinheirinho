import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  iniciarController,
  consultarController,
  reivindicarController,
} from "../controllers/pareamento.controller";

export const pareamentoRoutes = Router();

/**
 * @openapi
 * /device/pareamento:
 *   post:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Inicia um pareamento e devolve o código a exibir na tela
 *     description: >
 *       PÚBLICO, sem autenticação — é justamente a credencial que o cofrinho
 *       vem buscar. Devolve DOIS códigos: `codigoUsuario` (6 dígitos, para
 *       mostrar ao responsável) e `codigoDispositivo` (longo e secreto, usado
 *       só para consultar o resultado). Guarde o segundo em memória e nunca
 *       o exiba. Fluxo no modelo do RFC 8628.
 *     responses:
 *       201:
 *         description: Pareamento iniciado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 codigoUsuario: { type: string, example: "842917" }
 *                 codigoDispositivo: { type: string }
 *                 expiraEm: { type: string, format: date-time }
 *                 intervaloSegundos: { type: integer, example: 3 }
 */
pareamentoRoutes.post("/device/pareamento", asyncHandler(iniciarController));

/**
 * @openapi
 * /device/pareamento:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Consulta o resultado do pareamento (o cofrinho repete até concluir)
 *     description: >
 *       Enquanto o responsável não digitou o código no app, devolve
 *       `aguardando`. Quando digitou, é nesta chamada que o dispositivo e o
 *       token nascem, e o token vem em texto puro UMA única vez — grave no NVS
 *       imediatamente. Uma segunda consulta com o mesmo código não devolve nada.
 *     parameters:
 *       - in: header
 *         name: X-Codigo-Dispositivo
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Situação atual
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status: { type: string, enum: [aguardando, pareado, expirado] }
 *                 token: { type: string, description: "só quando status=pareado" }
 *                 nomeCrianca: { type: string }
 *       404: { description: Código desconhecido ou já concluído, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
pareamentoRoutes.get("/device/pareamento", asyncHandler(consultarController));

/**
 * @openapi
 * /criancas/{id}/pareamentos:
 *   post:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Responsável digita o código exibido no cofrinho e vincula à criança
 *     description: >
 *       Aceita o código com espaço ou traço; só os dígitos importam. Não cria
 *       token nenhum — apenas autoriza. Quem materializa o token é a consulta
 *       feita pelo próprio cofrinho, que é quem possui o código secreto.
 *     security: [{ bearerAuth: [] }]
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
 *             required: [codigo]
 *             properties:
 *               codigo: { type: string, example: "842917" }
 *     responses:
 *       200: { description: Código vinculado à criança }
 *       404: { description: Código inválido ou expirado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       409: { description: Código já usado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
pareamentoRoutes.post(
  "/criancas/:id/pareamentos",
  autenticarResponsavel,
  asyncHandler(reivindicarController)
);
