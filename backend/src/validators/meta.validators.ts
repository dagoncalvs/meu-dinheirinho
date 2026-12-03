import { z } from "zod";

const emoji = z.string().min(1).optional();

// emoji também na CRIAÇÃO. O app escolhe o ícone no mesmo formulário em que
// digita a descrição e já o envia; aceitá-lo só na edição fazia o z.object
// remover a chave sem reclamar, e toda meta nova nascia sem ícone — o app
// caía no 🎯 padrão, independente do que a família tivesse escolhido.
export const criarMetaSchema = z.object({
  descricao: z.string().min(1),
  valorAlvoCentavos: z.number().int().positive(),
  emoji,
});

export const editarMetaSchema = z.object({
  descricao: z.string().min(1),
  valorAlvoCentavos: z.number().int().positive(),
  emoji,
});
