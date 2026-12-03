import { ErroAplicacao } from "./erros";

export function parseIdParam(valor: string | string[]): number {
  const id = Number(Array.isArray(valor) ? valor[0] : valor);

  if (!Number.isInteger(id) || id <= 0) {
    throw new ErroAplicacao(400, "Identificador inválido");
  }

  return id;
}
