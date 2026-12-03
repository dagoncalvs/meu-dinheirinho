import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  listarCatalogoController,
  habilitarPerguntaController,
  editarRecompensaPadraoController,
  editarLimiteDiarioController,
  editarStatusController,
  editarPerfilTeaController,
} from "../controllers/quizResponsavel.controller";

export const quizResponsavelRoutes = Router();

/**
 * @openapi
 * /criancas/{id}/quiz:
 *   get:
 *     tags: [Quiz]
 *     summary: Catálogo de perguntas e recompensa padrão, do ponto de vista do responsável
 *     description: >
 *       Ao contrário do endpoint consumido pelo ESP32, aqui a alternativa
 *       correta é exposta — o responsável é uma parte confiável (Seção 1),
 *       diferente do dispositivo.
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Catálogo de perguntas com preferência por criança
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 quizHabilitado: { type: boolean, description: "Interruptor geral da feature para esta criança" }
 *                 recompensaPadraoCentavos: { type: integer, nullable: true }
 *                 perguntas: { type: array, items: { $ref: '#/components/schemas/PerguntaQuizResponsavel' } }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.get(
  "/criancas/:id/quiz",
  autenticarResponsavel,
  asyncHandler(listarCatalogoController)
);

/**
 * @openapi
 * /quiz/perguntas/{id}:
 *   patch:
 *     tags: [Quiz]
 *     summary: Habilita ou desabilita uma pergunta para uma criança específica
 *     security: [{ responsavelAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *         description: id da pergunta
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [criancaId, habilitada]
 *             properties:
 *               criancaId: { type: integer }
 *               habilitada: { type: boolean }
 *     responses:
 *       200:
 *         description: Preferência salva
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 perguntaId: { type: integer }
 *                 criancaId: { type: integer }
 *                 habilitada: { type: boolean }
 *       404: { description: Criança ou pergunta não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.patch(
  "/quiz/perguntas/:id",
  autenticarResponsavel,
  asyncHandler(habilitarPerguntaController)
);

/**
 * @openapi
 * /criancas/{id}/quiz/recompensa-padrao:
 *   put:
 *     tags: [Quiz]
 *     summary: Define (ou remove) a recompensa padrão por acerto para a criança
 *     description: >
 *       Quando definida, sobrescreve o `recompensaCentavos` de cada pergunta
 *       do catálogo global para esta criança. Envie `null` para voltar a usar
 *       o valor de cada pergunta.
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
 *             required: [recompensaPadraoCentavos]
 *             properties:
 *               recompensaPadraoCentavos: { type: integer, nullable: true, minimum: 0 }
 *     responses:
 *       200:
 *         description: Recompensa padrão atualizada
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 criancaId: { type: integer }
 *                 recompensaPadraoCentavos: { type: integer, nullable: true }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.put(
  "/criancas/:id/quiz/recompensa-padrao",
  autenticarResponsavel,
  asyncHandler(editarRecompensaPadraoController)
);

/**
 * @openapi
 * /criancas/{id}/quiz/status:
 *   put:
 *     tags: [Quiz]
 *     summary: Liga ou desliga a feature de quiz inteira para a criança
 *     description: >
 *       Interruptor geral, distinto do habilitar/desabilitar por pergunta
 *       (PATCH /quiz/perguntas/{id}). Quando desligado, tanto
 *       GET /device/quiz/proxima quanto POST /device/quiz/responder recusam
 *       com 403 — nenhuma pergunta é servida e nenhum crédito é gerado,
 *       mesmo que o ESP32 tenha uma pergunta em cache de antes do desligamento.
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
 *             required: [habilitado]
 *             properties:
 *               habilitado: { type: boolean }
 *     responses:
 *       200:
 *         description: Status atualizado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 criancaId: { type: integer }
 *                 quizHabilitado: { type: boolean }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.put(
  "/criancas/:id/quiz/status",
  autenticarResponsavel,
  asyncHandler(editarStatusController)
);

/**
 * @openapi
 * /criancas/{id}/quiz/limite-diario:
 *   put:
 *     tags: [Quiz (responsável)]
 *     summary: Define quantas perguntas a criança pode responder por dia
 *     description: >
 *       Conta tentativas (certas e erradas), não recompensas — a cota é de uso,
 *       não de ganho. Envie `null` para remover o limite. Esgotada a cota, o
 *       dispositivo recebe 429 em `/device/quiz/*` e exibe "volte amanhã", que
 *       é diferente do 403 de quiz desligado.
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
 *             required: [limiteDiario]
 *             properties:
 *               limiteDiario: { type: integer, minimum: 1, maximum: 100, nullable: true }
 *     responses:
 *       200:
 *         description: Limite atualizado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 criancaId: { type: integer }
 *                 limiteQuizDiario: { type: integer, nullable: true }
 *                 respondidasHoje: { type: integer }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.put(
  "/criancas/:id/quiz/limite-diario",
  autenticarResponsavel,
  asyncHandler(editarLimiteDiarioController)
);

/**
 * @openapi
 * /criancas/{id}/quiz/perfil-tea:
 *   put:
 *     tags: [Quiz (responsável)]
 *     summary: Liga a redação literal das perguntas (perfil TEA)
 *     description: >
 *       Ligado, a criança recebe a redação literal de cada pergunta sempre que
 *       ela existir — sem expressão idiomática, sem metáfora, sem juízo de
 *       valor como critério e com uma proposição por frase. NÃO muda o
 *       conjunto de perguntas, a faixa etária, a recompensa nem qual
 *       alternativa é a correta: é a mesma pergunta e a mesma habilidade da
 *       Matriz do BCB, escrita sem exigir interpretação de sentido figurado.
 *       Fundamentação: Kalandadze et al. (2018), metanálise de 41 estudos,
 *       Hedges' g = -0,57 na compreensão de linguagem figurada no TEA.
 *       Reversível e sem custo: o progresso e as recompensas não mudam, porque
 *       nos dois perfis a pergunta é a mesma linha do banco.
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
 *             required: [perfilTea]
 *             properties:
 *               perfilTea: { type: boolean }
 *     responses:
 *       200:
 *         description: Marcador atualizado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 criancaId: { type: integer }
 *                 perfilTea: { type: boolean }
 *                 perguntasComRedacaoLiteral: { type: integer }
 *       404: { description: Criança não encontrada, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
quizResponsavelRoutes.put(
  "/criancas/:id/quiz/perfil-tea",
  autenticarResponsavel,
  asyncHandler(editarPerfilTeaController)
);
