import matriz from "./matriz-bcb.json";

// =============================================================================
// A Matriz de Educação Financeira do BCB como DADO VERIFICÁVEL.
//
// POR QUE ESTE ARQUIVO EXISTE
// O catálogo inteiro afirma rastreabilidade: cada pergunta declara em `bcb` a
// habilidade do programa Aprender Valor que exercita. Até aqui essa afirmação
// não era conferida por nada - um código digitado errado, ou inventado de boa
// fé, ficaria no banco e na defesa do trabalho sem ninguém notar. "EF03POU09"
// parece tão legítimo quanto "EF03POU04", e só um existe.
//
// `matriz-bcb.json` é o inventário extraído do PDF oficial (anos 1 a 9, v2.1),
// com o sha256 do arquivo de origem registrado junto. Os CÓDIGOS são exatos: um
// código é um token sem ambiguidade na extração. Os DESCRITORES podem vir
// truncados, porque o PDF é diagramado em colunas e o texto corrido às vezes
// atravessa a coluna vizinha - por isso o descritor é documentação, e o que o
// validador exige é a existência do código.
//
// Regerar quando o BCB publicar nova versão: baixe o PDF, confira o sha256 e
// rode a extração de novo. Se um código sair do catálogo oficial, o validador
// passa a acusar as perguntas que o usam, que é exatamente o que se quer.
// =============================================================================

const HABILIDADES = matriz.habilidades as Record<string, string>;

export const FONTE_MATRIZ = matriz._fonte;

export function habilidadeExiste(codigo: string): boolean {
  return Object.prototype.hasOwnProperty.call(HABILIDADES, codigo);
}

export function descritorDe(codigo: string): string | null {
  return HABILIDADES[codigo] ?? null;
}

/** Todas as habilidades oficiais de um ano do Fundamental (1 a 9). */
export function habilidadesDoAno(ano: number): string[] {
  const prefixo = `EF${String(ano).padStart(2, "0")}`;
  return Object.keys(HABILIDADES).filter((c) => c.startsWith(prefixo)).sort();
}

/**
 * O ano do Fundamental a que um código pertence, ou null.
 *
 * `EF19PPC01` devolve null de propósito: o "19" ali não é um ano, é a faixa
 * "anos 1 a 9". São as quatro competências transversais do bloco GERAL
 * (PLA, POU e CRE), que valem para o Fundamental inteiro.
 */
export function anoEscolarDe(codigo: string): number | null {
  const m = /^EF(\d{2})[A-Z]{3}\d{2}$/.exec(codigo);
  if (!m) return null;
  const ano = Number(m[1]);
  return ano >= 1 && ano <= 9 ? ano : null;
}

/**
 * A idade típica de um ano do Fundamental no Brasil.
 *
 * O programa Aprender Valor organiza as habilidades por ANO ESCOLAR, não por
 * idade: a idade é consequência da regra de matrícula (6 anos completos no 1o
 * ano), então 1o ano = 6 anos e 9o ano = 14. O cofrinho, porém, não sabe em
 * que ano a criança está - sabe a data de nascimento. É esta função que liga
 * as duas coisas, e é aqui que mora a única tradução que o projeto faz por
 * conta própria sobre a Matriz.
 */
export function idadeTipicaDoAno(ano: number): number {
  return ano + 5;
}
