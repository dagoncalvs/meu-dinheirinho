import { Request, Response } from "express";
import * as metaService from "../services/meta.service";
import { criarMetaSchema, editarMetaSchema } from "../validators/meta.validators";
import { parseIdParam } from "../lib/params";

export async function criarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = criarMetaSchema.parse(req.body);
  const meta = await metaService.criar(req.responsavel!.id, criancaId, dados);
  res.status(201).json(meta);
}

export async function listarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const metas = await metaService.listarPorResponsavel(req.responsavel!.id, criancaId);
  res.status(200).json(metas);
}

export async function editarController(req: Request, res: Response) {
  const metaId = parseIdParam(req.params.id);
  const dados = editarMetaSchema.parse(req.body);
  const meta = await metaService.editar(req.responsavel!.id, metaId, dados);
  res.status(200).json(meta);
}

export async function excluirController(req: Request, res: Response) {
  const metaId = parseIdParam(req.params.id);
  await metaService.excluir(req.responsavel!.id, metaId);
  res.status(204).send();
}

export async function resgatarController(req: Request, res: Response) {
  const metaId = parseIdParam(req.params.id);
  const meta = await metaService.resgatar(req.responsavel!.id, metaId);
  res.status(200).json(meta);
}
