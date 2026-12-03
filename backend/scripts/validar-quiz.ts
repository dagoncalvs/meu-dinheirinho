/**
 * Confere o catálogo de perguntas ANTES de ele entrar no banco.
 *
 * Duzentas perguntas escritas à mão não se revisam com o olho. O que este
 * script pega e um leitor humano deixaria passar:
 *  - enunciado ou alternativa que não cabe na tela de 320x240;
 *  - caractere fora do Latin-1, que o cofrinho desenharia como retângulo;
 *  - pergunta repetida (inclusive contra as que já estão no banco);
 *  - alternativa repetida dentro da mesma pergunta;
 *  - resposta certa sempre na mesma posição — o jeito mais fácil de ensinar
 *    a criança a chutar "a primeira" e acertar.
 *
 * Rode com: npm run quiz:validar
 */
import {
  todasAsPerguntas,
  chavesTeaOrfas,
  perguntas6a7,
  perguntas8a9,
  perguntas10a13,
  perguntasLegadas,
  type PerguntaSeed,
} from "../prisma/dados/quiz-index";
import { variantesTea } from "../prisma/dados/quiz-tea";
import { todosOsEnsinamentos } from "../prisma/dados/ensinamentos-index";
import { conferirPergunta, conferirEnsinamento } from "../prisma/dados/tela";
import { calcularNiveis, requisitosOrfaos, trilha } from "../prisma/dados/progressao";
import {
  habilidadeExiste,
  habilidadesDoAno,
  anoEscolarDe,
  idadeTipicaDoAno,
  FONTE_MATRIZ,
} from "../prisma/dados/matriz";
import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

/**
 * A rotação que o catálogo aplicou a esta pergunta, deduzida do resultado.
 *
 * Deduzir em vez de reimportar `rotacaoDe` é de propósito: reimportar a mesma
 * função que gerou o dado faria a checagem concordar consigo mesma. Aqui o
 * número sai do deslocamento observado nas alternativas do PADRÃO, e é com
 * ele que a lista TEA é conferida — se os dois lados giraram diferente, não
 * existe k que explique as duas, e a conferência falha.
 */
function rotacaoEsperada(girada: PerguntaSeed, crua: PerguntaSeed): number {
  for (let k = 0; k < 3; k++) {
    if (girada.alternativas.every((alt, i) => alt === crua.alternativas[(i + k) % 3])) return k;
  }
  return 0;
}

const problemas: string[] = [];
const avisos: string[] = [];

function erro(p: PerguntaSeed, msg: string) {
  problemas.push(`[${p.bcb}] "${p.enunciado.slice(0, 44)}..." -> ${msg}`);
}

/**
 * Tamanho acima do orçamento de tela. Nas perguntas herdadas isso é dívida
 * conhecida e vira aviso; no catálogo novo continua sendo erro, senão o limite
 * deixaria de valer para quem foi escrito sob ele.
 */
function erroTamanho(p: PerguntaSeed, msg: string) {
  if (p.legado) avisos.push(`[legado] "${p.enunciado.slice(0, 40)}..." -> ${msg}`);
  else erro(p, msg);
}

/** As fontes embarcadas no cofrinho são Latin-1; fora disso vira retângulo. */
function foraDoLatin1(texto: string): string[] {
  return [...texto].filter((c) => c.charCodeAt(0) > 0xff);
}

