// =============================================================================
// Catálogo de perguntas do quiz — contrato de autoria.
//
// FUNDAMENTAÇÃO
// Cada pergunta é escrita contra uma habilidade da Matriz de Educação
// Financeira do Banco Central do Brasil (programa Aprender Valor), que organiza
// o Ensino Fundamental em três eixos:
//   PLA — Planejamento do uso de recursos
//   POU — Poupança ativa
//   CRE — Uso do crédito
// O código em `bcb` (ex.: EF03POU01) diz qual habilidade a pergunta exercita e
// de qual ano ela vem. É o que torna o catálogo auditável: dá para mostrar que
// a progressão não foi inventada.
//
// FAIXAS ETÁRIAS
// O sorteio filtra por `faixaEtariaMin <= idade <= faixaEtariaMax`, então a
// faixa é o que impede uma criança de 11 anos receber pergunta de 6. As bandas
// seguem os anos da matriz:
//   6-7   -> 1º e 2º ano    8-9  -> 3º e 4º ano    10-13 -> 5º ano em diante
//
// REGRAS DE ESCRITA (nascidas da sessão de usabilidade com as crianças)
// 1. Vocabulário: nenhuma palavra que a faixa não conheça. Termo novo só entra
//    se a própria pergunta o explicar. "Custo de oportunidade" não aparece aos
//    6 anos; aparece aos 10, e a primeira pergunta que o usa o define.
// 2. Distratores plausíveis: as alternativas erradas são enganos REAIS que
//    crianças cometem, não piadas. Uma opção absurda transforma a pergunta num
//    acerto por eliminação — foi a causa do "fácil demais".
// 3. Tela de 320x240: o texto é medido em PIXEL por `tela.ts`, nunca contado
//    em caracteres. Enunciado cabe em 2 linhas, alternativa em 1, explicação
//    em 3. Acima disso a tela cortaria, e o display não rola mais - rolar em
//    touch resistivo fazia a criança responder sem querer ao tentar ler.
// 4. Sem emoji e nada fora do Latin-1: as fontes embarcadas no cofrinho não
//    têm os glifos e desenhariam um retângulo vazio.
// 5. A explicação ensina mesmo quando a criança acerta. É ela que carrega o
//    conteúdo — a literatura (Whitebread & Bingham, 2013) é clara em que
//    conhecimento financeiro declarativo sozinho não muda comportamento.
// =============================================================================

export type Eixo = "PLA" | "POU" | "CRE";

export interface PerguntaSeed {
  enunciado: string;
  /** Sempre três: é o que cabe na tela do cofrinho sem rolagem. */
  alternativas: [string, string, string];
  correta: 0 | 1 | 2;
  /** Mostrada ao acertar E ao errar. Nunca vazia. */
  explicacao: string;
  faixaEtariaMin: number;
  faixaEtariaMax: number;
  /** Fallback: o padrão definido pelo responsável para a criança tem prioridade. */
  recompensaCentavos: number;
  /** Habilidade da Matriz BCB exercitada, ex.: "EF02POU03". */
  bcb: string;
  eixo: Eixo;
  /**
   * Pergunta herdada, escrita antes de existir orçamento de tela. O validador
   * reporta o excesso de tamanho como AVISO em vez de erro — a dívida fica
   * visível sem afrouxar o limite para o catálogo novo.
   */
  legado?: boolean;
  /**
   * Redação literal da MESMA pergunta, para crianças com marcador TEA.
   * Preenchida em quiz-index a partir de `quiz-tea.ts` — não se escreve aqui,
   * para que o catálogo padrão continue legível de ponta a ponta.
   * Ausente = o padrão já satisfaz as sete regras e é servido aos dois perfis.
   */
  tea?: VarianteTea;
}

// Aqui existia LIMITES = { enunciado: 80, alternativa: 32, explicacao: 110 },
// uma contagem de CARACTERES estimada no papel. Ela aprovava as 215 perguntas
// do catálogo, e as 215 estouravam a tela do cofrinho: a fonte é proporcional,
// então "MMMM" ocupa 53 px e "iiii" ocupa 17. Contar letra não mede nada.
//
// O orçamento de verdade mora em `tela.ts`, que carrega a largura real de cada
// glifo extraída das fontes do firmware e simula a quebra de linha do LVGL.
// `npm run quiz:validar` usa aquilo; a regra 3 lá em cima é consequência dele.

