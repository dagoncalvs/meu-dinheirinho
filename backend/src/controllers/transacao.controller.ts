import { Request, Response } from "express";
import * as transacaoService from "../services/transacao.service";
import { criarDepositoSchema, criarGastoSchema } from "../validators/transacao.validators";
import { parseIdParam } from "../lib/params";

export async function saldoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const saldo = await transacaoService.consultarSaldo(req.responsavel!.id, criancaId);
  res.status(200).json(saldo);
}

export async function extratoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const extrato = await transacaoService.listarExtrato(req.responsavel!.id, criancaId);
  res.status(200).json(extrato);
}

export async function criarDepositoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = criarDepositoSchema.parse(req.body);
  const transacao = await transacaoService.registrarDeposito(req.responsavel!.id, criancaId, dados);
  res.status(201).json(transacao);
}

export async function criarGastoController(req: Request, res: Response) {
  const criancaId = parseIdParam(req.params.id);
  const dados = criarGastoSchema.parse(req.body);
  const transacao = await transacaoService.registrarGasto(req.responsavel!.id, criancaId, dados);
  res.status(201).json(transacao);
}
