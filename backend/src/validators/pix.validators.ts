import { z } from "zod";
import type { TipoChavePix } from "../lib/pix";

export const TIPOS_CHAVE_PIX = ["CPF", "CNPJ", "EMAIL", "TELEFONE", "ALEATORIA"] as const;

/**
 * Normaliza a chave para a forma que o BR Code exige. O app pode mandar o que
 * for mais confortável de digitar ("123.456.789-09", "(31) 99999-8888") e a
 * conversão para o formato canônico acontece aqui, num lugar só — assim o que
 * é gravado no banco já é exatamente o que entra no QR.
 *
 * Devolve null quando a chave não é válida para o tipo informado.
 */
export function normalizarChavePix(tipo: TipoChavePix, bruta: string): string | null {
  const texto = bruta.trim();

  switch (tipo) {
    case "CPF": {
      const digitos = texto.replace(/\D/g, "");
      return digitos.length === 11 ? digitos : null;
    }
    case "CNPJ": {
      const digitos = texto.replace(/\D/g, "");
      return digitos.length === 14 ? digitos : null;
    }
    case "EMAIL": {
      const email = texto.toLowerCase();
      // O padrão limita o campo a 77 caracteres.
      if (email.length > 77) return null;
      return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ? email : null;
    }
    case "TELEFONE": {
      // O BR Code exige o formato E.164: +55 seguido de DDD e número.
      const digitos = texto.replace(/\D/g, "");
      const semPrefixo = digitos.startsWith("55") ? digitos.slice(2) : digitos;
      if (semPrefixo.length !== 10 && semPrefixo.length !== 11) return null;
      return `+55${semPrefixo}`;
    }
    case "ALEATORIA": {
      const chave = texto.toLowerCase();
      return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/.test(chave)
        ? chave
        : null;
    }
  }
}

export const definirChavePixSchema = z
  .object({
    tipo: z.enum(TIPOS_CHAVE_PIX),
    chave: z.string().min(1, "Informe a chave PIX"),
    // Campo 60 do BR Code. É truncado para 15 caracteres na montagem, mas
    // aceitamos mais aqui para não recusar "Belo Horizonte" por um caractere.
    cidade: z.string().min(1, "Informe a cidade").max(30),
  })
  .transform((dados, ctx) => {
    const normalizada = normalizarChavePix(dados.tipo, dados.chave);
    if (normalizada === null) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ["chave"],
        message: `Chave inválida para o tipo ${dados.tipo}`,
      });
      return z.NEVER;
    }
    return { tipo: dados.tipo, chave: normalizada, cidade: dados.cidade.trim() };
  });
