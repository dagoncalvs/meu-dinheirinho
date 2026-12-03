import { Request, Response } from "express";
import * as quizService from "../services/quiz.service";
import { responderQuizSchema } from "../validators/quiz.validators";

export async function proximaController(req: Request, res: Response) {
  const criancaId = req.dispositivo!.criancaId;
  const pergunta = await quizService.buscarProximaPergunta(criancaId);
  res.status(200).json(pergunta);
}

export async function responderController(req: Request, res: Response) {
  const criancaId = req.dispositivo!.criancaId;
  const dados = responderQuizSchema.parse(req.body);
  const resultado = await quizService.responder(criancaId, dados);
  res.status(200).json(resultado);
}