async function main() {
  const vistos = new Map<string, number>();

  for (const p of todasAsPerguntas) {
    // Medição em PIXEL, não contagem de caractere. A fonte é proporcional:
    // "MMMM" ocupa 53 px e "iiii" ocupa 17, então contar letra aprova texto
    // que não cabe - foi exatamente o que fez as 215 perguntas do catálogo
    // estourarem a tela no primeiro teste com uma criança.
    for (const f of conferirPergunta(p)) {
      erroTamanho(p, `${f.campo} ocupa ${f.linhas} linhas (max ${f.maximo}, ${f.larguraPx}px)`);
    }
    if (!p.explicacao.trim()) erro(p, "sem explicação");

    for (const campo of [p.enunciado, ...p.alternativas, p.explicacao]) {
      const fora = foraDoLatin1(campo);
      if (fora.length) erro(p, `caractere fora do Latin-1: ${fora.join(" ")}`);
    }

    if (p.alternativas.length !== 3) erro(p, "não tem exatamente 3 alternativas");
    if (new Set(p.alternativas).size !== p.alternativas.length) {
      erro(p, "tem alternativas repetidas");
    }
    if (p.correta < 0 || p.correta > 2) erro(p, `correta fora de 0..2 (${p.correta})`);

    if (p.faixaEtariaMin > p.faixaEtariaMax) erro(p, "faixa etária invertida");

    // --- variante TEA ------------------------------------------------------
    // Mesma tela, mesmo orçamento: a redação literal costuma ficar mais longa
    // (separar orações e dizer o que estava subentendido gasta caractere), e é
    // justamente por isso que ela precisa ser medida como qualquer outro texto.
    if (p.tea) {
      const alternativasTea = p.tea.alternativas ?? p.alternativas;
      for (const f of conferirPergunta({
        enunciado: p.tea.enunciado,
        alternativas: alternativasTea,
        explicacao: p.tea.explicacao ?? p.explicacao,
      })) {
        erroTamanho(p, `TEA: ${f.campo} ocupa ${f.linhas} linhas (max ${f.maximo}, ${f.larguraPx}px)`);
      }

      for (const campo of [p.tea.enunciado, ...alternativasTea, p.tea.explicacao ?? ""]) {
        const fora = foraDoLatin1(campo);
        if (fora.length) erro(p, `TEA: caractere fora do Latin-1: ${fora.join(" ")}`);
      }

      if (alternativasTea.length !== 3) erro(p, "TEA: não tem exatamente 3 alternativas");
      if (new Set(alternativasTea).size !== alternativasTea.length) {
        erro(p, "TEA: tem alternativas repetidas");
      }
      if (!p.tea.motivos.length) erro(p, "TEA: variante sem motivo declarado");

      // Variante idêntica ao padrão é ruído: infla a cobertura no relatório
      // sem ter adaptado nada, e esconde quais perguntas deram trabalho.
      const mesmoEnunciado = p.tea.enunciado === p.enunciado;
      const mesmasAlt =
        !p.tea.alternativas ||
        JSON.stringify(p.tea.alternativas) === JSON.stringify(p.alternativas);
      const mesmaExp = !p.tea.explicacao || p.tea.explicacao === p.explicacao;
      if (mesmoEnunciado && mesmasAlt && mesmaExp) {
        erro(p, "TEA: variante idêntica ao padrão (remova a entrada de quiz-tea.ts)");
      }
    }

    const chave = p.enunciado.toLowerCase().trim();
    vistos.set(chave, (vistos.get(chave) ?? 0) + 1);
    if (vistos.get(chave)! > 1) erro(p, "enunciado repetido dentro do catálogo");
  }

  // Colisão com perguntas que NÃO vieram deste catálogo (as 15 originais, ou
  // qualquer uma cadastrada à mão). Comparar com o banco inteiro acusaria as
  // próprias perguntas do catálogo depois do primeiro seed.
  const doCatalogo = new Set(todasAsPerguntas.map((p) => p.enunciado.toLowerCase().trim()));
  const jaNoBanco = await prisma.perguntaQuiz.findMany({ select: { enunciado: true } });
  const deFora = new Set(
    jaNoBanco.map((q) => q.enunciado.toLowerCase().trim()).filter((e) => !doCatalogo.has(e))
  );
  for (const p of todasAsPerguntas) {
    if (deFora.has(p.enunciado.toLowerCase().trim())) {
      erro(p, "enunciado colide com uma pergunta já cadastrada fora do catálogo");
    }
  }
  const jaSemeadas = [...doCatalogo].filter((e) =>
    jaNoBanco.some((q) => q.enunciado.toLowerCase().trim() === e)
  ).length;
  avisos.push(`${jaSemeadas} de ${todasAsPerguntas.length} já estão no banco`);

  // Distribuição da resposta certa. Com 200 perguntas, cada posição deveria
  // ficar perto de 1/3. Muito longe disso é um padrão que a criança aprende.
  const posicoes = [0, 0, 0];
  for (const p of todasAsPerguntas) posicoes[p.correta]++;
  const esperado = todasAsPerguntas.length / 3;
  for (let i = 0; i < 3; i++) {
    if (Math.abs(posicoes[i] - esperado) > esperado * 0.35) {
      avisos.push(
        `resposta certa na posição ${i} em ${posicoes[i]} de ${todasAsPerguntas.length} perguntas`
      );
    }
  }

  // ---- relatório ----
  const porFaixa = new Map<string, number>();
  const porEixo = new Map<string, number>();
  const porAnoBcb = new Map<string, number>();
  for (const p of todasAsPerguntas) {
    const f = `${p.faixaEtariaMin}-${p.faixaEtariaMax}`;
    porFaixa.set(f, (porFaixa.get(f) ?? 0) + 1);
    porEixo.set(p.eixo, (porEixo.get(p.eixo) ?? 0) + 1);
    // As legadas não vêm da matriz: `bcb` nelas é "legado", e fatiar isso
    // produzia uma linha "gaº ano" no relatório.
    const ano = p.legado ? "legado" : p.bcb.slice(2, 4);
    porAnoBcb.set(ano, (porAnoBcb.get(ano) ?? 0) + 1);
  }

  console.log(`\nCatálogo: ${todasAsPerguntas.length} perguntas`);
  console.log("\nPor faixa etária:");
  for (const [f, n] of [...porFaixa].sort()) console.log(`  ${f} anos  ${n}`);
  console.log("\nPor eixo da Matriz BCB:");
  for (const [e, n] of [...porEixo].sort()) console.log(`  ${e}  ${n}`);
  console.log("\nPor ano do Fundamental (origem da habilidade):");
  for (const [a, n] of [...porAnoBcb].sort()) {
    console.log(a === "legado" ? `  legadas  ${n}` : `  ${a}º ano  ${n}`);
  }
  console.log(`\nResposta certa por posição: A=${posicoes[0]} B=${posicoes[1]} C=${posicoes[2]}`);
  const habilidades = new Set(
    todasAsPerguntas.filter((p) => !p.legado).map((p) => p.bcb)
  );
  console.log(`Habilidades BCB distintas cobertas: ${habilidades.size}`);

  // --- O invariante que sustenta os dois perfis ----------------------------
  // Existe UM campo `correta` para as DUAS listas de alternativas, e isso só
  // se sustenta enquanto as duas forem giradas pela MESMA chave.
  //
  // Sobre o alcance desta checagem, para não dar falsa segurança: ela não
  // prova que a variante foi escrita na ordem certa. Correspondência entre
  // "Depósito" no padrão e "Depósito" na variante é semântica, e código não
  // lê sentido. O que ela pega é regressão no embaralhamento - alguém girar
  // uma lista e não a outra, ou inverter o sinal da rotação em um dos lados.
  const cruas = new Map<string, PerguntaSeed>();
  for (const p of [...perguntas6a7, ...perguntas8a9, ...perguntas10a13, ...perguntasLegadas]) {
    cruas.set(p.enunciado, p);
  }
  for (const p of todasAsPerguntas) {
    const crua = cruas.get(p.enunciado);
    if (!crua) continue;

    if (p.alternativas[p.correta] !== crua.alternativas[crua.correta]) {
      erro(p, "o embaralhamento moveu a resposta certa para outra alternativa");
    }

    const teaCru = variantesTea[p.enunciado]?.alternativas;
    if (p.tea?.alternativas && teaCru) {
      const giradaIgual = p.tea.alternativas.every(
        (alt, i) => alt === teaCru[(i + rotacaoEsperada(p, crua)) % 3]
      );
      if (!giradaIgual) {
        erro(p, "TEA: variante girada por chave diferente da do padrão");
      }
    }

    // O que o código NÃO consegue conferir, ele pelo menos aponta. Nas
    // perguntas legadas a resposta certa não é a primeira - elas vieram do
    // banco com a posição real - e quem escreve a variante seguindo a
    // convenção do catálogo novo ("a certa primeiro") desalinha o gabarito
    // sem que nada na tela mude. Foi o que aconteceu duas vezes aqui.
    if (p.tea?.alternativas && crua.correta !== 0) {
      avisos.push(
        `[TEA] "${p.enunciado.slice(0, 40)}..." tem a certa no índice ${crua.correta} ` +
          `(não na primeira): confira na mão se a variante respeita essa ordem`
      );
    }
  }

  // --- Variantes TEA -------------------------------------------------------
  // quiz-tea.ts é indexado pelo ENUNCIADO PADRÃO. Reescrever um enunciado no
  // catálogo quebraria essa ligação em silêncio e a criança com marcador TEA
  // voltaria a receber o texto figurado sem ninguém notar. Aqui isso é erro.
  for (const orfa of chavesTeaOrfas()) {
    problemas.push(`[TEA] chave sem pergunta correspondente: "${orfa.slice(0, 60)}"`);
  }

  const comTea = todasAsPerguntas.filter((p) => p.tea);
  const porMotivo = new Map<string, number>();
  for (const p of comTea) {
    for (const m of p.tea!.motivos) porMotivo.set(m, (porMotivo.get(m) ?? 0) + 1);
  }
  const teaPorFaixa = new Map<string, number>();
  for (const p of comTea) {
    const f = `${p.faixaEtariaMin}-${p.faixaEtariaMax}`;
    teaPorFaixa.set(f, (teaPorFaixa.get(f) ?? 0) + 1);
  }

  const pct = ((comTea.length / todasAsPerguntas.length) * 100).toFixed(0);
  console.log(
    `\nRedação literal (TEA): ${comTea.length} de ${todasAsPerguntas.length} perguntas (${pct}%)`
  );
  console.log(
    `  as outras ${todasAsPerguntas.length - comTea.length} já passam nas sete regras e são servidas iguais aos dois perfis`
  );
  console.log("\nPor faixa etária:");
  for (const [f, n] of [...teaPorFaixa].sort()) console.log(`  ${f} anos  ${n}`);
  console.log("\nPor regra que obrigou a reescrita:");
  for (const [m, n] of [...porMotivo].sort((a, b) => b[1] - a[1])) {
    console.log(`  ${m.padEnd(11)} ${n}`);
  }
  console.log(`Entradas em quiz-tea.ts: ${Object.keys(variantesTea).length}`);

  // --- Ensinamentos --------------------------------------------------------
  const comEnsinamento = new Set(todosOsEnsinamentos.map((e) => e.bcb));
  for (const e of todosOsEnsinamentos) {
    for (const f of conferirEnsinamento(e)) {
      problemas.push(`[${e.bcb}] ${f.campo} ocupa ${f.linhas} linhas (max ${f.maximo})`);
    }
    for (const t of [e.titulo, ...e.paginas]) {
      const fora = foraDoLatin1(t);
      if (fora.length) problemas.push(`[${e.bcb}] fora do Latin-1: ${fora.join(" ")}`);
    }
    if (!habilidades.has(e.bcb)) {
      problemas.push(`[${e.bcb}] ensinamento sem nenhuma pergunta que o use`);
    }

    // A variante TEA do ensinamento ocupa a MESMA tela e passa pela mesma
    // régua. Ela costuma ficar mais longa, porque separar orações e dizer o
    // que estava subentendido gasta caractere.
    if (e.tea) {
      for (const f of conferirEnsinamento({
        titulo: e.tea.titulo ?? e.titulo,
        paginas: e.tea.paginas,
      })) {
        problemas.push(`[${e.bcb}] TEA: ${f.campo} ocupa ${f.linhas} linhas (max ${f.maximo})`);
      }
      for (const t of [e.tea.titulo ?? "", ...e.tea.paginas]) {
        const fora = foraDoLatin1(t);
        if (fora.length) problemas.push(`[${e.bcb}] TEA: fora do Latin-1: ${fora.join(" ")}`);
      }
      if (e.tea.paginas.length !== e.paginas.length) {
        problemas.push(
          `[${e.bcb}] TEA: ${e.tea.paginas.length} páginas contra ${e.paginas.length} do padrão`
        );
      }
    }
  }

  // --- Conformidade com a Matriz do BCB ------------------------------------
  // A afirmação central do catálogo é a rastreabilidade: cada pergunta declara
  // a habilidade do Aprender Valor que exercita. Sem esta conferência, um
  // código digitado errado ou inventado de boa fé atravessaria o seed, o banco
  // e a defesa sem ninguém notar - "EF03POU09" parece tão legítimo quanto
  // "EF03POU04", e só um dos dois existe.
  {
    const usados = new Set<string>();
    for (const p of todasAsPerguntas) {
      if (p.legado || p.bcb === "legado") continue;
      usados.add(p.bcb);
      if (!habilidadeExiste(p.bcb)) {
        erro(p, `código ${p.bcb} NÃO existe na Matriz do BCB`);
      }
    }
    for (const e of todosOsEnsinamentos) {
      if (!habilidadeExiste(e.bcb)) {
        problemas.push(`[${e.bcb}] ensinamento com código que não existe na Matriz do BCB`);
      }
    }

    // A Matriz organiza por ANO ESCOLAR; o cofrinho conhece a idade. Servir a
    // habilidade de um ano para quem já deveria estar anos à frente não é bug,
    // é escolha de produto - mas tem que ficar visível, porque é a diferença
    // entre "segue a Matriz" e "segue a Matriz até certo ponto".
    // ERRO só quando a faixa nem contém a idade do próprio ano escolar: aí a
    // pergunta nunca chega a quem ela foi escrita para atender.
    //
    // O resto é AVISO com tamanho, porque as faixas pareiam anos escolares de
    // propósito (1o+2o, 3o+4o) e servir a habilidade do 2o ano a uma criança
    // de 6 anos é a banda funcionando, não um defeito. O que o aviso existe
    // para mostrar é o tamanho do alongamento - e é ele que denuncia a faixa
    // 10-13, onde o alongamento chega a três anos escolares.
    const antes = new Map<number, number>();
    const depois = new Map<number, number>();
    for (const p of todasAsPerguntas) {
      if (p.legado || p.bcb === "legado") continue;
      const ano = anoEscolarDe(p.bcb);
      if (ano === null) continue;
      const idade = idadeTipicaDoAno(ano);
      if (idade < p.faixaEtariaMin || idade > p.faixaEtariaMax) {
        erro(p, `${p.bcb} é do ${ano}o ano (${idade} anos) e a faixa ${p.faixaEtariaMin}-${p.faixaEtariaMax} não inclui essa idade`);
        continue;
      }
      const cedo = idade - p.faixaEtariaMin;
      const tarde = p.faixaEtariaMax - idade;
      if (cedo > 0) antes.set(ano, Math.max(antes.get(ano) ?? 0, cedo));
      if (tarde > 0) depois.set(ano, Math.max(depois.get(ano) ?? 0, tarde));
    }
    for (let ano = 1; ano <= 9; ano++) {
      const cedo = antes.get(ano) ?? 0;
      const tarde = depois.get(ano) ?? 0;
      if (cedo === 0 && tarde === 0) continue;
      const idade = idadeTipicaDoAno(ano);
      avisos.push(
        `[matriz] ${ano}o ano (idade típica ${idade}) servido dos ${idade - cedo} aos ${idade + tarde} anos` +
          (tarde >= 2 ? ` -> ${tarde} anos escolares de alongamento` : "")
      );
    }

    console.log(`\nConformidade com a Matriz do BCB (${FONTE_MATRIZ.documento})`);
    console.log(`  fonte: ${FONTE_MATRIZ.url}`);
    console.log(`  cobertura por ano do Fundamental:`);
    let totalOficiais = 0;
    let totalCobertas = 0;
    for (let ano = 1; ano <= 9; ano++) {
      const oficiais = habilidadesDoAno(ano);
      if (oficiais.length === 0) continue;
      const cobertas = oficiais.filter((c) => usados.has(c));
      totalOficiais += oficiais.length;
      totalCobertas += cobertas.length;
      const faltam = oficiais.filter((c) => !usados.has(c));
      console.log(
        `    ${ano}o ano (${idadeTipicaDoAno(ano)} anos): ${cobertas.length}/${oficiais.length}` +
          (faltam.length > 0 && faltam.length <= 8 ? `  faltam ${faltam.join(" ")}` : "") +
          (faltam.length > 8 ? `  faltam ${faltam.length}` : "")
      );
    }
    console.log(`  total: ${totalCobertas} de ${totalOficiais} habilidades do Fundamental`);
  }

  // --- A progressão --------------------------------------------------------
  // Três coisas podem quebrar o grafo, e nenhuma delas aparece na tela:
  // pré-requisito apontando para habilidade sem texto, ciclo (A exige B que
  // exige A) e pré-requisito fora da faixa etária — este último faria a
  // criança esperar para sempre por uma habilidade que o sorteio dela nunca
  // oferece, e o ensinamento nunca seria liberado.
  for (const orfao of requisitosOrfaos(todosOsEnsinamentos)) {
    problemas.push(`[progressão] pré-requisito sem ensinamento escrito: ${orfao}`);
  }

  const niveis = calcularNiveis(todosOsEnsinamentos);
  if (!niveis) {
    problemas.push("[progressão] o grafo de pré-requisitos tem ciclo: não existe ordem possível");
  }

  {
    const faixaDe = new Map<string, string>();
    for (const p of todasAsPerguntas) {
      if (p.bcb && p.bcb !== "legado") {
        faixaDe.set(p.bcb, `${p.faixaEtariaMin}-${p.faixaEtariaMax}`);
      }
    }
    for (const e of todosOsEnsinamentos) {
      for (const r of e.requer) {
        if (faixaDe.has(r) && faixaDe.get(r) !== faixaDe.get(e.bcb)) {
          problemas.push(
            `[progressão] ${e.bcb} (${faixaDe.get(e.bcb)}) exige ${r} (${faixaDe.get(r)}): faixa diferente, nunca seria liberado`
          );
        }
      }
    }
  }

  if (niveis) {
    const caminho = trilha(todosOsEnsinamentos);
    const porNivel = new Map<number, string[]>();
    for (const n of caminho) {
      if (!porNivel.has(n.nivel)) porNivel.set(n.nivel, []);
      porNivel.get(n.nivel)!.push(n.bcb);
    }
    const perguntasDe = new Map<string, number>();
    for (const p of todasAsPerguntas) {
      if (p.bcb) perguntasDe.set(p.bcb, (perguntasDe.get(p.bcb) ?? 0) + 1);
    }
    console.log(`\nProgressão dos ensinamentos: ${porNivel.size} níveis`);
    for (const [n, codigos] of [...porNivel].sort((a, b) => a[0] - b[0])) {
      const perguntas = codigos.reduce((t, c) => t + (perguntasDe.get(c) ?? 0), 0);
      console.log(`  nível ${n}: ${codigos.length} ensinamento(s), ${perguntas} pergunta(s)`);
      console.log(`    ${codigos.join(" ")}`);
    }
    const semRequisito = todosOsEnsinamentos.filter((e) => e.requer.length === 0);
    console.log(`  raízes (não dependem de nada): ${semRequisito.map((e) => e.bcb).join(" ")}`);
    const comTeaEns = todosOsEnsinamentos.filter((e) => e.tea).length;
    console.log(`  com redação literal (TEA): ${comTeaEns} de ${todosOsEnsinamentos.length}`);
  }

  {
  const semTexto = [...habilidades].filter((h) => h !== "legado" && !comEnsinamento.has(h));
  console.log(`\nEnsinamentos escritos: ${todosOsEnsinamentos.length} para ${habilidades.size} habilidades`);
  console.log(`Habilidades ainda sem ensinamento: ${semTexto.length}`);
  }

  if (avisos.length) {
    console.log(`\n${avisos.length} aviso(s):`);
    for (const a of avisos) console.log(`  ! ${a}`);
  }
  if (problemas.length) {
    console.log(`\n${problemas.length} PROBLEMA(S):`);
    for (const p of problemas) console.log(`  x ${p}`);
    process.exitCode = 1;
  } else {
    console.log("\nNenhum problema encontrado.");
  }
}

main().finally(() => prisma.$disconnect());
