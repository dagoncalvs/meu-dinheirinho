import { Request, Response } from "express";
import * as pareamentoService from "../services/pareamento.service";
import {
  consultarPareamentoSchema,
  reivindicarPareamentoSchema,
  CABECALHO_CODIGO_DISPOSITIVO,
} from "../validators/pareamento.validators";
import { parseIdParam } from "../lib/params";

export async function iniciarController(_req: Request, res: Response) {
  const dados = await pareamentoService.iniciar();
  res.status(201).json(dados);
}

export async function consultarController(req: Request, res: Response) {
  // Do cabeçalho, nunca da query: a query vira linha de log em texto puro.
  const { codigoDispositivo } = consultarPareamentoSchema.parse({
    codigoDispositivo: req.header(CABECALHO_CODIGO_DISPOSITIVO) ?? "",
  });
  const dados = await pareamentoService.consultar(codigoDispositivo);
  res.status(200).json(dados);
}

export async function reivindicarController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const { codigo } = reivindicarPareamentoSchema.parse(req.body);
  const dados = await pareamentoService.reivindicar(req.responsavel!.id, criancaId, codigo);
  res.status(200).json(dados);
}
