import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarDispositivo } from "../middlewares/autenticarDispositivo";
import { proximaController, responderController } from "../controllers/quiz.controller";

export const quizRoutes = Router();

/**
 * @openapi
 * /device/quiz/proxima:
 *   get:
 *     tags: [Quiz]
 *     summary: Próxima pergunta de quiz adequada à faixa etária da criança
 *     description: A alternativa correta nunca é enviada ao dispositivo.
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Pergunta selecionada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/PerguntaQuiz' }
 *       403: { description: Quiz desligado para esta criança (interruptor geral), content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       404: { description: Nenhuma pergunta disponível para esta faixa etária, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizRoutes.get(
  "/device/quiz/proxima",
  asyncHandler(autenticarDispositivo),
  asyncHandler(proximaController)
);

/**
 * @openapi
 * /device/quiz/responder:
 *   post:
 *     tags: [Quiz]
 *     summary: Envia a resposta de uma pergunta de quiz
 *     description: >
 *       Duas camadas de defesa: (1) idempotência por idempotencyKey — reenvios
 *       do ESP32 após timeout devolvem o resultado anterior sem creditar de
 *       novo; (2) regra anti-farm — uma pergunta só rende recompensa uma vez
 *       por criança, mesmo respondida corretamente de novo com outra chave.
 *     security: [{ dispositivoAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [perguntaId, alternativaEscolhida, idempotencyKey]
 *             properties:
 *               perguntaId: { type: integer }
 *               alternativaEscolhida: { type: integer, minimum: 0, description: "Índice 0-based da alternativa escolhida" }
 *               idempotencyKey: { type: string }
 *     responses:
 *       200:
 *         description: Resultado da resposta
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/ResponderQuizResposta' }
 *       403: { description: Quiz desligado para esta criança (interruptor geral), content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       404: { description: Pergunta não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizRoutes.post(
  "/device/quiz/responder",
  asyncHandler(autenticarDispositivo),
  asyncHandler(responderController)
);
