import { z } from "zod";

export const criarDepositoSchema = z.object({
  valorCentavos: z.number().int().positive(),
  descricao: z.string().min(1).optional(),
});

export const criarGastoSchema = z.object({
  valorCentavos: z.number().int().positive(),
  descricao: z.string().min(1),
});

export const extratoDispositivoQuerySchema = z.object({
  limite: z.coerce.number().int().positive().max(100).default(20),
});
