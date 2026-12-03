import { prisma } from "../lib/prisma";
import { calcularIdade } from "../lib/idade";
import { LimiteAtingidoError, NaoEncontradoError, ProibidoError } from "../lib/erros";
import { buscarDoResponsavelOuFalhar } from "./crianca.service";

/**
 * Começo do dia no fuso do servidor. O limite é "por dia" na vida real da
 * família, então acompanha o relógio de quem opera o sistema.
 */
function inicioDoDia(): Date {
  const agora = new Date();
  return new Date(agora.getFullYear(), agora.getMonth(), agora.getDate());
}

/** Tentativas de hoje: contam acertos E erros — a cota é de uso, não de ganho. */
async function respondidasHoje(criancaId: number): Promise<number> {
  return prisma.tentativaQuiz.count({
    where: { criancaId, criadoEm: { gte: inicioDoDia() } },
  });
}

/** Lança 429 quando a criança já esgotou a cota definida pelo responsável. */
async function exigirCotaDisponivel(
  criancaId: number,
  limite: number | null
): Promise<void> {
  if (limite === null) return;
  const usadas = await respondidasHoje(criancaId);
  if (usadas >= limite) {
    throw new LimiteAtingidoError("Limite de perguntas de hoje já foi atingido");
  }
}


/**
 * O ensinamento da habilidade desta pergunta, ou null.
 *
 * Devolve null quando a criança JÁ VIU este ensinamento hoje. "Já viu" é
 * deduzido de `tentativa_quiz`: se ela respondeu hoje outra pergunta da mesma
 * habilidade do BCB, o texto já passou pelos olhos dela nesta sessão. Isso
 * evita uma tabela de controle e um endpoint a mais no cofrinho - o
 * dispositivo não precisa avisar nada, e continua sem ser fonte de verdade.
 *
 * Perguntas legadas carregam `codigo_bcb = "legado"`: não são habilidade do
 * BCB e não têm ensinamento. Vão direto à pergunta, como antes.
 */
async function ensinamentoPara(
  criancaId: number,
  codigoBcb: string | null,
  perfilTea: boolean
) {
  if (!codigoBcb || codigoBcb === "legado") return null;

  const ensinamento = await prisma.ensinamento.findUnique({
    where: { codigoBcb },
    select: { titulo: true, paginas: true, tituloTea: true, paginasTea: true },
  });
  if (!ensinamento) return null;

  const jaViuHoje = await prisma.tentativaQuiz.findFirst({
    where: {
      criancaId,
      criadoEm: { gte: inicioDoDia() },
      pergunta: { codigoBcb },
    },
    select: { id: true },
  });
  if (jaViuHoje) return null;

  // Mesma regra das perguntas: a variante literal só entra se existir, e o
  // título do padrão é reaproveitado quando a variante não traz um próprio.
  if (perfilTea && ensinamento.paginasTea) {
    return {
      titulo: ensinamento.tituloTea ?? ensinamento.titulo,
      paginas: ensinamento.paginasTea,
    };
  }
  return { titulo: ensinamento.titulo, paginas: ensinamento.paginas };
}

