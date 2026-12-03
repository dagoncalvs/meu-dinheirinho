import { Request, Response } from "express";
import * as quizService from "../services/quiz.service";
import {
  habilitarPerguntaSchema,
  editarRecompensaPadraoSchema,
  editarLimiteDiarioSchema,
  editarStatusQuizSchema,
  editarPerfilTeaSchema,
} from "../validators/quiz.validators";
import { parseIdParam } from "../lib/params";

export async function listarCatalogoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const catalogo = await quizService.listarCatalogoPorCrianca(req.responsavel!.id, criancaId);
  res.status(200).json(catalogo);
}

export async function habilitarPerguntaController(req: Request, res: Response) {
  const perguntaId = parseIdParam(req.params.id);
  const dados = habilitarPerguntaSchema.parse(req.body);
  const resultado = await quizService.definirPreferenciaPergunta(req.responsavel!.id, perguntaId, dados);
  res.status(200).json(resultado);
}

export async function editarRecompensaPadraoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const { recompensaPadraoCentavos } = editarRecompensaPadraoSchema.parse(req.body);
  const resultado = await quizService.definirRecompensaPadrao(
    req.responsavel!.id,
    criancaId,
    recompensaPadraoCentavos
  );
  res.status(200).json(resultado);
}

export async function editarLimiteDiarioController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const { limiteDiario } = editarLimiteDiarioSchema.parse(req.body);
  const resultado = await quizService.definirLimiteDiario(
    req.responsavel!.id,
    criancaId,
    limiteDiario
  );
  res.status(200).json(resultado);
}

export async function editarPerfilTeaController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const { perfilTea } = editarPerfilTeaSchema.parse(req.body);
  const resultado = await quizService.definirPerfilTea(req.responsavel!.id, criancaId, perfilTea);
  res.status(200).json(resultado);
}

export async function editarStatusController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const { habilitado } = editarStatusQuizSchema.parse(req.body);
  const resultado = await quizService.definirStatusQuiz(req.responsavel!.id, criancaId, habilitado);
  res.status(200).json(resultado);
}
