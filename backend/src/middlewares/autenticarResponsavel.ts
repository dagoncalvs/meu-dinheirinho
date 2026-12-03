import { NextFunction, Request, Response } from "express";
import jwt from "jsonwebtoken";
import { env } from "../config/env";
import { NaoAutorizadoError } from "../lib/erros";
import { AccessTokenPayload } from "../services/auth.service";

export function autenticarResponsavel(req: Request, _res: Response, next: NextFunction) {
  const header = req.headers.authorization;

  if (!header?.startsWith("Bearer ")) {
    throw new NaoAutorizadoError("Token de acesso ausente");
  }

  const token = header.slice("Bearer ".length);

  let payload: AccessTokenPayload;
  try {
    payload = jwt.verify(token, env.JWT_ACCESS_SECRET) as AccessTokenPayload;
  } catch {
    throw new NaoAutorizadoError("Token de acesso inválido ou expirado");
  }

  if (payload.tipo !== "responsavel") {
    throw new NaoAutorizadoError("Token inválido para este recurso");
  }

  req.responsavel = { id: payload.responsavelId };
  next();
}