/**
 * A FRENTE DE APRENDIZAGEM desta criança: entre as perguntas elegíveis, as que
 * ela tem condição de estudar AGORA.
 *
 * POR QUE ISTO EXISTE
 * O sorteio sempre foi aleatório entre as elegíveis, e com isso a criança
 * podia ler "o que é a fatura" antes de saber o que é crédito. Os textos
 * estavam certos e mesmo assim não construíam nada, porque chegavam sem ordem.
 * Ausubel (1968): material novo só se fixa quando encontra uma ideia anterior
 * onde ancorar. Mayer (2009), princípio de pré-treinamento: conhecer antes os
 * conceitos-chave desloca parte do processamento para um episódio anterior e
 * alivia a memória de trabalho na lição principal.
 *
 * AS DUAS DEFINIÇÕES QUE SUSTENTAM ISTO
 * - CONSOLIDADA: a criança acertou pelo menos uma pergunta da habilidade, OU
 *   já tentou todas as que existem para a idade dela. A segunda metade é uma
 *   válvula de escape deliberada: sem ela, quem erra sempre ficaria preso no
 *   mesmo nível para sempre. A progressão garante ORDEM DE EXPOSIÇÃO, não
 *   domínio - prometer domínio com 1 a 4 perguntas por habilidade seria falso.
 * - LIBERADA: todos os pré-requisitos do ensinamento estão consolidados.
 *
 * PERGUNTA SEM ENSINAMENTO (legadas, e as 62 habilidades ainda sem texto) não
 * tem pré-requisito nenhum, então está sempre liberada. Não faria sentido
 * trancar atrás de uma progressão a que ela não pertence.
 *
 * E dentro da frente o sorteio continua ALEATÓRIO, de propósito: Rohrer e
 * Taylor (2007) mostram que intercalar tipos diferentes de exercício supera
 * praticá-los em blocos. Ordem entre níveis, variedade dentro do nível.
 */
async function frenteDeAprendizagem(
  criancaId: number,
  elegiveis: { id: number; codigoBcb: string | null }[]
): Promise<Set<number>[] | null> {
  const codigos = [
    ...new Set(
      elegiveis.map((e) => e.codigoBcb).filter((c): c is string => !!c && c !== "legado")
    ),
  ];
  if (codigos.length === 0) return null;

  const ensinamentos = await prisma.ensinamento.findMany({
    where: { codigoBcb: { in: codigos } },
    select: { codigoBcb: true, requer: true },
  });
  // Faixa etária sem progressão escrita (6-7 e 10-13 hoje): nada a ordenar, e
  // o sorteio segue como sempre foi.
  if (ensinamentos.length === 0) return null;

  const tentativas = await prisma.tentativaQuiz.findMany({
    where: { criancaId, perguntaId: { in: elegiveis.map((e) => e.id) } },
    select: { perguntaId: true, acertou: true },
  });

  const totalPorCodigo = new Map<string, number>();
  const codigoDaPergunta = new Map<number, string>();
  for (const e of elegiveis) {
    if (!e.codigoBcb || e.codigoBcb === "legado") continue;
    codigoDaPergunta.set(e.id, e.codigoBcb);
    totalPorCodigo.set(e.codigoBcb, (totalPorCodigo.get(e.codigoBcb) ?? 0) + 1);
  }

  const tentadasPorCodigo = new Map<string, Set<number>>();
  const acertouCodigo = new Set<string>();
  for (const t of tentativas) {
    const codigo = codigoDaPergunta.get(t.perguntaId);
    if (!codigo) continue;
    if (!tentadasPorCodigo.has(codigo)) tentadasPorCodigo.set(codigo, new Set());
    tentadasPorCodigo.get(codigo)!.add(t.perguntaId);
    if (t.acertou) acertouCodigo.add(codigo);
  }

  const consolidada = (codigo: string) =>
    acertouCodigo.has(codigo) ||
    (tentadasPorCodigo.get(codigo)?.size ?? 0) >= (totalPorCodigo.get(codigo) ?? 0);

  const liberados = new Set<string>();
  const naFrente = new Set<string>();
  for (const e of ensinamentos) {
    const requer = Array.isArray(e.requer) ? (e.requer as unknown[]).map(String) : [];
    if (!requer.every(consolidada)) continue;
    liberados.add(e.codigoBcb);
    if (!consolidada(e.codigoBcb)) naFrente.add(e.codigoBcb);
  }

  const comEnsinamento = new Set(ensinamentos.map((e) => e.codigoBcb));
  const semProgressao = (id: number) => {
    const codigo = codigoDaPergunta.get(id);
    return !codigo || !comEnsinamento.has(codigo);
  };
  const ids = (filtro: (id: number) => boolean) =>
    new Set(elegiveis.filter((e) => filtro(e.id)).map((e) => e.id));

  // Três conjuntos em ordem de preferência, e a ordem foi decidida por uma
  // simulação: na primeira versão as perguntas SEM ensinamento entravam na
  // frente junto com as outras, e como são 13 elegíveis contra 3 do nível 0,
  // dez das catorze primeiras perguntas de uma criança nova eram legadas. A
  // progressão existia e não aparecia. Agora elas são o terceiro conjunto:
  // continuam sendo sorteadas, mas depois do que tem texto para ensinar.
  return [
    // 1. liberadas e ainda não consolidadas: é aqui que a criança aprende algo
    //    novo com um ensinamento que ela tem condição de entender.
    ids((id) => !semProgressao(id) && naFrente.has(codigoDaPergunta.get(id)!)),
    // 2. liberadas, já consolidadas: revisão do que ela já viu. Entra quando a
    //    frente acabou, e é revisão espaçada de graça (Cepeda et al., 2006).
    ids((id) => !semProgressao(id) && liberados.has(codigoDaPergunta.get(id)!)),
    // 3. sem ensinamento escrito: legadas e as 62 habilidades ainda sem texto.
    //    Não têm pré-requisito e não têm o que ensinar antes, então não
    //    pertencem à progressão - mas continuam valendo recompensa.
    ids(semProgressao),
  ];
}

