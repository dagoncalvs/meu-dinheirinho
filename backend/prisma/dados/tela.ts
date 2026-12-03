// =============================================================================
// Orçamento de tela do cofrinho — MEDIDO, não estimado.
//
// POR QUE ESTE ARQUIVO EXISTE
// A primeira versão do catálogo limitava o texto por CONTAGEM DE CARACTERES
// (80 para o enunciado, 32 para a alternativa). Esses números foram estimados
// no papel e nunca confrontados com a fonte real. O resultado apareceu no
// primeiro teste com uma criança: as 210 perguntas estouravam a tela, TODAS,
// e cada uma exigia rolagem. Num touch resistivo de 320x240, rolar é como
// escolher a resposta no empurrão.
//
// Contar caractere não funciona porque a fonte é proporcional: "MMMM" ocupa
// 53 px e "iiii" ocupa 17. Então aqui a medida é a largura real de cada glifo,
// extraída dos arquivos de fonte do próprio firmware (src/fonts/*.c) para
// `metrica-fonte.json`. O LVGL guarda `adv_w` em 1/16 de pixel; o extrator já
// converte para pixels.
//
// Se a fonte do firmware mudar, regere o JSON — senão este arquivo passa a
// mentir, que é exatamente o problema que ele veio resolver.
// =============================================================================
import metricas from "./metrica-fonte.json";

export type NomeFonte = keyof typeof metricas;

export const FONTE_ENUNCIADO: NomeFonte = "nunito_black_15";
export const FONTE_ALTERNATIVA: NomeFonte = "nunito_black_15";
export const FONTE_ENSINAMENTO: NomeFonte = "nunito_black_15";

/** Largura em pixels de um texto numa das fontes embarcadas. */
export function largura(texto: string, fonte: NomeFonte): number {
  const { larguras } = metricas[fonte];
  let total = 0;
  for (const ch of texto) {
    const w = (larguras as Record<string, number>)[String(ch.codePointAt(0))];
    // Glifo ausente vira retângulo vazio no display. Medir como "?" não
    // conserta o desenho, mas impede que o validador diga que cabe.
    total += w ?? (larguras as Record<string, number>)["63"];
  }
  return total;
}

/**
 * Quantas linhas o LV_LABEL_LONG_WRAP gasta com este texto nesta largura.
 * Reproduz a quebra do LVGL: corta em espaço e, se uma palavra sozinha não
 * couber na linha, parte a palavra.
 */
export function linhas(texto: string, fonte: NomeFonte, larguraPx: number): number {
  let usadas = 0;
  let atual = "";
  for (let palavra of texto.split(" ")) {
    const teste = atual ? `${atual} ${palavra}` : palavra;
    if (largura(teste, fonte) <= larguraPx) {
      atual = teste;
      continue;
    }
    if (atual) usadas++;
    while (largura(palavra, fonte) > larguraPx) {
      let corte = palavra.length;
      while (corte > 1 && largura(palavra.slice(0, corte), fonte) > larguraPx) corte--;
      usadas++;
      palavra = palavra.slice(corte);
    }
    atual = palavra;
  }
  if (atual) usadas++;
  return Math.max(usadas, 1);
}

export function alturaLinha(fonte: NomeFonte): number {
  return metricas[fonte].alturaLinha;
}

/**
 * Geometria das telas. Os números espelham o firmware: mudar aqui sem mudar
 * lá (ou o contrário) faz o validador aprovar o que a tela corta.
 *   TelaQuiz.cpp          -> PERGUNTA
 *   TelaEnsinamento.cpp   -> ENSINAMENTO
 */
