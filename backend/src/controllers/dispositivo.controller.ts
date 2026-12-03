import { Request, Response } from "express";
import * as dispositivoService from "../services/dispositivo.service";
import { parearDispositivoSchema, editarDispositivoSchema } from "../validators/dispositivo.validators";
import { parseIdParam } from "../lib/params";

export async function parearController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = parearDispositivoSchema.parse(req.body);
  const dispositivo = await dispositivoService.parear(req.responsavel!.id, criancaId, dados);
  res.status(201).json(dispositivo);
}

export async function desparearController(req: Request, res: Response) {
  const dispositivoId = parseIdParam(req.params.id);
  await dispositivoService.desparear(req.responsavel!.id, dispositivoId);
  res.status(204).send();
}

export async function listarController(req: Request, res: Response) {
  const dispositivos = await dispositivoService.listarPorResponsavel(req.responsavel!.id);
  res.status(200).json(dispositivos);
}

export async function editarController(req: Request, res: Response) {
  const dispositivoId = parseIdParam(req.params.id);
  const dados = editarDispositivoSchema.parse(req.body);
  const dispositivo = await dispositivoService.editar(req.responsavel!.id, dispositivoId, dados);
  res.status(200).json(dispositivo);
}