/**
 * Escolhe qual redação da pergunta vai para a tela.
 *
 * É a MESMA pergunta nos dois casos: mesmo id, mesma habilidade do BCB, mesma
 * alternativa correta. O que muda é só o texto, e só quando a criança tem o
 * marcador `perfilTea` E existe redação literal escrita para ela.
 *
 * `alternativasTea` nula não é lacuna: quer dizer que as opções do padrão já
 * são literais e são reaproveitadas. Elas podem ser, porque as duas listas são
 * giradas pela mesma chave na montagem do catálogo — a posição da resposta
 * certa é a mesma nos dois perfis, e por isso `correta` continua valendo.
 *
 * O dispositivo não participa dessa decisão e não precisa saber dela: ele
 * desenha o que chega. Nenhuma linha de firmware muda por causa deste recurso.
 */
function redacaoDe(
  pergunta: {
    enunciado: string;
    alternativas: unknown;
    explicacao: string | null;
    enunciadoTea: string | null;
    alternativasTea: unknown;
    explicacaoTea: string | null;
  },
  perfilTea: boolean
) {
  if (!perfilTea || !pergunta.enunciadoTea) {
    return {
      enunciado: pergunta.enunciado,
      alternativas: pergunta.alternativas,
      explicacao: pergunta.explicacao,
      literal: false,
    };
  }
  return {
    enunciado: pergunta.enunciadoTea,
    alternativas: pergunta.alternativasTea ?? pergunta.alternativas,
    explicacao: pergunta.explicacaoTea ?? pergunta.explicacao,
    literal: true,
  };
}

async function perguntasDesabilitadasPara(criancaId: number): Promise<number[]> {
  const desabilitadas = await prisma.preferenciaQuizCrianca.findMany({
    where: { criancaId, habilitada: false },
    select: { perguntaId: true },
  });

  return desabilitadas.map((d) => d.perguntaId);
}