// =============================================================================
// Ensinamento — o texto que ENSINA, mostrado ANTES da pergunta.
//
// Nasceu do primeiro teste de campo: "apenas dizer acertou ou errou não ensina
// nada". Dizer o certo depois do erro chega tarde; a criança já escolheu no
// escuro. Aqui o conteúdo vem primeiro e a pergunta vira verificação.
//
// Um ensinamento por HABILIDADE do BCB, não por pergunta: as ~215 perguntas
// cobrem ~100 habilidades, então a mesma ideia reaparece em contextos
// diferentes ao longo do tempo. Isso é repetição espaçada, e é o contrário de
// ler 215 textos soltos uma vez cada.
// =============================================================================
export interface EnsinamentoSeed {
  /** Habilidade da Matriz do BCB. Casa com `PerguntaSeed.bcb`. */
  bcb: string;
  eixo: Eixo;
  /** Uma linha na tela do cofrinho. Conferido em pixels por quiz:validar. */
  titulo: string;
  /**
   * Blocos que cabem na tela SEM rolagem. A criança avança com botão, no
   * ritmo dela — rolagem em touch resistivo vira toque acidental, que foi
   * exatamente o que estragou o primeiro teste.
   *
   * SÃO DOIS, com papéis fixos (ver REGRAS DE ESCRITA em ensinamentos-8-9.ts):
   *   página 1 = retoma o que já foi aprendido e apresenta UMA ideia nova;
   *   página 2 = um caso concreto com número e o que fazer com ele.
   */
  paginas: string[];

  /**
   * Habilidades que precisam ter sido vistas ANTES desta fazer sentido.
   *
   * Esta linha é o que transforma 38 textos soltos numa progressão. A razão é
   * de Ausubel (1968): "o fator isolado mais importante que influencia a
   * aprendizagem é aquilo que o aprendiz já sabe" — material novo só se
   * ancora quando existe uma ideia anterior onde ele encaixa. Sem âncora, o
   * texto é decorado e esquecido; com âncora, é incorporado.
   *
   * Em Mayer (2009) a mesma coisa aparece como PRINCÍPIO DE PRÉ-TREINAMENTO:
   * aprende-se mais quando os nomes e as características dos conceitos-chave
   * já são conhecidos antes da lição principal, porque parte do processamento
   * essencial foi deslocada para um episódio anterior e a memória de trabalho
   * da lição chega menos carregada. "Fatura" dentro de "crédito não é seu"
   * custa caro se a criança ainda não sabe o que é crédito.
   *
   * CONSEQUÊNCIA PRÁTICA, e é o que justifica o custo disso: como o sorteio
   * passa a respeitar os pré-requisitos (ver `progressao.ts` e o serviço de
   * quiz), o TEXTO PODE REFERENCIAR O ANTERIOR com segurança. É por isso que
   * a página 1 de quase todo ensinamento começa retomando a ideia de onde ele
   * nasce: quando ele aparece, aquilo já passou pelos olhos da criança.
   *
   * Vazio = raiz do eixo, não depende de nada.
   *
   * O nível (profundidade na cadeia) NÃO é escrito à mão: `progressao.ts` o
   * deriva do grafo. Número escrito à mão sai de sincronia com os
   * pré-requisitos no primeiro remanejamento e passa a mentir.
   */
  requer: string[];

  /**
   * Redação literal, para crianças com marcador TEA. Mesma lógica da variante
   * das perguntas (ver VarianteTea): mesmo conteúdo, mesma posição na
   * progressão, sem exigir interpretação de sentido figurado.
   *
   * Ausente = o texto padrão já é literal e serve aos dois perfis. Como a
   * otimização desta rodada tirou o figurado do PADRÃO, a variante só existe
   * onde o padrão depende de uma imagem que vale a pena manter para quem lê
   * figurado sem esforço.
   */
  tea?: {
    titulo?: string;
    paginas: string[];
  };
}

