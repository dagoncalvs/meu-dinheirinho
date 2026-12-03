export function calcularIdade(dataNasc: Date, referencia: Date = new Date()): number {
  let idade = referencia.getFullYear() - dataNasc.getFullYear();

  const aniversarioJaOcorreu =
    referencia.getMonth() > dataNasc.getMonth() ||
    (referencia.getMonth() === dataNasc.getMonth() && referencia.getDate() >= dataNasc.getDate());

  if (!aniversarioJaOcorreu) {
    idade -= 1;
  }

  return idade;
}