export async function buscarProximaPergunta(criancaId: number) {
  const crianca = await prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } });

  if (!crianca.quizHabilitado) {
    throw new ProibidoError("Quiz desabilitado para esta criança");
  }

  await exigirCotaDisponivel(criancaId, crianca.limiteQuizDiario);

  const idade = calcularIdade(crianca.dataNasc);
  const idsDesabilitados = await perguntasDesabilitadasPara(criancaId);

  const where = {
    ativo: true,
    faixaEtariaMin: { lte: idade },
    faixaEtariaMax: { gte: idade },
    ...(idsDesabilitados.length > 0 ? { id: { notIn: idsDesabilitados } } : {}),
  };

  const elegiveis = await prisma.perguntaQuiz.findMany({
    where,
    select: { id: true, codigoBcb: true },
  });
  const total = elegiveis.length;
  if (total === 0) {
    throw new NaoEncontradoError("Nenhuma pergunta disponível para esta faixa etária");
  }

  // Sorteia PREFERINDO as que ainda não renderam recompensa. Sem isso, com
  // catálogo pequeno a criança reencontrava perguntas já pagas o tempo todo e
  // recebia "você já ganhou essa" sem entender o motivo. Só quando todas as
  // elegíveis já foram pagas é que o sorteio volta a considerar o catálogo
  // inteiro — aí a repetição é inevitável, e aceitável.
  const jaPagas = await prisma.tentativaQuiz.findMany({
    where: { criancaId, recompensada: true },
    select: { perguntaId: true },
    distinct: ["perguntaId"],
  });
  const idsPagos = new Set(jaPagas.map((t) => t.perguntaId));
  const naoPagas = elegiveis.filter((p) => !idsPagos.has(p.id));
  const sorteaveis = naoPagas.length > 0 ? naoPagas : elegiveis;

  // A progressão entra DEPOIS da preferência por não-pagas, e só estreita o
  // que já estava disponível: ela nunca oferece pergunta que a criança não
  // poderia receber antes. Se o filtro esvaziar o conjunto (faixa sem
  // progressão escrita, ou tudo já consolidado), o sorteio volta a ser o de
  // sempre — a ordem é uma melhoria, não um pré-requisito de funcionamento.
  const camadas = await frenteDeAprendizagem(criancaId, elegiveis);
  let finalistas = sorteaveis;
  for (const camada of camadas ?? []) {
    const nesta = sorteaveis.filter((p) => camada.has(p.id));
    if (nesta.length > 0) {
      finalistas = nesta;
      break;
    }
  }

  const idSorteado = finalistas[Math.floor(Math.random() * finalistas.length)].id;
  const pergunta = await prisma.perguntaQuiz.findUniqueOrThrow({ where: { id: idSorteado } });

  // "Pergunta X de Y": como a seleção é sempre aleatória (não existe uma
  // sequência fixa de sessão), X aqui é quantas perguntas elegíveis distintas
  // essa criança já tentou pelo menos uma vez — progresso no catálogo, não
  // posição numa lista ordenada.
  const tentativasDistintas = await prisma.tentativaQuiz.findMany({
    where: { criancaId, perguntaId: { in: elegiveis.map((p) => p.id) } },
    distinct: ["perguntaId"],
    select: { perguntaId: true },
  });

  const ensinamento = await ensinamentoPara(criancaId, pergunta.codigoBcb, crianca.perfilTea);
  const redacao = redacaoDe(pergunta, crianca.perfilTea);

  // A resposta correta nunca é enviada ao dispositivo.
  return {
    id: pergunta.id,
    enunciado: redacao.enunciado,
    alternativas: redacao.alternativas,
    recompensaCentavos: pergunta.recompensaCentavos,
    respondidas: tentativasDistintas.length,
    total,
    // null = vai direto à pergunta (sem ensinamento escrito, ou já visto hoje).
    ensinamento,
  };
}

