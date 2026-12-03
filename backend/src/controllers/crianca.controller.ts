import { Request, Response } from "express";
import * as criancaService from "../services/crianca.service";
import { criarCriancaSchema, editarCriancaSchema } from "../validators/crianca.validators";
import { parseIdParam } from "../lib/params";

export async function listarController(req: Request, res: Response) {
  const criancas = await criancaService.listarPorResponsavel(req.responsavel!.id);
  res.status(200).json(criancas);
}

export async function criarController(req: Request, res: Response) {
  const dados = criarCriancaSchema.parse(req.body);
  const crianca = await criancaService.criar(req.responsavel!.id, dados);
  res.status(201).json(crianca);
}

export async function editarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = editarCriancaSchema.parse(req.body);
  const crianca = await criancaService.editar(req.responsavel!.id, criancaId, dados);
  res.status(200).json(crianca);
}
