import type { EnsinamentoSeed } from "./quiz-tipos";
import { ensinamentos6a7 } from "./ensinamentos-6-7";
import { ensinamentos8a9 } from "./ensinamentos-8-9";

/**
 * Catálogo de ensinamentos: faixas 6-7 e 8-9.
 *
 * A 8-9 veio primeiro por ser a do primeiro teste de campo. A 6-7 veio quando
 * o cofrinho foi apontado para uma criança de 7 anos e a tela simplesmente
 * pulou o ensinamento - não por bug, mas porque não existia texto para aquela
 * faixa. Falta a 10-13.
 *
 * Pergunta cuja habilidade ainda não tem ensinamento segue funcionando como
 * antes: o cofrinho vai direto à pergunta.
 */
export const todosOsEnsinamentos: EnsinamentoSeed[] = [
  ...ensinamentos6a7,
  ...ensinamentos8a9,
];

export { ensinamentos6a7, ensinamentos8a9 };
