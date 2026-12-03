import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarDispositivo } from "../middlewares/autenticarDispositivo";
import {
  saldoController,
  metasController,
  configController,
  editarConfigController,
  tarefasController,
  concluirTarefaController,
  extratoController,
  resumoController,
} from "../controllers/device.controller";
import { brCodeDispositivoController } from "../controllers/pix.controller";

export const deviceRoutes = Router();

/**
 * @openapi
 * /device/saldo:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Saldo da criança pareada ao dispositivo autenticado
 *     description: >
 *       A criança nunca é passada como parâmetro — a API a resolve a partir
 *       do próprio token de dispositivo.
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Saldo em centavos
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Saldo' }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/saldo", asyncHandler(autenticarDispositivo), asyncHandler(saldoController));

/**
 * @openapi
 * /device/metas:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Metas da criança e progresso, para a barra exibida no display
 *     description: >
 *       O progresso é o saldo atual em relação ao valor-alvo de cada meta,
 *       já que o "cofrinho" é um saldo único, não um pote por meta.
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Metas com progresso
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/MetaComProgresso' } }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/metas", asyncHandler(autenticarDispositivo), asyncHandler(metasController));

/**
 * @openapi
 * /device/config:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Configuração e preferências para a tela de config do device
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Configuração atual
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/DeviceConfig' }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/config", asyncHandler(autenticarDispositivo), asyncHandler(configController));

/**
 * @openapi
 * /device/config:
 *   put:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Atualiza apelido, mascote (porquinhoId) e/ou cor do tema
 *     description: >
 *       `nome` não é editável por aqui — a criança não troca o próprio nome
 *       sem o responsável (Seção 5.2, escopo mínimo do token de dispositivo).
 *     security: [{ dispositivoAuth: [] }]
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               apelido: { type: string }
 *               porquinhoId: { type: integer }
 *               corTema: { type: string, pattern: '^#[0-9A-Fa-f]{6}$', example: '#2563EB' }
 *     responses:
 *       200:
 *         description: Configuração atualizada
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/DeviceConfig' }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.put(
  "/device/config",
  asyncHandler(autenticarDispositivo),
  asyncHandler(editarConfigController)
);

/**
 * @openapi
 * /device/tarefas:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Tarefas pendentes ou aguardando aprovação, da criança pareada
 *     description: >
 *       Inclui status PENDENTE (a fazer) e CONCLUIDA (a criança já avisou
 *       que fez, aguardando o responsável aprovar e creditar no app).
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Lista de tarefas
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/Tarefa' } }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/tarefas", asyncHandler(autenticarDispositivo), asyncHandler(tarefasController));

/**
 * @openapi
 * /device/tarefas/{id}/concluir:
 *   post:
 *     tags: [Dispositivo (ESP32)]
 *     summary: A criança avisa que fez a tarefa — não credita nada
 *     description: >
 *       Move a tarefa de PENDENTE para CONCLUIDA. Quem credita a recompensa
 *       continua sendo o responsável, via PATCH /tarefas/{id}/concluir no
 *       app, depois de confirmar que a tarefa foi feita de verdade (Seção 1
 *       — nenhuma decisão sobre dinheiro sem checagem confiável). Por não
 *       mexer no ledger, é seguro chamar mais de uma vez — não precisa de
 *       idempotencyKey.
 *     security: [{ dispositivoAuth: [] }]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: integer }
 *     responses:
 *       200:
 *         description: Tarefa marcada como concluída (ou já estava)
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Tarefa' }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       404: { description: Tarefa não encontrada para esta criança, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.post(
  "/device/tarefas/:id/concluir",
  asyncHandler(autenticarDispositivo),
  asyncHandler(concluirTarefaController)
);

/**
 * @openapi
 * /device/extrato:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Últimas transações da criança, versão enxuta para o display
 *     security: [{ dispositivoAuth: [] }]
 *     parameters:
 *       - in: query
 *         name: limite
 *         required: false
 *         schema: { type: integer, minimum: 1, maximum: 100, default: 20 }
 *     responses:
 *       200:
 *         description: Extrato
 *         content:
 *           application/json:
 *             schema: { type: array, items: { $ref: '#/components/schemas/TransacaoDispositivo' } }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/extrato", asyncHandler(autenticarDispositivo), asyncHandler(extratoController));

/**
 * @openapi
 * /device/resumo:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: Saldo, variação da última semana e série diária para o sparkline da tela de repouso
 *     description: >
 *       O firmware não precisa somar nada — a série já vem pronta, um ponto
 *       de saldo acumulado por dia dos últimos 7 dias.
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: Resumo
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/ResumoDispositivo' }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/resumo", asyncHandler(autenticarDispositivo), asyncHandler(resumoController));

/**
 * @openapi
 * /device/pix:
 *   get:
 *     tags: [Dispositivo (ESP32)]
 *     summary: BR Code PIX estático do responsável, pronto para virar QR na tela
 *     description: >
 *       O `payload` é a carga completa do PIX Copia e Cola, já com o CRC16 — o
 *       firmware só precisa desenhar o QR, sem montar nada. A chave NÃO deve ser
 *       persistida no dispositivo: busque ao abrir a tela e descarte ao sair.
 *       Como o QR é estático, não existe confirmação automática de pagamento;
 *       quem registra o depósito é o responsável, pelo app.
 *     security: [{ dispositivoAuth: [] }]
 *     responses:
 *       200:
 *         description: BR Code e dados de conferência
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 payload: { type: string, example: "00020126...6304ABCD" }
 *                 nomeRecebedor: { type: string }
 *                 chaveMascarada: { type: string, example: "***.456.789-**" }
 *                 tipo: { type: string, enum: [CPF, CNPJ, EMAIL, TELEFONE, ALEATORIA] }
 *       401: { description: Token de dispositivo ausente, inválido ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       404: { description: Responsável ainda não cadastrou chave PIX, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
deviceRoutes.get("/device/pix", asyncHandler(autenticarDispositivo), asyncHandler(brCodeDispositivoController));
