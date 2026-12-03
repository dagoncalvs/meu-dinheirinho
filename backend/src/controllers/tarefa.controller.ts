import { Request, Response } from "express";
import * as tarefaService from "../services/tarefa.service";
import { criarTarefaSchema, editarTarefaSchema } from "../validators/tarefa.validators";
import { parseIdParam } from "../lib/params";

export async function criarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = criarTarefaSchema.parse(req.body);
  const tarefa = await tarefaService.criar(req.responsavel!.id, criancaId, dados);
  res.status(201).json(tarefa);
}

export async function listarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const tarefas = await tarefaService.listarPorCrianca(req.responsavel!.id, criancaId);
  res.status(200).json(tarefas);
}

export async function editarController(req: Request, res: Response) {
  const tarefaId = parseIdParam(req.params.id);
  const dados = editarTarefaSchema.parse(req.body);
  const tarefa = await tarefaService.editar(req.responsavel!.id, tarefaId, dados);
  res.status(200).json(tarefa);
}

export async function excluirController(req: Request, res: Response) {
  const tarefaId = parseIdParam(req.params.id);
  await tarefaService.excluir(req.responsavel!.id, tarefaId);
  res.status(204).send();
}

export async function reabrirController(req: Request, res: Response) {
  const tarefaId = parseIdParam(req.params.id);
  const tarefa = await tarefaService.reabrir(req.responsavel!.id, tarefaId);
  res.status(200).json(tarefa);
}

export async function concluirController(req: Request, res: Response) {
  const tarefaId = parseIdParam(req.params.id);
  const resultado = await tarefaService.concluir(req.responsavel!.id, tarefaId);
  res.status(200).json(resultado);
}
