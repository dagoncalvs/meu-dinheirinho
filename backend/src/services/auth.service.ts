import { randomBytes } from "crypto";
import bcrypt from "bcrypt";
import jwt, { SignOptions } from "jsonwebtoken";
import { prisma } from "../lib/prisma";
import { env } from "../config/env";
import { sha256Hex } from "../lib/hash";
import { ConflitoError, NaoAutorizadoError, NaoEncontradoError } from "../lib/erros";

const SALT_ROUNDS = 12;

export interface AccessTokenPayload {
  responsavelId: number;
  tipo: "responsavel";
}

function gerarAccessToken(responsavelId: number): string {
  const payload: AccessTokenPayload = { responsavelId, tipo: "responsavel" };
  const options: SignOptions = { expiresIn: env.JWT_ACCESS_EXPIRES_IN as SignOptions["expiresIn"] };
  return jwt.sign(payload, env.JWT_ACCESS_SECRET, options);
}

async function gerarRefreshToken(responsavelId: number): Promise<string> {
  const tokenPlano = randomBytes(32).toString("base64url");
  const expiraEm = new Date(
    Date.now() + env.REFRESH_TOKEN_EXPIRES_IN_DAYS * 24 * 60 * 60 * 1000
  );

  await prisma.refreshToken.create({
    data: {
      responsavelId,
      tokenHash: sha256Hex(tokenPlano),
      expiraEm,
    },
  });

  return tokenPlano;
}

export async function registrar(dados: { email: string; senha: string; nome?: string }) {
  const existente = await prisma.responsavel.findUnique({ where: { email: dados.email } });
  if (existente) {
    throw new ConflitoError("Já existe um responsável com este e-mail");
  }

  const senhaHash = await bcrypt.hash(dados.senha, SALT_ROUNDS);

  const responsavel = await prisma.responsavel.create({
    data: { email: dados.email, senhaHash, nome: dados.nome },
  });

  return { id: responsavel.id, email: responsavel.email, nome: responsavel.nome };
}

export async function login(dados: { email: string; senha: string }) {
  const responsavel = await prisma.responsavel.findUnique({ where: { email: dados.email } });
  if (!responsavel) {
    throw new NaoAutorizadoError("E-mail ou senha inválidos");
  }

  const senhaValida = await bcrypt.compare(dados.senha, responsavel.senhaHash);
  if (!senhaValida) {
    throw new NaoAutorizadoError("E-mail ou senha inválidos");
  }

  const accessToken = gerarAccessToken(responsavel.id);
  const refreshToken = await gerarRefreshToken(responsavel.id);

  return { accessToken, refreshToken };
}

export async function refresh(refreshTokenRecebido: string) {
  const tokenHash = sha256Hex(refreshTokenRecebido);

  const registro = await prisma.refreshToken.findUnique({ where: { tokenHash } });

  if (!registro || registro.revogadoEm || registro.expiraEm < new Date()) {
    throw new NaoAutorizadoError("Refresh token inválido ou expirado");
  }

  const accessToken = gerarAccessToken(registro.responsavelId);

  return { accessToken };
}

export async function logout(refreshTokenRecebido: string) {
  const tokenHash = sha256Hex(refreshTokenRecebido);

  await prisma.refreshToken.updateMany({
    where: { tokenHash, revogadoEm: null },
    data: { revogadoEm: new Date() },
  });
}

export async function obterPerfil(responsavelId: number) {
  const responsavel = await prisma.responsavel.findUnique({ where: { id: responsavelId } });
  if (!responsavel) {
    throw new NaoEncontradoError("Responsável não encontrado");
  }

  return { id: responsavel.id, email: responsavel.email, nome: responsavel.nome };
}

export async function alterarSenha(
  responsavelId: number,
  dados: { senhaAtual: string; novaSenha: string }
) {
  const responsavel = await prisma.responsavel.findUnique({ where: { id: responsavelId } });
  if (!responsavel) {
    throw new NaoEncontradoError("Responsável não encontrado");
  }

  const senhaAtualValida = await bcrypt.compare(dados.senhaAtual, responsavel.senhaHash);
  if (!senhaAtualValida) {
    throw new NaoAutorizadoError("Senha atual incorreta");
  }

  const senhaHash = await bcrypt.hash(dados.novaSenha, SALT_ROUNDS);

  await prisma.$transaction([
    prisma.responsavel.update({ where: { id: responsavelId }, data: { senhaHash } }),
    // Troca de senha revoga todas as sessões — se a senha antiga foi
    // comprometida, um refresh token vazado para de funcionar (Seção 8).
    prisma.refreshToken.updateMany({
      where: { responsavelId, revogadoEm: null },
      data: { revogadoEm: new Date() },
    }),
  ]);
}
