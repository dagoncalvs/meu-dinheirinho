import { Request, Response } from "express";
import * as authService from "../services/auth.service";
import {
  registrarSchema,
  loginSchema,
  refreshSchema,
  logoutSchema,
  alterarSenhaSchema,
} from "../validators/auth.validators";

export async function registrarController(req: Request, res: Response) {
  const dados = registrarSchema.parse(req.body);
  const responsavel = await authService.registrar(dados);
  res.status(201).json(responsavel);
}

export async function loginController(req: Request, res: Response) {
  const dados = loginSchema.parse(req.body);
  const tokens = await authService.login(dados);
  res.status(200).json(tokens);
}

export async function refreshController(req: Request, res: Response) {
  const { refreshToken } = refreshSchema.parse(req.body);
  const tokens = await authService.refresh(refreshToken);
  res.status(200).json(tokens);
}

export async function logoutController(req: Request, res: Response) {
  const { refreshToken } = logoutSchema.parse(req.body);
  await authService.logout(refreshToken);
  res.status(204).send();
}

export async function meController(req: Request, res: Response) {
  const perfil = await authService.obterPerfil(req.responsavel!.id);
  res.status(200).json(perfil);
}

export async function alterarSenhaController(req: Request, res: Response) {
  const dados = alterarSenhaSchema.parse(req.body);
  await authService.alterarSenha(req.responsavel!.id, dados);
  res.status(204).send();
}