export const TELA = {
  LARGURA: 320,
  ALTURA: 240,

  PERGUNTA: {
    /** Largura útil do enunciado (tela menos as margens de 14 px). */
    LARGURA_ENUNCIADO: 292,
    MAX_LINHAS_ENUNCIADO: 2,
    /** Dentro da alternativa sobra menos: o marcador A/B/C come 36 px. */
    LARGURA_ALTERNATIVA: 228,
    MAX_LINHAS_ALTERNATIVA: 1,
    /** 44 px é alvo de toque confortável para dedo de criança. */
    ALTURA_ALTERNATIVA: 44,
  },

  /** Tela de resultado: a explicação divide a coluna com título e pílula. */
  RESULTADO: {
    LARGURA_EXPLICACAO: 292,
    MAX_LINHAS_EXPLICACAO: 3,
  },

  ENSINAMENTO: {
    LARGURA_TEXTO: 292,
    /** 110 px de área de texto entre o título e os botões. */
    MAX_LINHAS_PAGINA: 5,
    LARGURA_TITULO: 292,
    MAX_LINHAS_TITULO: 1,
  },
} as const;

export interface Estouro {
  campo: string;
  texto: string;
  linhas: number;
  maximo: number;
  larguraPx: number;
}

/** Devolve o que NÃO cabe numa pergunta. Lista vazia = cabe inteira. */
export function conferirPergunta(p: {
  enunciado: string;
  alternativas: readonly string[];
  explicacao?: string | null;
}): Estouro[] {
  const { PERGUNTA } = TELA;
  const fora: Estouro[] = [];

  const nEnun = linhas(p.enunciado, FONTE_ENUNCIADO, PERGUNTA.LARGURA_ENUNCIADO);
  if (nEnun > PERGUNTA.MAX_LINHAS_ENUNCIADO) {
    fora.push({
      campo: "enunciado",
      texto: p.enunciado,
      linhas: nEnun,
      maximo: PERGUNTA.MAX_LINHAS_ENUNCIADO,
      larguraPx: Math.round(largura(p.enunciado, FONTE_ENUNCIADO)),
    });
  }

  if (p.explicacao) {
    const n = linhas(p.explicacao, FONTE_ENSINAMENTO, TELA.RESULTADO.LARGURA_EXPLICACAO);
    if (n > TELA.RESULTADO.MAX_LINHAS_EXPLICACAO) {
      fora.push({
        campo: "explicacao",
        texto: p.explicacao,
        linhas: n,
        maximo: TELA.RESULTADO.MAX_LINHAS_EXPLICACAO,
        larguraPx: Math.round(largura(p.explicacao, FONTE_ENSINAMENTO)),
      });
    }
  }

  for (const alt of p.alternativas) {
    const n = linhas(alt, FONTE_ALTERNATIVA, PERGUNTA.LARGURA_ALTERNATIVA);
    if (n > PERGUNTA.MAX_LINHAS_ALTERNATIVA) {
      fora.push({
        campo: "alternativa",
        texto: alt,
        linhas: n,
        maximo: PERGUNTA.MAX_LINHAS_ALTERNATIVA,
        larguraPx: Math.round(largura(alt, FONTE_ALTERNATIVA)),
      });
    }
  }
  return fora;
}

/** Devolve o que NÃO cabe num ensinamento (título e cada página). */
export function conferirEnsinamento(e: {
  titulo: string;
  paginas: readonly string[];
}): Estouro[] {
  const { ENSINAMENTO } = TELA;
  const fora: Estouro[] = [];

  const nTit = linhas(e.titulo, FONTE_ENSINAMENTO, ENSINAMENTO.LARGURA_TITULO);
  if (nTit > ENSINAMENTO.MAX_LINHAS_TITULO) {
    fora.push({
      campo: "titulo",
      texto: e.titulo,
      linhas: nTit,
      maximo: ENSINAMENTO.MAX_LINHAS_TITULO,
      larguraPx: Math.round(largura(e.titulo, FONTE_ENSINAMENTO)),
    });
  }

  e.paginas.forEach((pag, i) => {
    const n = linhas(pag, FONTE_ENSINAMENTO, ENSINAMENTO.LARGURA_TEXTO);
    if (n > ENSINAMENTO.MAX_LINHAS_PAGINA) {
      fora.push({
        campo: `pagina ${i + 1}`,
        texto: pag,
        linhas: n,
        maximo: ENSINAMENTO.MAX_LINHAS_PAGINA,
        larguraPx: Math.round(largura(pag, FONTE_ENSINAMENTO)),
      });
    }
  });
  return fora;
}
