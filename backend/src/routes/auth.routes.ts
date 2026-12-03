import { Router } from "express";
import { asyncHandler } from "../lib/asyncHandler";
import { autenticarResponsavel } from "../middlewares/autenticarResponsavel";
import {
  registrarController,
  loginController,
  refreshController,
  logoutController,
  meController,
  alterarSenhaController,
} from "../controllers/auth.controller";
import {
  obterChaveController,
  definirChaveController,
  removerChaveController,
} from "../controllers/pix.controller";

export const authRoutes = Router();

/**
 * @openapi
 * /auth/registrar:
 *   post:
 *     tags: [Auth]
 *     summary: Cria um novo responsável
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [email, senha]
 *             properties:
 *               email: { type: string, format: email }
 *               senha: { type: string, minLength: 8 }
 *               nome: { type: string }
 *     responses:
 *       201:
 *         description: Responsável criado
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Responsavel' }
 *       400: { description: Dados inválidos, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 *       409: { description: E-mail já cadastrado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
authRoutes.post("/registrar", asyncHandler(registrarController));

/**
 * @openapi
 * /auth/login:
 *   post:
 *     tags: [Auth]
 *     summary: Autentica um responsável
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [email, senha]
 *             properties:
 *               email: { type: string, format: email }
 *               senha: { type: string }
 *     responses:
 *       200:
 *         description: Access token e refresh token
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/TokensAcesso' }
 *       401: { description: Credenciais inválidas, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
authRoutes.post("/login", asyncHandler(loginController));

/**
 * @openapi
 * /auth/refresh:
 *   post:
 *     tags: [Auth]
 *     summary: Troca um refresh token válido por um novo access token
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [refreshToken]
 *             properties:
 *               refreshToken: { type: string }
 *     responses:
 *       200:
 *         description: Novo access token
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/AccessToken' }
 *       401: { description: Refresh token inválido, expirado ou revogado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
authRoutes.post("/refresh", asyncHandler(refreshController));

/**
 * @openapi
 * /auth/logout:
 *   post:
 *     tags: [Auth]
 *     summary: Revoga um refresh token
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [refreshToken]
 *             properties:
 *               refreshToken: { type: string }
 *     responses:
 *       204: { description: Revogado com sucesso }
 */
authRoutes.post("/logout", asyncHandler(logoutController));

/**
 * @openapi
 * /auth/me:
 *   get:
 *     tags: [Auth]
 *     summary: Dados do responsável autenticado
 *     security: [{ responsavelAuth: [] }]
 *     responses:
 *       200:
 *         description: Perfil do responsável
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Responsavel' }
 *       401: { description: Não autenticado, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
authRoutes.get("/me", autenticarResponsavel, asyncHandler(meController));

/**
 * @openapi
 * /auth/senha:
 *   patch:
 *     tags: [Auth]
 *     summary: Altera a senha do responsável autenticado
 *     description: Revoga todos os refresh tokens existentes ao trocar a senha.
 *     security: [{ responsavelAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [senhaAtual, novaSenha]
 *             properties:
 *               senhaAtual: { type: string }
 *               novaSenha: { type: string, minLength: 8 }
 *     responses:
 *       204: { description: Senha alterada com sucesso }
 *       401: { description: Senha atual incorreta, content: { application/json: { schema: { $ref: '#/components/schemas/Erro' } } } }
 */
authRoutes.patch("/senha", autenticarResponsavel, asyncHandler(alterarSenhaController));

/**
 * @openapi
 * /auth/pix:
 *   get:
 *     tags: [Autenticação]
 *     summary: Chave PIX cadastrada pelo responsável
 *     description: >
 *       Devolve `{ cadastrada: false }` quando ainda não há chave. A chave vem
 *       inteira — ela pertence a quem está autenticado.
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       200: { description: Chave atual }
 *       401: { description: Token ausente ou inválido }
 */
authRoutes.get("/pix", autenticarResponsavel, asyncHandler(obterChaveController));

/**
 * @openapi
 * /auth/pix:
 *   put:
 *     tags: [Autenticação]
 *     summary: Cadastra ou atualiza a chave PIX do responsável
 *     description: >
 *       A chave é normalizada para o formato que o BR Code exige (CPF só com
 *       dígitos, telefone em E.164 etc.), então o app pode enviar com máscara.
 *       Serve apenas para montar o QR estático exibido no cofrinho: o dinheiro
 *       vai direto para a conta do responsável e o sistema nunca o custodia.
 *     security: [{ bearerAuth: [] }]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [tipo, chave, cidade]
 *             properties:
 *               tipo: { type: string, enum: [CPF, CNPJ, EMAIL, TELEFONE, ALEATORIA] }
 *               chave: { type: string, example: "123.456.789-09" }
 *               cidade: { type: string, example: "Belo Horizonte" }
 *     responses:
 *       200: { description: Chave cadastrada }
 *       400: { description: Chave inválida para o tipo informado }
 *       401: { description: Token ausente ou inválido }
 */
authRoutes.put("/pix", autenticarResponsavel, asyncHandler(definirChaveController));

/**
 * @openapi
 * /auth/pix:
 *   delete:
 *     tags: [Autenticação]
 *     summary: Remove a chave PIX do responsável
 *     description: Sem chave cadastrada, o cofrinho deixa de oferecer o QR.
 *     security: [{ bearerAuth: [] }]
 *     responses:
 *       204: { description: Removida }
 *       401: { description: Token ausente ou inválido }
 */
authRoutes.delete("/pix", autenticarResponsavel, asyncHandler(removerChaveController));
