import type { PerguntaSeed } from "./quiz-tipos";

// =============================================================================
// Perguntas legadas — resgatadas do banco de desenvolvimento.
//
// POR QUE ESTE ARQUIVO EXISTE
// Estas dez perguntas estavam APENAS no banco de dev: o prisma/seed.ts tinha só
// cinco das quinze originais, e as outras dez entraram por outro caminho em
// algum momento. Na primeira implantação em produção elas simplesmente não
// foram, e um `docker compose down -v` no ambiente local as teria apagado para
// sempre. Agora são reproduzíveis como o resto do catálogo.
//
// DÍVIDA CONHECIDA: várias passam do orçamento de tela (alternativa até 32
// caracteres). Elas quebram linha em vez de cortar, então rendem — mas empurram
// a tela do cofrinho para rolagem. Vêm marcadas com `legado: true`, o que faz o
// validador tratar o excesso como AVISO em vez de erro: a dívida fica visível
// em vez de ser escondida baixando o limite para todo mundo.
// =============================================================================

export const perguntasLegadas: PerguntaSeed[] = [
  {
    enunciado: "O que é mesada?",
    alternativas: ["Dinheiro para você administrar", "Um tipo de doce", "Um jogo de tabuleiro"],
    correta: 0,
    explicacao: "Mesada é um valor que os pais dão de tempos em tempos para a criança aprender a administrar.",
    faixaEtariaMin: 6, faixaEtariaMax: 8, recompensaCentavos: 15,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "Se você quer comprar um brinquedo de R$ 50 e já tem R$ 30, quanto falta?",
    alternativas: ["R$ 10", "R$ 20", "R$ 30"],
    correta: 1,
    explicacao: "R$ 50 - R$ 30 = R$ 20. Ainda faltam R$ 20 para completar o valor do brinquedo.",
    faixaEtariaMin: 8, faixaEtariaMax: 10, recompensaCentavos: 25,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que é mais importante fazer antes de gastar dinheiro?",
    alternativas: ["Pensar se precisa mesmo", "Gastar rápido antes que acabe", "Pedir mais dinheiro"],
    correta: 0,
    explicacao: "Pensar se realmente precisa daquilo evita gastos por impulso.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "Qual destes é necessidade, e não desejo?",
    alternativas: ["Comida", "Um videogame novo", "Um brinquedo da moda"],
    correta: 0,
    explicacao: "Comida é necessidade: sem ela não dá. Brinquedo é desejo, dá vontade mas dá para esperar.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que acontece se você gastar mais dinheiro do que tem?",
    alternativas: ["Nada, aparece mais dinheiro", "Você fica devendo", "Você ganha mais dinheiro"],
    correta: 1,
    explicacao: "Gastar mais do que se tem gera dívida - é preciso pegar dinheiro emprestado ou deixar de pagar algo.",
    faixaEtariaMin: 8, faixaEtariaMax: 10, recompensaCentavos: 25,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "Para que serve um banco?",
    alternativas: ["Guardar seu dinheiro", "Só para adultos ricos", "Para comprar brinquedos"],
    correta: 0,
    explicacao: "O banco existe para guardar dinheiro com segurança, entre outras funções.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 15,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "Doar parte do seu dinheiro para ajudar outras pessoas é...",
    alternativas: ["Uma atitude generosa", "Uma perda de dinheiro", "Proibido para crianças"],
    correta: 0,
    explicacao: "Doar para ajudar quem precisa é uma atitude generosa e importante.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que é mais sábio fazer com o dinheiro de um trabalho ou tarefa feita?",
    alternativas: ["Gastar tudo no mesmo dia", "Guardar parte, gastar o resto", "Esconder embaixo do colchão"],
    correta: 1,
    explicacao: "Guardar uma parte e gastar outra com consciência é o equilíbrio ideal entre poupar e aproveitar.",
    faixaEtariaMin: 8, faixaEtariaMax: 10, recompensaCentavos: 25,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que é um cartão de crédito?",
    alternativas: ["O banco paga e você devolve", "Um cartão de brincar", "Dinheiro de graça"],
    correta: 0,
    explicacao: "O cartão de crédito permite pagar agora e devolver o dinheiro depois - se atrasar, cobra juros.",
    faixaEtariaMin: 9, faixaEtariaMax: 10, recompensaCentavos: 30,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "Por que é bom comparar preços antes de comprar algo?",
    alternativas: ["Para não pagar caro demais", "Para demorar na loja", "Não faz diferença"],
    correta: 0,
    explicacao: "Comparar preços ajuda a não pagar mais caro do que precisa por uma mesma coisa.",
    faixaEtariaMin: 8, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  // Resgatadas numa segunda passada: estavam no banco desde o começo e ficaram
  // de fora do primeiro resgate. Têm tentativas de crianças registradas, então
  // o ENUNCIADO foi preservado letra por letra - é a chave que o seeder usa
  // para reconhecer a pergunta e corrigir o texto sem criar outra.
  {
    enunciado: "O que significa 'poupar' dinheiro?",
    alternativas: ["Gastar tudo de uma vez", "Guardar parte para usar depois", "Dar o dinheiro a um amigo"],
    correta: 1,
    explicacao: "Poupar é guardar uma parte do dinheiro para usar mais tarde.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "POU", legado: true,
  },
  {
    enunciado: "Se você ganha R$ 10 e gasta R$ 4, quanto sobra?",
    alternativas: ["R$ 4", "R$ 6", "R$ 14"],
    correta: 1,
    explicacao: "R$ 10 - R$ 4 = R$ 6. Gastar é subtrair do que você tinha.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 20,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que é uma meta financeira?",
    alternativas: ["Um objetivo de economia", "Um tipo de brinquedo", "Um jogo de tabuleiro"],
    correta: 0,
    explicacao: "Meta é um objetivo de economia, como juntar para comprar algo especial.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 25,
    bcb: "legado", eixo: "POU", legado: true,
  },
  {
    enunciado: "É uma boa ideia gastar toda a mesada no primeiro dia?",
    alternativas: ["Sim, sempre", "Não, é melhor planejar", "Não importa"],
    correta: 1,
    explicacao: "Planejar os gastos ajuda a não ficar sem dinheiro antes da próxima mesada.",
    faixaEtariaMin: 6, faixaEtariaMax: 10, recompensaCentavos: 15,
    bcb: "legado", eixo: "PLA", legado: true,
  },
  {
    enunciado: "O que acontece com o dinheiro numa conta que rende juros?",
    alternativas: ["O valor aumenta com os juros", "Nada muda", "O valor diminui"],
    correta: 0,
    explicacao: "Os juros fazem o dinheiro guardado crescer com o tempo, sem fazer nada.",
    faixaEtariaMin: 8, faixaEtariaMax: 10, recompensaCentavos: 30,
    bcb: "legado", eixo: "POU", legado: true,
  },
];
