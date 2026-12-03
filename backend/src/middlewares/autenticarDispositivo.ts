import { NextFunction, Request, Response } from "express";
import { prisma } from "../lib/prisma";
import { sha256Hex } from "../lib/hash";
import { NaoAutorizadoError } from "../lib/erros";

// O ESP32 nunca informa a criança como parâmetro — a API a resolve a partir
// do próprio token de dispositivo (Seção 7.2).
export async function autenticarDispositivo(req: Request, _res: Response, next: NextFunction) {
  const header = req.headers.authorization;

  if (!header?.startsWith("Bearer ")) {
    throw new NaoAutorizadoError("Token de dispositivo ausente");
  }

  const token = header.slice("Bearer ".length);
  const tokenHash = sha256Hex(token);

  const dispositivo = await prisma.dispositivo.findUnique({ where: { tokenHash } });

  if (!dispositivo || dispositivo.revogadoEm) {
    throw new NaoAutorizadoError("Token de dispositivo inválido ou revogado");
  }

  // Base para o status "online"/"offline" exibido na aba Dispositivos do app.
  await prisma.dispositivo.update({
    where: { id: dispositivo.id },
    data: { ultimoAcessoEm: new Date() },
  });

  req.dispositivo = { id: dispositivo.id, criancaId: dispositivo.criancaId };
  next();
}
