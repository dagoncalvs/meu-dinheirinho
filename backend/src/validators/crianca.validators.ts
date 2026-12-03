import { z } from "zod";

const corAvatar = z
  .string()
  .regex(/^#[0-9A-Fa-f]{6}$/, "corAvatar deve ser um hex no formato #RRGGBB")
  .optional();

// corAvatar também na CRIAÇÃO: o app pede a cor no mesmo formulário que o
// nome, e o schema que só a aceitava na edição fazia a escolha ser descartada
// em silêncio (z.object remove chave desconhecida sem reclamar). A criança
// nascia com a cor padrão e só passava a ter a escolhida se alguém abrisse o
// editar e salvasse de novo.
export const criarCriancaSchema = z.object({
  nome: z.string().min(1),
  dataNasc: z.coerce.date().max(new Date(), { message: "Data de nascimento não pode ser no futuro" }),
  corAvatar,
});

export const editarCriancaSchema = z.object({
  nome: z.string().min(1),
  dataNasc: z.coerce.date().max(new Date(), { message: "Data de nascimento não pode ser no futuro" }),
  corAvatar,
});