export async function responder(
  criancaId: number,
  dados: { perguntaId: number; alternativaEscolhida: number; idempotencyKey: string }
) {
  const crianca = await prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } });

  if (!crianca.quizHabilitado) {
    // Defesa em profundidade: mesmo que o ESP32 tenha uma pergunta em cache
    // de antes do desligamento, nenhum crédito é gerado.
    throw new ProibidoError("Quiz desabilitado para esta criança");
  }

  // Mesma razão: a cota pode ter se esgotado entre buscar a pergunta e
  // responder, e o dispositivo não é fonte confiável para essa contagem.
  await exigirCotaDisponivel(criancaId, crianca.limiteQuizDiario);

  const pergunta = await prisma.perguntaQuiz.findUnique({ where: { id: dados.perguntaId } });
  if (!pergunta) {
    throw new NaoEncontradoError("Pergunta não encontrada");
  }

  const acertou = dados.alternativaEscolhida === pergunta.correta;
  // `correta` vale para os dois perfis: as duas listas de alternativas são
  // giradas pela mesma chave, então a resposta certa está no mesmo índice.
  const { explicacao } = redacaoDe(pergunta, crianca.perfilTea);

  if (!acertou) {
    // Guardamos também os erros — alimentam a análise quantitativa do TCC
    // (Seção 4.1) — mas nenhum crédito é gerado.
    await prisma.tentativaQuiz.create({
      data: { criancaId, perguntaId: pergunta.id, acertou: false, recompensada: false },
    });

    return { acertou: false, recompensada: false, explicacao };
  }

  return prisma.$transaction(async (tx) => {
    // Camada de idempotência: o ESP32 pode reenviar a mesma resposta após um
    // timeout. Mesma chave já processada → devolve o resultado anterior sem
    // creditar de novo (Seção 2.4 / 6.3).
    const transacaoExistente = await tx.transacao.findUnique({
      where: { idempotencyKey: dados.idempotencyKey },
    });
    if (transacaoExistente) {
      return {
        acertou: true,
        recompensada: true,
        transacao: transacaoExistente,
        explicacao,
      };
    }

    // Camada anti-farm: esta pergunta já rendeu recompensa antes (com outra
    // chave) — não credita de novo, mesmo assim registra a tentativa (Seção 4.1).
    const jaRecompensadaAntes = await tx.tentativaQuiz.findFirst({
      where: { criancaId, perguntaId: pergunta.id, recompensada: true },
    });

    await tx.tentativaQuiz.create({
      data: { criancaId, perguntaId: pergunta.id, acertou: true, recompensada: !jaRecompensadaAntes },
    });

    if (jaRecompensadaAntes) {
      const transacaoAnterior = await tx.transacao.findFirst({
        where: { criancaId, origemTipo: "quiz", origemId: pergunta.id },
      });
      return {
        acertou: true,
        recompensada: false,
        transacao: transacaoAnterior,
        explicacao,
      };
    }

    // Recompensa padrão da criança (se definida pelo responsável) sobrescreve
    // o valor da pergunta no catálogo global.
    const valorCentavos = crianca.recompensaPadraoQuizCentavos ?? pergunta.recompensaCentavos;

    // @@unique([criancaId, origemTipo, origemId]) barra qualquer duplicidade
    // que escape a esta checagem (ex.: duas requisições concorrentes).
    const transacao = await tx.transacao.create({
      data: {
        criancaId,
        tipo: "RECOMPENSA_QUIZ",
        valorCentavos,
        origemTipo: "quiz",
        origemId: pergunta.id,
        idempotencyKey: dados.idempotencyKey,
      },
    });

    return { acertou: true, recompensada: true, transacao, explicacao };
  });
}

export async function listarCatalogoPorCrianca(responsavelId: number, criancaId: number) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  const [crianca, perguntas, preferencias] = await Promise.all([
    prisma.crianca.findUniqueOrThrow({ where: { id: criancaId } }),
    prisma.perguntaQuiz.findMany({ where: { ativo: true }, orderBy: { id: "asc" } }),
    prisma.preferenciaQuizCrianca.findMany({ where: { criancaId } }),
  ]);

  const mapaPreferencias = new Map(preferencias.map((p) => [p.perguntaId, p.habilitada]));

  return {
    quizHabilitado: crianca.quizHabilitado,
    recompensaPadraoCentavos: crianca.recompensaPadraoQuizCentavos,
    limiteQuizDiario: crianca.limiteQuizDiario,
    perfilTea: crianca.perfilTea,
    respondidasHoje: await respondidasHoje(criancaId),
    // O catálogo mostra ao responsável EXATAMENTE o texto que o cofrinho vai
    // exibir para esta criança. Mostrar o padrão com o marcador ligado faria
    // ele revisar uma pergunta que o filho nunca vê.
    perguntas: perguntas.map((pergunta) => {
      const redacao = redacaoDe(pergunta, crianca.perfilTea);
      return {
        id: pergunta.id,
        enunciado: redacao.enunciado,
        alternativas: redacao.alternativas,
        correta: pergunta.correta,
        faixaEtariaMin: pergunta.faixaEtariaMin,
        faixaEtariaMax: pergunta.faixaEtariaMax,
        recompensaCentavos: pergunta.recompensaCentavos,
        habilitada: mapaPreferencias.get(pergunta.id) ?? true,
        /** O texto acima é a redação literal? Falso = padrão nos dois perfis. */
        redacaoLiteral: redacao.literal,
        /** Existe redação literal escrita, mesmo que o marcador esteja desligado. */
        temRedacaoLiteral: pergunta.enunciadoTea !== null,
      };
    }),
  };
}

