import { Request, Response } from "express";
import { calcularSaldo } from "../services/saldo.service";
import { listarProgressoPorCrianca } from "../services/meta.service";
import * as dispositivoService from "../services/dispositivo.service";
import * as tarefaService from "../services/tarefa.service";
import * as transacaoService from "../services/transacao.service";
import { editarConfigDispositivoSchema } from "../validators/dispositivo.validators";
import { extratoDispositivoQuerySchema } from "../validators/transacao.validators";
import { parseIdParam } from "../lib/params";

export async function saldoController(req: Request, res: Response) {
  const criancaId = req.dispositivo!.criancaId;
  const saldoCentavos = await calcularSaldo(criancaId);
  res.status(200).json({ criancaId, saldoCentavos });
}

export async function metasController(req: Request, res: Response) {
  const criancaId = req.dispositivo!.criancaId;
  const metas = await listarProgressoPorCrianca(criancaId);
  res.status(200).json(metas);
}

export async function configController(req: Request, res: Response) {
  const config = await dispositivoService.obterConfigDevice(
    req.dispositivo!.id,
    req.dispositivo!.criancaId
  );
  res.status(200).json(config);
}

export async function editarConfigController(req: Request, res: Response) {
  const dados = editarConfigDispositivoSchema.parse(req.body);
  const config = await dispositivoService.atualizarConfigDevice(
    req.dispositivo!.id,
    req.dispositivo!.criancaId,
    dados
  );
  res.status(200).json(config);
}

export async function tarefasController(req: Request, res: Response) {
  const tarefas = await tarefaService.listarPendentesPorDispositivo(req.dispositivo!.criancaId);
  res.status(200).json(tarefas);
}

export async function concluirTarefaController(req: Request, res: Response) {
  const tarefaId = parseIdParam(req.params.id);
  const tarefa = await tarefaService.concluirPeloDispositivo(req.dispositivo!.criancaId, tarefaId);
  res.status(200).json(tarefa);
}

export async function extratoController(req: Request, res: Response) {
  const { limite } = extratoDispositivoQuerySchema.parse(req.query);
  const extrato = await transacaoService.listarExtratoPorDispositivo(req.dispositivo!.criancaId, limite);
  res.status(200).json(extrato);
}

export async function resumoController(req: Request, res: Response) {
  const resumo = await transacaoService.obterResumoPorDispositivo(req.dispositivo!.criancaId);
  res.status(200).json(resumo);
}
