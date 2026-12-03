/**
 * Carrega o catálogo de perguntas no banco.
 *
 * Idempotente por ENUNCIADO: rodar duas vezes não duplica nada. Não há índice
 * único na coluna, então a checagem é feita aqui — e é por isso que ela
 * compara em minúsculas e sem espaço nas pontas.
 *
 * NÃO apaga nem altera as perguntas que já existem. As tentativas das crianças
 * apontam para `pergunta_quiz.id`, e a regra anti-farm (uma pergunta paga uma
 * vez por criança) depende desses ids. Recriar o catálogo zeraria o histórico
 * e deixaria cada pergunta pagar de novo.
 *
 * Rode com: npm run quiz:seed
 */
import { Prisma, PrismaClient } from "@prisma/client";
import { todasAsPerguntas, type PerguntaSeed } from "./dados/quiz-index";
import { todosOsEnsinamentos } from "./dados/ensinamentos-index";
import { calcularNiveis, requisitosOrfaos } from "./dados/progressao";

const prisma = new PrismaClient();

/**
 * Traduz uma pergunta do arquivo de autoria para as colunas do banco.
 *
 * Existe porque nem todo campo do PerguntaSeed é coluna: `eixo` e `legado` são
 * só de autoria, `bcb` vira `codigoBcb` e `tea` se espalha em três colunas da
 * MESMA linha. Campo novo no seed que não passe por aqui derruba o createMany
 * inteiro com "Unknown argument" — por isso a conversão é um lugar só.
 *
 * As três colunas TEA vão explicitamente a `null` quando não há variante. Isso
 * é o que faz uma variante REMOVIDA do catálogo sumir do banco também: sem o
 * null explícito, o texto antigo continuaria sendo servido para sempre.
 */
function paraOBanco(p: PerguntaSeed) {
  return {
    enunciado: p.enunciado,
    alternativas: p.alternativas,
    correta: p.correta,
    explicacao: p.explicacao,
    faixaEtariaMin: p.faixaEtariaMin,
    faixaEtariaMax: p.faixaEtariaMax,
    recompensaCentavos: p.recompensaCentavos,
    codigoBcb: p.bcb ?? null,
    enunciadoTea: p.tea?.enunciado ?? null,
    // Variante sem alternativas próprias usa as do padrão: gravar null aqui e
    // resolver na leitura evita duas cópias do mesmo texto saindo de sincronia.
    alternativasTea: p.tea?.alternativas ?? Prisma.DbNull,
    explicacaoTea: p.tea?.explicacao ?? null,
  };
}