// =============================================================================
// Variante TEA — a MESMA pergunta, escrita sem carga pragmática.
//
// FUNDAMENTAÇÃO
// Kalandadze, Norbury, Nærland e Næss (2018) revisaram 41 estudos sobre
// compreensão de linguagem figurada no transtorno do espectro autista e
// encontraram desempenho médio inferior ao de pares com desenvolvimento
// típico (Hedges' g = -0,57), com a metáfora como a forma mais difícil. Dois
// achados do mesmo trabalho são o que define o desenho daqui:
//
//   (1) a diferença está em RESOLVER SENTIDO NÃO LITERAL, não no conteúdo da
//       tarefa; e
//   (2) ela encolhe até deixar de ser significativa quando os grupos são
//       pareados por habilidade linguística — ou seja, o que atrapalha é a
//       demanda de linguagem embutida no enunciado, não a capacidade de
//       aprender o assunto.
//
// A consequência de projeto é direta: se a pergunta de educação financeira
// exige desfazer uma metáfora antes de chegar ao conceito, ela está medindo
// linguagem figurada, não finanças. A variante TEA remove essa camada e
// mantém TUDO o mais igual — mesma habilidade do BCB, mesma faixa etária,
// mesma resposta certa. Não é uma pergunta mais fácil; é a mesma pergunta sem
// o pedágio pragmático.
//
// Esta decisão nasceu de um teste de campo (sessão registrada em áudio) com
// uma criança diagnosticada com TEA: ela acertava o conteúdo e errava os
// enunciados que pediam interpretação, porque respondia ao que estava escrito.
//
// AS SETE REGRAS DE REESCRITA
// R1 figurado   - nenhuma expressão idiomática, metáfora ou metonímia. "Nome
//                 sujo", "no vermelho", "bola de neve", "cilada", "piloto
//                 automático" saem. Quando o termo do mundo real É a metáfora
//                 (cheque especial), o enunciado diz o fato e deixa o rótulo
//                 para a explicação.
// R2 clausulas  - uma proposição por frase. Veio da observação de campo: nas
//                 crianças menores, oração separada por vírgula que mudava o
//                 sentido fazia a pergunta se perder.
// R3 avaliativo - nada de "melhor", "mais sábio", "mais cuidadoso", "vale a
//                 pena". Pedem inferir um padrão normativo não declarado.
//                 Trocados por critério determinado: o que custa menos, o que
//                 sobra mais, o que a lei garante.
// R4 hipotetico - fora o "o que você faria?", cuja resposta honesta pode não
//                 ser a resposta pontuada. Vira pergunta factual com uma única
//                 resposta correta verificável.
// R5 retorico   - fora a pergunta retórica e a negação no enunciado. "Um
//                 brinquedo caro é sempre melhor?" exige perceber que a
//                 pergunta já traz a resposta embutida.
// R6 implicito  - nada subentendido. Quantidade, sujeito e prazo ditos por
//                 extenso ("no segundo ano" -> "no segundo ano de poupança"),
//                 porque a pergunta é sorteada e chega sem a anterior.
// R7 opcoes     - as três alternativas com a mesma forma gramatical e nenhuma
//                 opção-piada: detectar humor também é inferência pragmática.
//
// O QUE NÃO MUDA: a habilidade do BCB, a faixa etária, a recompensa e qual
// alternativa é a correta. Se mudasse, os dois perfis deixariam de ser
// comparáveis e a afirmação do trabalho - mesmo currículo, duas redações -
// seria falsa.
// =============================================================================

/** Qual das sete regras obrigou a reescrita. Mais de uma é comum. */
export type MotivoTea =
  | "figurado"
  | "clausulas"
  | "avaliativo"
  | "hipotetico"
  | "retorico"
  | "implicito"
  | "opcoes";

export interface VarianteTea {
  /** Enunciado literal. Mesmo orçamento de tela do padrão: 2 linhas. */
  enunciado: string;
  /**
   * Só quando as próprias opções carregam figurado, juízo de valor ou piada.
   *
   * MESMA ORDEM do padrão, posição por posição. Existe UM campo `correta`
   * para as duas listas, e ele só continua valendo porque quiz-index gira as
   * duas pela mesma chave, derivada do enunciado PADRÃO. Atenção às legadas:
   * nelas a resposta certa NÃO é a primeira (vieram do banco com a posição
   * real), então copie a ordem que está lá, não a convenção do catálogo novo.
   * Reordenar aqui faz a criança ser reprovada por acertar, e nada na tela
   * denuncia isso - por isso `npm run quiz:validar` confere posição a posição.
   */
  alternativas?: [string, string, string];
  /** Só quando a explicação do padrão usa figurado. */
  explicacao?: string;
  /** Por que esta pergunta precisou de variante. Torna a cobertura auditável. */
  motivos: MotivoTea[];
}
