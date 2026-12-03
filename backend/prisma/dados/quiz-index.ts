import type { PerguntaSeed } from "./quiz-tipos";
import { variantesTea } from "./quiz-tea";
import { perguntas6a7 } from "./quiz-6-7";
import { perguntas8a9 } from "./quiz-8-9";
import { perguntas10a13 } from "./quiz-10-13";
import { perguntasLegadas } from "./quiz-legado";

export * from "./quiz-tipos";

/**
 * Nos arquivos-fonte a resposta certa é SEMPRE a primeira. Isso é proposital:
 * revisar 200 perguntas é muito mais rápido quando a primeira linha de cada
 * bloco é a resposta — dá para ler só ela e conferir o conteúdo.
 *
 * Mas gravar assim ensinaria a criança a chutar "a de cima" e acertar sempre.
 * Então a posição é embaralhada aqui, na montagem do catálogo, por uma
 * rotação DETERMINÍSTICA derivada do enunciado: a mesma pergunta cai sempre na
 * mesma posição, em qualquer máquina e em qualquer re-seed. Sem isso, rodar o
 * seed duas vezes geraria gabaritos diferentes para a mesma pergunta.
 */
function rotacaoDe(texto: string): number {
  let h = 2166136261;
  for (let i = 0; i < texto.length; i++) {
    h ^= texto.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return Math.abs(h) % 3;
}

function girar(alternativas: readonly string[], k: number): [string, string, string] {
  return [
    alternativas[(0 + k) % 3],
    alternativas[(1 + k) % 3],
    alternativas[(2 + k) % 3],
  ] as [string, string, string];
}

function embaralhar(p: PerguntaSeed): PerguntaSeed {
  const k = rotacaoDe(p.enunciado);
  if (k === 0) return p;
  // A certa estava em `p.correta`; depois de girar k posições para a esquerda,
  // ela passa a estar em (correta - k) mod 3.
  const correta = (((p.correta - k) % 3) + 3) % 3;
  return {
    ...p,
    alternativas: girar(p.alternativas, k),
    correta: correta as 0 | 1 | 2,
    // A variante TEA gira pela MESMA chave. Ela é derivada do enunciado
    // PADRÃO, não do da variante, justamente para que as duas listas parem na
    // mesma ordem: só assim um único campo `correta` vale para os dois perfis.
    ...(p.tea?.alternativas
      ? { tea: { ...p.tea, alternativas: girar(p.tea.alternativas, k) } }
      : {}),
  };
}

/**
 * Cola a redação literal (quiz-tea.ts) na pergunta correspondente.
 *
 * A junção é pelo enunciado PADRÃO, a mesma chave natural que o seeder usa.
 * Chave de texto quebra em silêncio quando o padrão é reescrito, e por isso
 * `npm run quiz:validar` recusa o catálogo se alguma chave daqui não casar
 * com pergunta nenhuma — o erro aparece antes do banco, não depois.
 */
function comVarianteTea(p: PerguntaSeed): PerguntaSeed {
  const tea = variantesTea[p.enunciado];
  return tea ? { ...p, tea } : p;
}

/** Chaves de quiz-tea.ts que não casam com nenhum enunciado do catálogo. */
export function chavesTeaOrfas(): string[] {
  const enunciados = new Set(
    [...perguntas6a7, ...perguntas8a9, ...perguntas10a13, ...perguntasLegadas].map(
      (p) => p.enunciado
    )
  );
  return Object.keys(variantesTea).filter((k) => !enunciados.has(k));
}

/** O catálogo inteiro, já com a posição da resposta distribuída. */
export const todasAsPerguntas: PerguntaSeed[] = [
  ...[...perguntas6a7, ...perguntas8a9, ...perguntas10a13]
    .map(comVarianteTea)
    .map(embaralhar),
  // As legadas NÃO passam pelo embaralhamento: elas vieram do banco com a
  // resposta já numa posição real, e girar de novo não acrescentaria nada.
  // Por isso a variante TEA delas também entra sem girar: as duas listas
  // continuam na mesma ordem, que é a única coisa que `correta` exige.
  ...perguntasLegadas.map(comVarianteTea),
];

/** Formas cruas (resposta na primeira posição), para revisão. */
export { perguntas6a7, perguntas8a9, perguntas10a13, perguntasLegadas };