/**
 * Liga ou desliga a redação literal (perfil TEA) para uma criança.
 *
 * Não apaga nem recalcula nada: o histórico, as recompensas já pagas e a regra
 * anti-farm seguem iguais, porque a pergunta é a MESMA linha nos dois perfis.
 * Ligar e desligar é reversível e não custa progresso — foi o que permitiu
 * testar o recurso com a criança sem arriscar o que ela já tinha ganhado.
 */
export async function definirPerfilTea(
  responsavelId: number,
  criancaId: number,
  perfilTea: boolean
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  await prisma.crianca.update({ where: { id: criancaId }, data: { perfilTea } });

  const comRedacao = await prisma.perguntaQuiz.count({
    where: { ativo: true, enunciadoTea: { not: null } },
  });

  return { criancaId, perfilTea, perguntasComRedacaoLiteral: comRedacao };
}

export async function definirPreferenciaPergunta(
  responsavelId: number,
  perguntaId: number,
  dados: { criancaId: number; habilitada: boolean }
) {
  await buscarDoResponsavelOuFalhar(dados.criancaId, responsavelId);

  const pergunta = await prisma.perguntaQuiz.findUnique({ where: { id: perguntaId } });
  if (!pergunta) {
    throw new NaoEncontradoError("Pergunta não encontrada");
  }

  await prisma.preferenciaQuizCrianca.upsert({
    where: { criancaId_perguntaId: { criancaId: dados.criancaId, perguntaId } },
    create: { criancaId: dados.criancaId, perguntaId, habilitada: dados.habilitada },
    update: { habilitada: dados.habilitada },
  });

  return { perguntaId, criancaId: dados.criancaId, habilitada: dados.habilitada };
}

export async function definirRecompensaPadrao(
  responsavelId: number,
  criancaId: number,
  recompensaPadraoCentavos: number | null
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  await prisma.crianca.update({
    where: { id: criancaId },
    data: { recompensaPadraoQuizCentavos: recompensaPadraoCentavos },
  });

  return { criancaId, recompensaPadraoCentavos };
}

/**
 * Define o teto diário de perguntas respondidas. `null` remove o limite.
 * Não mexe em nada já respondido hoje: baixar o limite abaixo do que a criança
 * já usou simplesmente encerra o quiz até amanhã, sem desfazer recompensas.
 */
export async function definirLimiteDiario(
  responsavelId: number,
  criancaId: number,
  limiteDiario: number | null
) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  await prisma.crianca.update({
    where: { id: criancaId },
    data: { limiteQuizDiario: limiteDiario },
  });

  return {
    criancaId,
    limiteQuizDiario: limiteDiario,
    respondidasHoje: await respondidasHoje(criancaId),
  };
}

export async function definirStatusQuiz(responsavelId: number, criancaId: number, habilitado: boolean) {
  await buscarDoResponsavelOuFalhar(criancaId, responsavelId);

  await prisma.crianca.update({
    where: { id: criancaId },
    data: { quizHabilitado: habilitado },
  });

  return { criancaId, quizHabilitado: habilitado };
}
