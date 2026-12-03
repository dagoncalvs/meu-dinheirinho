import { z } from "zod";

export const responderQuizSchema = z.object({
  perguntaId: z.number().int().positive(),
  alternativaEscolhida: z.number().int().nonnegative(),
  idempotencyKey: z.string().min(1),
});

export const habilitarPerguntaSchema = z.object({
  criancaId: z.number().int().positive(),
  habilitada: z.boolean(),
});

export const editarRecompensaPadraoSchema = z.object({
  recompensaPadraoCentavos: z.number().int().nonnegative().nullable(),
});

export const editarStatusQuizSchema = z.object({
  habilitado: z.boolean(),
});

// Marcador de perfil de linguagem literal. Booleano simples e reversível: não
// existe estado intermediário, e desligar devolve a criança ao texto padrão
// sem perder nada do que ela já respondeu.
export const editarPerfilTeaSchema = z.object({
  perfilTea: z.boolean(),
});

export const editarLimiteDiarioSchema = z.object({
  // null remove o limite. O piso de 1 evita "zero perguntas por dia", que é o
  // mesmo que desligar o quiz — e para isso já existe o interruptor geral.
  limiteDiario: z.number().int().min(1).max(100).nullable(),
});
