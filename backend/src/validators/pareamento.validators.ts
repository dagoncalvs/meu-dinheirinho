import { z } from "zod";

/**
 * O código secreto do dispositivo viaja num CABEÇALHO, não na query string.
 *
 * Em query string ele acabava escrito em texto puro no log de acesso do nginx,
 * e iria junto em qualquer coletor de log, métrica de URL ou cabeçalho Referer.
 * Credencial não vai em URL — nem uma de dez minutos e uso único.
 */
export const consultarPareamentoSchema = z.object({
  codigoDispositivo: z.string().min(20, "Código de dispositivo inválido"),
});

/** Nome do cabeçalho, em um lugar só. */
export const CABECALHO_CODIGO_DISPOSITIVO = "x-codigo-dispositivo";

export const reivindicarPareamentoSchema = z.object({
  // Aceita com espaço ou traço ("842 917", "842-917") e normaliza: o pai vai
  // digitar lendo da tela do cofrinho, não copiando e colando.
  codigo: z
    .string()
    .transform((v) => v.replace(/\D/g, ""))
    .refine((v) => v.length === 6, "O código tem 6 dígitos"),
});
