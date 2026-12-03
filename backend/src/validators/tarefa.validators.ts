import { z } from "zod";

export const criarTarefaSchema = z.object({
  descricao: z.string().min(1),
  valorCentavos: z.number().int().nonnegative(),
});

export const editarTarefaSchema = z.object({
  descricao: z.string().min(1),
  valorCentavos: z.number().int().nonnegative(),
});
