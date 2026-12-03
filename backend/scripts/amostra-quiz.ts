/** Mostra o que cada idade recebe. Serve para conferir a progressão a olho. */
import { PrismaClient } from "@prisma/client";
const prisma = new PrismaClient();

async function amostra(idade: number, quantas = 2) {
  const pool = await prisma.perguntaQuiz.findMany({
    where: { ativo: true, faixaEtariaMin: { lte: idade }, faixaEtariaMax: { gte: idade } },
  });
  console.log(`\n===== criança de ${idade} anos - ${pool.length} perguntas elegíveis =====`);
  for (const p of pool.sort(() => Math.random() - 0.5).slice(0, quantas)) {
    const alts = p.alternativas as string[];
    console.log(`\n  ${p.enunciado}`);
    alts.forEach((a, i) => console.log(`    ${"ABC"[i]}) ${a}${i === p.correta ? "   <- certa" : ""}`));
    console.log(`    explicação: ${p.explicacao}`);
  }
}

(async () => {
  for (const idade of [6, 9, 12]) await amostra(idade);
  await prisma.$disconnect();
})();
