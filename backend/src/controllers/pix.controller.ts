import { Request, Response } from "express";
import * as pixService from "../services/pix.service";
import { definirChavePixSchema } from "../validators/pix.validators";

export async function obterChaveController(req: Request, res: Response) {
  const chave = await pixService.obterChave(req.responsavel!.id);
  res.status(200).json(chave);
}

export async function definirChaveController(req: Request, res: Response) {
  const dados = definirChavePixSchema.parse(req.body);
  const chave = await pixService.definirChave(req.responsavel!.id, dados);
  res.status(200).json(chave);
}

export async function removerChaveController(req: Request, res: Response) {
  await pixService.removerChave(req.responsavel!.id);
  res.status(204).send();
}

export async function brCodeDispositivoController(req: Request, res: Response) {
  const dados = await pixService.obterBrCodeParaDispositivo(req.dispositivo!.criancaId);
  res.status(200).json(dados);
}
