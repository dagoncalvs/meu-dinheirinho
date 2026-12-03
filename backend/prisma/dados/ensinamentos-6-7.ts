import type { EnsinamentoSeed } from "./quiz-tipos";

/**
 * Ensinamentos da faixa 6-7 anos (1o e 2o ano) - 41 habilidades, uma para cada
 * habilidade da Matriz do BCB exercitada pelas 70 perguntas desta faixa.
 *
 * MESMAS REGRAS da faixa 8-9 (ver ensinamentos-8-9.ts): âncora na página 1,
 * caso concreto com número na página 2, uma proposição por frase, nenhuma
 * linguagem figurada, nada fora do Latin-1, e o `requer` formando a progressão
 * que o sorteio respeita.
 *
 * O QUE MUDA AOS 6 ANOS
 * Frase mais curta e número menor. Aos 8 anos dá para dizer "R$ 240 em 12
 * meses dá R$ 20 por mês"; aos 6, a conta que cabe é "R$ 2 por dia dá R$ 14
 * na semana". Também não entra termo que a faixa não tenha como ancorar:
 * juros, fatura e rendimento são do 3o ano em diante e não aparecem aqui.
 */
export const ensinamentos6a7: EnsinamentoSeed[] = [
  // ===========================================================================
  // Eixo PLA - planejamento do uso de recursos
  //
  // Três raízes, todas coisas que a criança de 6 anos já viu acontecer: o
  // dinheiro serve para trocar (PLA04), existem coisas e serviços para
  // comprar (PLA02) e o dinheiro entra na casa por algum caminho (PLA14).
  // ===========================================================================
  {
    bcb: "EF01PLA04", eixo: "PLA", requer: [],
    titulo: "Para que serve o dinheiro",
    paginas: [
      "O dinheiro serve para trocar. Você entrega o dinheiro e recebe uma coisa ou um trabalho feito por alguém.",
      "Sem dinheiro, para comprar pão você teria que dar outra coisa em troca. O dinheiro deixa a troca mais fácil.",
    ],
  },
  {
    bcb: "EF01PLA09", eixo: "PLA", requer: ["EF01PLA04"],
    titulo: "Moedas e notas",
    paginas: [
      "O dinheiro que a gente troca vem de duas formas. Moeda é de metal. Nota é de papel.",
      "As duas valem de verdade. No Brasil o dinheiro se chama real, e o símbolo dele é R$.",
    ],
  },
  {
    bcb: "EF01PLA10", eixo: "PLA", requer: ["EF01PLA09"],
    titulo: "Quanto vale cada moeda",
    paginas: [
      "Cada moeda e cada nota tem um valor escrito. 1 real tem 100 centavos. Por isso 50 centavos é metade de um real.",
      "Duas moedas de 50 centavos dão 1 real. Se você paga R$ 5 num picolé de R$ 4, voltam R$ 1 de troco. Confira sempre.",
    ],
  },
  {
    bcb: "EF01PLA05", eixo: "PLA", requer: ["EF01PLA04"],
    titulo: "Por que o papel vale",
    paginas: [
      "A nota é só um papel. O que faz ela valer é poder trocar por coisas.",
      "Um papel igual, sem ser dinheiro, não compra nada. O valor está no que você consegue com ele, não no papel.",
    ],
  },
  {
    bcb: "EF01PLA02", eixo: "PLA", requer: [],
    titulo: "Bem e serviço",
    paginas: [
      "Bem é uma coisa que dá para pegar com a mão. Uma bicicleta é um bem.",
      "Serviço é um trabalho que alguém faz para você. Um corte de cabelo é um serviço. Os dois custam dinheiro.",
    ],
  },
  {
    bcb: "EF01PLA03", eixo: "PLA", requer: ["EF01PLA02"],
    titulo: "Isso se chama consumo",
    paginas: [
      "Toda pessoa precisa de bens e de serviços. Comprar esses bens e serviços tem um nome: consumo.",
      "Você consome quando compra o lanche. Sua família consome quando paga a luz da casa.",
    ],
  },
  {
    bcb: "EF01PLA06", eixo: "PLA", requer: ["EF01PLA10"],
    titulo: "O preço",
    paginas: [
      "Você já lê o valor das moedas. O preço é quanto custa uma coisa, escrito do mesmo jeito.",
      "Um lápis de R$ 2 é mais barato que uma caneta de R$ 5. Mais barato quer dizer que custa menos.",
    ],
  },
  {
    bcb: "EF01PLA12", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "Pesquisar preço",
    paginas: [
      "A mesma coisa pode ter preços diferentes em lojas diferentes. Ver o preço em vários lugares se chama pesquisar preço.",
      "O mesmo caderno custa R$ 8 numa loja e R$ 6 na outra. Comprando por R$ 6 sobram R$ 2 para outra coisa.",
    ],
  },
  {
    bcb: "EF01PLA13", eixo: "PLA", requer: ["EF01PLA12"],
    titulo: "Antes de comprar",
    paginas: [
      "Pesquisar o preço é a primeira parte. A segunda é perguntar se você vai usar aquilo.",
      "Duas coisas decidem a compra: o preço e o uso. Só a cor da caixa não decide nada.",
    ],
  },
  {
    bcb: "EF01PLA07", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "Caro não é melhor",
    paginas: [
      "Preço alto não quer dizer que a coisa é melhor. Preço é quanto custa, não quanto serve.",
      "Um brinquedo de R$ 50 pode servir menos para você que um de R$ 20. O que vale é o que ele faz.",
    ],
  },
  {
    bcb: "EF02PLA07", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "O que é promoção",
    paginas: [
      "Promoção é preço menor por um tempo. A loja baixa o preço para vender mais.",
      "Promoção só vale se você já ia comprar aquilo. Às vezes o preço antigo foi inventado: confira em outra loja.",
    ],
  },
  {
    bcb: "EF02PLA06", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "O preço de cada um",
    paginas: [
      "Quando vêm vários juntos, dá para saber quanto custa um só. É dividir o preço pela quantidade.",
      "Um pacote com 4 pirulitos custa R$ 4. Então cada pirulito custa R$ 1.",
    ],
  },
  {
    bcb: "EF02PLA04", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "À vista e a prazo",
    paginas: [
      "Pagar à vista é pagar tudo de uma vez, na hora.",
      "Pagar a prazo é pagar aos poucos, em partes, ao longo de alguns meses.",
    ],
  },
  {
    bcb: "EF01PLA08", eixo: "PLA", requer: ["EF01PLA06"],
    titulo: "O dinheiro acaba",
    paginas: [
      "Os preços você já sabe ler. Agora o mais importante: o dinheiro de qualquer pessoa acaba.",
      "Você tem R$ 5. O doce custa R$ 5 e o suco custa R$ 5. Dá para comprar só um. Escolher faz parte.",
    ],
  },
  {
    bcb: "EF02PLA02", eixo: "PLA", requer: ["EF01PLA08"],
    titulo: "Preciso ou quero",
    paginas: [
      "Como o dinheiro acaba, vale separar duas coisas. Necessidade é o que a gente precisa para viver: comida, roupa, remédio.",
      "Desejo é o que a gente gostaria de ter. Quando o dinheiro não dá para tudo, a necessidade vem primeiro.",
    ],
  },
  {
    bcb: "EF02PLA03", eixo: "PLA", requer: ["EF02PLA02"],
    titulo: "O gasto continua depois",
    paginas: [
      "Algumas coisas custam de novo depois de compradas. O preço da loja não é tudo.",
      "Um brinquedo a pilha de R$ 30 vai precisar de pilhas. Um cachorro vai precisar de comida e de remédio.",
    ],
  },
  {
    bcb: "EF02PLA13", eixo: "PLA", requer: ["EF02PLA02"],
    titulo: "Quem está escolhendo",
    paginas: [
      "Quando o dinheiro não dá para tudo, a escolha é sua. Vale perceber quando ela é de outra pessoa.",
      "Querer um doce só porque o amigo comprou gasta o seu dinheiro com o desejo dele. Pergunte se você queria antes.",
    ],
  },
  {
    bcb: "EF02PLA17", eixo: "PLA", requer: ["EF02PLA13"],
    titulo: "Escolha pequena, repetida",
    paginas: [
      "Uma escolha pequena repetida todo dia vira um valor grande no fim do mês.",
      "Levar lanche de casa em vez de comprar na escola faz sobrar dinheiro. Pouco por dia, bastante no mês.",
    ],
  },
  {
    bcb: "EF02PLA16", eixo: "PLA", requer: ["EF02PLA17"],
    titulo: "Comprar menos usa menos",
    paginas: [
      "Tudo que se compra precisou de água, de energia e de material para ser feito.",
      "Comprar menos coisas gasta menos dessas três. Cuidar do que você já tem faz a mesma diferença.",
    ],
  },
  {
    bcb: "EF01PLA11", eixo: "PLA", requer: ["EF02PLA13"],
    titulo: "A propaganda quer vender",
    paginas: [
      "A escolha também vem de fora pela propaganda. Ela existe para você querer comprar.",
      "Quem paga o anúncio é quem vende. Por isso ele mostra só o lado bom. Pergunte se você queria aquilo antes de ver.",
    ],
  },
  {
    bcb: "EF01PLA14", eixo: "PLA", requer: [],
    titulo: "De onde vem o dinheiro",
    paginas: [
      "O dinheiro que a família usa vem do trabalho das pessoas. Trabalho é o que alguém faz e recebe por isso.",
      "O banco só guarda o dinheiro. Ele não cria. O dinheiro aparece quando alguém trabalha e recebe.",
    ],
  },
  {
    bcb: "EF01PLA15", eixo: "PLA", requer: ["EF01PLA14"],
    titulo: "Quem trabalha recebe",
    paginas: [
      "Cada trabalho recebe pelo que faz. Quem vende pão na padaria recebe pelo trabalho dele.",
      "Esse dinheiro que a pessoa recebe tem um nome: renda. Existem muitos trabalhos e muitas rendas.",
    ],
  },
  {
    bcb: "EF01PLA16", eixo: "PLA", requer: ["EF01PLA15"],
    titulo: "Presente não é salário",
    paginas: [
      "Renda é o dinheiro recebido por um trabalho feito. Nem todo dinheiro que chega é renda.",
      "Dinheiro de presente de aniversário alguém te deu. Salário é o pagamento de um trabalho. Os dois são diferentes.",
    ],
  },
  {
    bcb: "EF02PLA08", eixo: "PLA", requer: ["EF01PLA09"],
    titulo: "Jeitos de pagar",
    paginas: [
      "Moeda e nota não são os únicos jeitos de pagar. Também dá para pagar com cartão ou com Pix.",
      "Cartão e Pix também são dinheiro de verdade. Ele sai da conta mesmo sem você ver o papel.",
    ],
  },
  {
    bcb: "EF02PLA09", eixo: "PLA", requer: ["EF02PLA08"],
    titulo: "Para que serve o banco",
    paginas: [
      "Se o dinheiro sai de uma conta, ele estava guardado em algum lugar. Esse lugar é o banco.",
      "No banco o dinheiro fica no nome da pessoa. Não se perde, não estraga e ninguém mais pode pegar.",
    ],
  },
  {
    bcb: "EF02PLA10", eixo: "PLA", requer: ["EF02PLA09"],
    titulo: "A conta do banco",
    paginas: [
      "Dentro do banco, o dinheiro de cada pessoa fica numa conta. A conta é só dela.",
      "É da conta que sai o valor quando alguém paga com cartão ou com Pix. Conta de banco é diferente de conta de luz.",
    ],
    tea: {
      paginas: [
        "Dentro do banco, o dinheiro de cada pessoa fica numa conta. Essa conta é só dessa pessoa.",
        "Quando alguém paga com cartão, o valor sai dessa conta. Existe outra coisa chamada conta de luz. São coisas diferentes.",
      ],
    },
  },

  // ===========================================================================
  // Eixo POU - poupança ativa
  //
  // A raiz não é "poupar é bom": é o dinheiro acabar (PLA08). Quem ainda não
  // entendeu que o dinheiro acaba não tem onde encaixar a ideia de guardar.
  // ===========================================================================
  {
    bcb: "EF01POU02", eixo: "POU", requer: ["EF01PLA08"],
    titulo: "Guardar é usar depois",
    paginas: [
      "O dinheiro acaba, e guardar é escolher a hora de usar. Você deixa de comprar hoje para comprar depois.",
      "O dinheiro guardado continua seu. Ele não some. Só está esperando.",
    ],
  },
  {
    bcb: "EF01POU01", eixo: "POU", requer: ["EF01POU02"],
    titulo: "Um pouco toda semana",
    paginas: [
      "Esperar sozinho não junta nada. O que junta é repetir: um valor pequeno, muitas vezes.",
      "Quem guarda R$ 5 toda semana junta mais, no fim do ano, do que quem guarda R$ 5 uma vez só.",
    ],
  },
  {
    bcb: "EF01POU03", eixo: "POU", requer: ["EF01POU01"],
    titulo: "O que é uma meta",
    paginas: [
      "Meta é uma coisa que você quer comprar, com o valor dela e o tempo para juntar.",
      "Um jogo custa R$ 60 e você junta R$ 10 por semana. Em 6 semanas dá. Isso é uma meta.",
    ],
  },
  {
    bcb: "EF01POU05", eixo: "POU", requer: ["EF01POU03"],
    titulo: "Contar o que já juntou",
    paginas: [
      "A meta tem um valor. Contar quanto você já juntou mostra quanto ainda falta.",
      "A meta é R$ 40 e você tem R$ 25. Faltam R$ 15. Contar com a família ajuda, e eles podem ajudar também.",
    ],
  },
  {
    bcb: "EF02POU06", eixo: "POU", requer: ["EF01POU03"],
    titulo: "Quanto guardar por semana",
    paginas: [
      "Saber quanto falta é metade. A outra metade é combinar quanto guardar por semana.",
      "Com um valor combinado você sabe a data de chegar. Sem combinar, guardar vira só uma vontade.",
    ],
  },
  {
    bcb: "EF02POU04", eixo: "POU", requer: ["EF02POU06"],
    titulo: "Tirar atrasa a meta",
    paginas: [
      "Guardar R$ 2 por dia dá R$ 14 em uma semana. O valor sobe sozinho se ninguém tirar.",
      "Tirar um pouco toda semana desfaz o que foi juntado. A meta chega mais tarde.",
    ],
  },
  {
    bcb: "EF01POU04", eixo: "POU", requer: ["EF01POU02"],
    titulo: "Escolher deixa algo fora",
    paginas: [
      "Guardar é escolher a hora. E toda escolha deixa outra coisa de fora.",
      "Se você gastou toda a mesada num doce, não dá para comprar mais nada hoje. O doce custou o doce e o resto.",
    ],
  },
  {
    bcb: "EF02POU03", eixo: "POU", requer: ["EF01POU04"],
    titulo: "Esperar é paciência",
    paginas: [
      "Deixar algo de fora agora para ter mais depois tem um nome: paciência.",
      "Um doce hoje ou dois doces amanhã: esperar um dia dá o dobro. Esperar é difícil, e é um treino.",
    ],
  },
  {
    bcb: "EF02POU02", eixo: "POU", requer: ["EF01POU03"],
    titulo: "Logo ali ou lá longe",
    paginas: [
      "Toda meta tem um tempo. Guardar para a semana que vem é curto prazo.",
      "Guardar para quando você for adulto é longo prazo. Quanto mais cedo começa, mais junta.",
    ],
  },
  {
    bcb: "EF02POU01", eixo: "POU", requer: ["EF02PLA10"],
    titulo: "Depósito e saque",
    paginas: [
      "Na conta do banco o dinheiro entra e sai, e cada movimento tem um nome.",
      "Colocar dinheiro na conta é depósito. Tirar dinheiro da conta é saque. Cada saque deixa a conta com menos.",
    ],
  },

  // ===========================================================================
  // Eixo CRE - uso do crédito
  // ===========================================================================
  {
    bcb: "EF01CRE01", eixo: "CRE", requer: ["EF01PLA04"],
    titulo: "Pegar emprestado",
    paginas: [
      "Às vezes a pessoa precisa de uma coisa e não tem o dinheiro agora. Aí ela pode pegar emprestado.",
      "Pegar emprestado é usar agora e devolver depois. Quem empresta está confiando em você.",
    ],
  },
  {
    bcb: "EF01CRE02", eixo: "CRE", requer: ["EF01CRE01"],
    titulo: "Emprestado volta",
    paginas: [
      "Emprestado não é dado. Quem pega devolve, e devolve no dia combinado.",
      "Seu amigo pegou R$ 5 emprestado: ele devolve os R$ 5. Quem devolve ganha a chance de pegar de novo.",
    ],
  },
  {
    bcb: "EF01CRE03", eixo: "CRE", requer: ["EF01CRE02"],
    titulo: "Levar hoje, pagar depois",
    paginas: [
      "Dá para levar uma coisa da loja hoje e pagar depois. O pagamento não some: ele só muda de dia.",
      "O dinheiro que vem para hoje vai faltar no mês que vem. Emprestado adianta, não cria.",
    ],
  },
  {
    bcb: "EF02CRE03", eixo: "CRE", requer: ["EF01CRE03"],
    titulo: "Comprar fiado",
    paginas: [
      "Levar hoje e pagar depois no mercado tem um nome: comprar fiado.",
      "Fiado é uma dívida, e dívida se paga na data combinada. Quem paga em dia pode comprar fiado de novo.",
    ],
  },
  {
    bcb: "EF02CRE02", eixo: "CRE", requer: ["EF02PLA04", "EF01CRE03"],
    titulo: "Pagar em vezes",
    paginas: [
      "Pagar a prazo você já conhece. Pagar em 3 vezes é dividir o preço em 3 partes, uma por mês.",
      "O preço total continua o mesmo. Só que cada parte compromete o dinheiro de um mês que ainda vem.",
    ],
  },
];
