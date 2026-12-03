import { z } from "zod";

export const parearDispositivoSchema = z.object({
  apelido: z.string().min(1).optional(),
});

export const editarDispositivoSchema = z.object({
  apelido: z.string().min(1).optional(),
  volume: z.number().int().min(0).max(100).optional(),
  brilho: z.number().int().min(0).max(100).optional(),
});

export const editarConfigDispositivoSchema = z.object({
  apelido: z.string().min(1).optional(),
  porquinhoId: z.number().int().positive().optional(),
  corTema: z
    .string()
    .regex(/^#[0-9A-Fa-f]{6}$/, "corTema deve ser um hex no formato #RRGGBB")
    .optional(),
});
