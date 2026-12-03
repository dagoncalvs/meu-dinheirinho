import type { EnsinamentoSeed } from "./quiz-tipos";

// =============================================================================
// Progressão dos ensinamentos — a ordem em que as ideias se constroem.
//
// O PROBLEMA QUE ISTO RESOLVE
// Até aqui o cofrinho sorteava a pergunta ao acaso entre as elegíveis, e o
// ensinamento vinha junto. Funciona para ensinar um conceito de cada vez, mas
// não constrói nada: a criança podia ler "o que é a fatura" antes de saber o
// que é crédito, e "quanto guardar por mês" antes de saber o que é poupar. O
// texto estava certo e mesmo assim não tinha onde se apoiar.
//
// FUNDAMENTAÇÃO
// Ausubel (1968) resume o princípio na frase que abre seu livro: o fator
// isolado mais importante que influencia a aprendizagem é aquilo que o
// aprendiz já sabe. Aprendizagem significativa é o material novo encontrando
// uma ideia âncora já existente; sem âncora o que sobra é memorização.
//
// Mayer (2009) chega ao mesmo lugar pelo lado da carga cognitiva, no princípio
// de pré-treinamento: conhecer antes os nomes e as características dos
// conceitos-chave melhora a aprendizagem porque desloca parte do processamento
// essencial para um episódio anterior, e a lição principal chega com menos
// demanda sobre a memória de trabalho. É Sweller (1988) aplicado: a carga
// intrínseca de uma ideia depende de quantos elementos precisam ser mantidos
// ao mesmo tempo, e pré-requisito atendido é um elemento a menos.
//
// Corcoran, Mosher e Rogat (2009) chamam de PROGRESSÃO DE APRENDIZAGEM a
// descrição de como a compreensão de um domínio fica sucessivamente mais
// sofisticada. É o que este grafo tenta ser para a Matriz do BCB, que já traz
// a progressão por ANO ESCOLAR mas não por DEPENDÊNCIA CONCEITUAL - dentro do
// 3o e 4o ano, a Matriz não diz o que vem antes do quê.
//
// O QUE ESTE ARQUIVO NÃO FAZ
// Não vira currículo rígido. O nível só ORDENA o sorteio; dentro de um mesmo
// nível a escolha continua aleatória, de propósito. Rohrer e Taylor (2007)
// mostram que intercalar exercícios de tipos diferentes supera praticá-los em
// blocos, e Cepeda et al. (2006), sintetizando 839 medições em 317
// experimentos, mostram que distribuir a prática no tempo supera concentrá-la.
// Ou seja: ordem entre níveis, variedade dentro do nível.
// =============================================================================

export interface NoProgressao {
  bcb: string;
  /** Profundidade na cadeia: 0 = raiz, n = maior caminho até uma raiz. */
  nivel: number;
  requer: string[];
}

/**
 * Nível de cada ensinamento, DERIVADO do grafo de pré-requisitos.
 *
 * É o maior caminho até uma raiz, e não o menor, porque o nível precisa ser
 * uma garantia: "todo pré-requisito deste nó tem nível estritamente menor".
 * Com o menor caminho um nó poderia empatar com um pré-requisito seu e o
 * sorteio ofereceria os dois ao mesmo tempo, que é exatamente o que a
 * progressão existe para evitar.
 *
 * Devolve `null` quando o grafo tem ciclo: aí não existe ordem possível, e
 * inventar uma esconderia o erro de autoria. Quem chama trata (o validador
 * transforma em erro, o seed se recusa a subir).
 */
export function calcularNiveis(ensinamentos: EnsinamentoSeed[]): Map<string, number> | null {
  const porCodigo = new Map(ensinamentos.map((e) => [e.bcb, e]));
  const nivel = new Map<string, number>();
  const visitando = new Set<string>();

  function resolver(codigo: string): number | null {
    const cache = nivel.get(codigo);
    if (cache !== undefined) return cache;
    // Já está na pilha de recursão: voltamos a um nó pelo qual estamos
    // passando, logo existe ciclo.
    if (visitando.has(codigo)) return null;

    const no = porCodigo.get(codigo);
    // Pré-requisito sem ensinamento escrito conta como raiz: não trava o
    // grafo, e o validador reporta o órfão em separado.
    if (!no) return 0;

    visitando.add(codigo);
    let maior = -1;
    for (const req of no.requer) {
      const n = resolver(req);
      if (n === null) return null;
      maior = Math.max(maior, n);
    }
    visitando.delete(codigo);

    const meu = maior + 1;
    nivel.set(codigo, meu);
    return meu;
  }

  for (const e of ensinamentos) {
    if (resolver(e.bcb) === null) return null;
  }
  return nivel;
}

/** Pré-requisitos apontando para habilidade que não tem ensinamento escrito. */
export function requisitosOrfaos(ensinamentos: EnsinamentoSeed[]): string[] {
  const existe = new Set(ensinamentos.map((e) => e.bcb));
  const orfaos = new Set<string>();
  for (const e of ensinamentos) {
    for (const r of e.requer) if (!existe.has(r)) orfaos.add(`${e.bcb} -> ${r}`);
  }
  return [...orfaos];
}

/**
 * A trilha inteira, em ordem de nível. Serve ao relatório do validador: é a
 * forma de alguém LER a progressão e discordar dela, que é o ponto de ter
 * escrito os pré-requisitos à mão em vez de deduzi-los do ano escolar.
 */
export function trilha(ensinamentos: EnsinamentoSeed[]): NoProgressao[] {
  const niveis = calcularNiveis(ensinamentos);
  if (!niveis) return [];
  return ensinamentos
    .map((e) => ({ bcb: e.bcb, nivel: niveis.get(e.bcb) ?? 0, requer: e.requer }))
    .sort((a, b) => a.nivel - b.nivel || a.bcb.localeCompare(b.bcb));
}
