import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  await prisma.perguntaQuiz.createMany({
    data: [
      {
        enunciado: "O que significa 'poupar' dinheiro?",
        alternativas: [
          "Gastar tudo de uma vez",
          "Guardar uma parte para usar depois",
          "Dar todo o dinheiro para um amigo",
        ],
        correta: 1,
        faixaEtariaMin: 6,
        faixaEtariaMax: 10,
        recompensaCentavos: 20,
      },
      {
        enunciado: "Se você ganha R$ 10 e gasta R$ 4, quanto sobra?",
        alternativas: ["R$ 4", "R$ 6", "R$ 14"],
        correta: 1,
        faixaEtariaMin: 6,
        faixaEtariaMax: 10,
        recompensaCentavos: 20,
      },
      {
        enunciado: "O que é uma meta financeira?",
        alternativas: [
          "Um objetivo de economia, como comprar um brinquedo",
          "Um tipo de brinquedo",
          "Um jogo de tabuleiro",
        ],
        correta: 0,
        faixaEtariaMin: 6,
        faixaEtariaMax: 10,
        recompensaCentavos: 25,
      },
      {
        enunciado: "É uma boa ideia gastar toda a mesada no primeiro dia?",
        alternativas: ["Sim, sempre", "Não, é melhor planejar os gastos", "Não importa"],
        correta: 1,
        faixaEtariaMin: 6,
        faixaEtariaMax: 10,
        recompensaCentavos: 15,
      },
      {
        enunciado: "O que acontece com o dinheiro guardado numa conta que rende juros, com o tempo?",
        alternativas: ["O valor guardado aumenta, por causa dos juros", "Nada muda", "O valor diminui"],
        correta: 0,
        faixaEtariaMin: 8,
        faixaEtariaMax: 10,
        recompensaCentavos: 30,
      },
    ],
  });
}

main()
  .then(() => prisma.$disconnect())
  .catch(async (erro) => {
    console.error(erro);
    await prisma.$disconnect();
    process.exit(1);
  });