async function main() {
  const existentes = new Set(
    (await prisma.perguntaQuiz.findMany({ select: { enunciado: true } })).map((q) =>
      q.enunciado.toLowerCase().trim()
    )
  );

  const novas = todasAsPerguntas.filter(
    (p) => !existentes.has(p.enunciado.toLowerCase().trim())
  );

  if (novas.length === 0) {
    console.log("Nada a inserir: todas as perguntas do catálogo já estão no banco.");
  }

  let inseridas = 0;
  if (novas.length > 0) {
    const criadas = await prisma.perguntaQuiz.createMany({ data: novas.map(paraOBanco) });
    inseridas = criadas.count;
  }

  // Perguntas que entraram ANTES desta coluna existir ficaram com codigoBcb
  // nulo e nunca mostrariam ensinamento. Preenche pelo enunciado, que é a
  // chave natural usada na checagem de duplicidade acima.
  let remendadas = 0;
  for (const p of todasAsPerguntas) {
    if (!p.bcb) continue;
    const r = await prisma.perguntaQuiz.updateMany({
      where: { enunciado: p.enunciado, codigoBcb: null },
      data: { codigoBcb: p.bcb },
    });
    remendadas += r.count;
  }
  if (remendadas > 0) console.log(`Preenchido codigoBcb em ${remendadas} perguntas antigas.`);

  // --- Correção de texto em perguntas que já existem -------------------------
  // O seeder nunca MEXEU em pergunta existente, para proteger os ids de que a
  // regra anti-farm depende. Só que isso também impedia CONSERTAR texto: as
  // alternativas encurtadas para caber na tela ficavam só no arquivo e o banco
  // seguia servindo a versão que estourava o display.
  //
  // O id continua intocado. O que muda é o texto, e `correta` junto, porque a
  // posição da resposta é derivada do enunciado pelo embaralhamento
  // determinístico - se o enunciado mudou, o gabarito mudou de lugar.
  let corrigidas = 0;
  for (const p of todasAsPerguntas) {
    const atual = await prisma.perguntaQuiz.findFirst({
      where: { enunciado: p.enunciado },
      select: {
        id: true,
        alternativas: true,
        correta: true,
        explicacao: true,
        enunciadoTea: true,
        alternativasTea: true,
        explicacaoTea: true,
      },
    });
    if (!atual) continue;
    const desejado = paraOBanco(p);
    const igual =
      atual.correta === desejado.correta &&
      JSON.stringify(atual.alternativas) === JSON.stringify(desejado.alternativas) &&
      (atual.explicacao ?? "") === (desejado.explicacao ?? "") &&
      (atual.enunciadoTea ?? "") === (desejado.enunciadoTea ?? "") &&
      (atual.explicacaoTea ?? "") === (desejado.explicacaoTea ?? "") &&
      JSON.stringify(atual.alternativasTea ?? null) ===
        JSON.stringify(p.tea?.alternativas ?? null);
    if (igual) continue;
    await prisma.perguntaQuiz.update({
      where: { id: atual.id },
      data: {
        alternativas: desejado.alternativas,
        correta: desejado.correta,
        explicacao: desejado.explicacao,
        enunciadoTea: desejado.enunciadoTea,
        alternativasTea: desejado.alternativasTea,
        explicacaoTea: desejado.explicacaoTea,
      },
    });
    corrigidas++;
  }
  if (corrigidas > 0) console.log(`Texto corrigido em ${corrigidas} perguntas.`);

  // --- Desativa o que saiu do catálogo ---------------------------------------
  // Reescrever um enunciado cria uma pergunta nova (a checagem de duplicidade
  // é por enunciado), e a versão antiga continuaria sendo sorteada. Desativar
  // em vez de apagar preserva as tentativas já registradas, que apontam para
  // esses ids e são o histórico da criança.
  const doCatalogo = todasAsPerguntas.map((p) => p.enunciado);
  const aposentadas = await prisma.perguntaQuiz.updateMany({
    where: { ativo: true, enunciado: { notIn: doCatalogo } },
    data: { ativo: false },
  });
  if (aposentadas.count > 0) {
    console.log(`Desativadas ${aposentadas.count} perguntas fora do catálogo.`);
  }

  // E o contrário: pergunta que VOLTOU ao catálogo volta a valer. Sem isto,
  // uma desativada numa rodada anterior ficaria morta para sempre mesmo
  // depois de resgatada - o catálogo mandaria em um sentido só.
  const revividas = await prisma.perguntaQuiz.updateMany({
    where: { ativo: false, enunciado: { in: doCatalogo } },
    data: { ativo: true },
  });
  if (revividas.count > 0) {
    console.log(`Reativadas ${revividas.count} perguntas que voltaram ao catálogo.`);
  }

  // --- Ensinamentos e a progressão -----------------------------------------
  // O nível é DERIVADO do grafo de pré-requisitos, nunca escrito à mão. Se o
  // grafo tiver ciclo não existe ordem possível, e gravar um nível inventado
  // faria o sorteio seguir uma progressão falsa sem nada denunciar na tela.
  // Melhor parar aqui: o catálogo anterior continua no ar, intacto.
  const orfaos = requisitosOrfaos(todosOsEnsinamentos);
  if (orfaos.length > 0) {
    throw new Error(
      `Pré-requisito apontando para habilidade sem ensinamento: ${orfaos.join(", ")}`
    );
  }
  const niveis = calcularNiveis(todosOsEnsinamentos);
  if (!niveis) {
    throw new Error("O grafo de pré-requisitos tem ciclo. Nada foi gravado nos ensinamentos.");
  }

  // Upsert por código, porque revisar o TEXTO de um ensinamento é esperado
  // (ao contrário da pergunta, cujo id sustenta o anti-farm).
  for (const e of todosOsEnsinamentos) {
    const campos = {
      eixo: e.eixo,
      titulo: e.titulo,
      paginas: e.paginas,
      requer: e.requer,
      nivel: niveis.get(e.bcb) ?? 0,
      // Explícito a null quando a variante some do catálogo: sem isso, um
      // texto TEA removido continuaria sendo servido para sempre.
      tituloTea: e.tea?.titulo ?? null,
      paginasTea: e.tea?.paginas ?? Prisma.DbNull,
    };
    await prisma.ensinamento.upsert({
      where: { codigoBcb: e.bcb },
      create: { codigoBcb: e.bcb, ...campos },
      update: campos,
    });
  }
  const totalEns = await prisma.ensinamento.count();
  const comTeaEns = await prisma.ensinamento.count({ where: { paginasTea: { not: Prisma.DbNull } } });
  const nivelMax = Math.max(...niveis.values());
  console.log(
    `Ensinamentos no catálogo: ${totalEns} (${comTeaEns} com redação literal), ` +
      `progressão em ${nivelMax + 1} níveis.`
  );

  const total = await prisma.perguntaQuiz.count({ where: { ativo: true } });
  console.log(`Inseridas ${inseridas} perguntas. Catálogo ativo agora: ${total}.`);

  const comTea = await prisma.perguntaQuiz.count({
    where: { ativo: true, enunciadoTea: { not: null } },
  });
  console.log(`Com redação literal (TEA): ${comTea}.`);

  const porFaixa = await prisma.perguntaQuiz.groupBy({
    where: { ativo: true },
    by: ["faixaEtariaMin", "faixaEtariaMax"],
    _count: true,
    orderBy: { faixaEtariaMin: "asc" },
  });
  for (const f of porFaixa) {
    console.log(`  ${f.faixaEtariaMin}-${f.faixaEtariaMax} anos: ${f._count}`);
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
