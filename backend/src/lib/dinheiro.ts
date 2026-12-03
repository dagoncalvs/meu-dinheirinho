export function centavosParaReais(centavos: number): string {
  return (centavos / 100).toFixed(2).replace(".", ",");
}

export function reaisParaCentavos(reais: string): number {
  const normalizado = reais.replace(/\./g, "").replace(",", ".");
  const valor = Number(normalizado);

  if (!Number.isFinite(valor)) {
    throw new Error(`Valor monetário inválido: "${reais}"`);
  }

  return Math.round(valor * 100);
}
