import type { EnsinamentoSeed } from "./quiz-tipos";

/**
 * Ensinamentos da faixa 8-9 anos (3o e 4o ano) - 38 habilidades, uma para cada
 * habilidade da Matriz do BCB exercitada pelas 70 perguntas desta faixa.
 *
 * ESTES TEXTOS FORMAM UMA PROGRESSÃO, NÃO UMA COLEÇÃO
 * Cada um declara em `requer` de quais outros ele nasce, e `progressao.ts`
 * deriva o nível a partir disso. O sorteio de perguntas respeita essa ordem
 * (ver quiz.service.ts), e é isso que dá direito à regra 1 abaixo: quando um
 * texto cita uma ideia anterior, aquela ideia já passou pelos olhos da criança.
 * Sem o sorteio ordenado, "você já sabe somar parcelas" seria uma mentira para
 * quem caiu ali primeiro.
 *
 * REGRAS DE ESCRITA
 * 1. ÂNCORA. A página 1 abre retomando a ideia de onde este texto nasce, e só
 *    então apresenta a nova. Ausubel (1968): material novo só se fixa quando
 *    encontra uma ideia anterior onde ancorar. Raiz de eixo não tem o que
 *    retomar e começa direto.
 * 2. UMA IDEIA POR ENSINAMENTO. A página 1 apresenta; a página 2 traz um caso
 *    concreto e o que fazer. Ideia que não serve ao título sai e vai para o
 *    ensinamento dela. Esta versão nasceu de uma revisão que achou SETE
 *    páginas com duas ideias sem relação coladas por vírgula - "com fome tudo
 *    parece necessário" terminando com "luz, água e aluguel são gastos fixos".
 *    Mayer (2009), princípio da coerência: material que não serve ao objetivo
 *    compete por atenção e piora a aprendizagem.
 * 3. UMA PROPOSIÇÃO POR FRASE. Veio da observação de campo com as crianças
 *    menores: oração separada por vírgula que mudava o sentido fazia a
 *    pergunta se perder.
 * 4. NÚMERO SEMPRE QUE DER. "R$ 10 por mês vira R$ 120" ensina mais que
 *    "poupar é bom". Aos 8 anos a criança já faz a conta, e fazer a conta é o
 *    que transforma a regra em convicção.
 * 5. SEM LINGUAGEM FIGURADA. A mesma razão das perguntas (Kalandadze et al.,
 *    2018, g = -0,57 na compreensão de figurado no TEA) e uma razão a mais: a
 *    revisão achou "nome sujo" e "abrir mão" DENTRO dos ensinamentos, logo
 *    antes de perguntas que tinham acabado de ser reescritas para tirar
 *    exatamente essas expressões. O texto contradizia a pergunta.
 * 6. Nada fora do Latin-1 e nenhum travessão: as fontes do cofrinho não têm
 *    esses glifos e desenhariam um retângulo vazio. Título de uma linha,
 *    página de no máximo cinco. Conferido em PIXEL por `npm run quiz:validar`.
 */
export const ensinamentos8a9: EnsinamentoSeed[] = [
  // ===========================================================================
  // Eixo PLA - planejamento do uso de recursos
  //
  // Duas raízes, e as duas são fatos sobre o mundo, não conselhos: o dinheiro
  // é limitado (PLA04) e o dinheiro vem de algum lugar (PLA12). Todo o resto
  // do eixo é consequência de uma delas.
  // ===========================================================================
  {
    bcb: "EF03PLA04", eixo: "PLA",
    requer: [],
    titulo: "O dinheiro acaba",
    paginas: [
      "O dinheiro de qualquer pessoa é limitado. Existe uma quantidade e ela acaba. Ninguém compra tudo o que quer, nem quem ganha muito.",
      "Por isso toda compra é uma escolha. Antes de gastar, pergunte: é isso mesmo que eu mais quero agora?",
    ],
  },
  {
    bcb: "EF03PLA07", eixo: "PLA",
    requer: ["EF03PLA04"],
    titulo: "Escolher tem um preço",
    paginas: [
      "Se o dinheiro acaba, escolher uma coisa é deixar de ter outra. Esse nome comprido, custo de oportunidade, é só isso: o que você não levou.",
      "Um fone de R$ 30 que dura 3 meses sai mais caro que um de R$ 50 que dura 2 anos. Em 2 anos o barato seria comprado 8 vezes.",
    ],
    tea: {
      titulo: "Escolher deixa algo de fora",
      paginas: [
        "O dinheiro acaba. Então escolher uma coisa é não levar a outra. Isso tem um nome: custo de oportunidade. É a coisa que você não levou.",
        "Um fone de R$ 30 dura 3 meses. Um de R$ 50 dura 2 anos. Em 2 anos você compraria o de R$ 30 oito vezes. Isso dá R$ 240.",
      ],
    },
  },
  {
    bcb: "EF04PLA08", eixo: "PLA",
    requer: ["EF03PLA07"],
    titulo: "O que ficou de fora",
    paginas: [
      "Custo de oportunidade você já conhece: é a coisa que você não levou. Agora ele num caso seu.",
      "Você tinha R$ 40 e escolheu o jogo. O custo de oportunidade foi o tênis. Não é errado escolher o jogo, desde que você saiba o que deixou.",
    ],
  },
  {
    bcb: "EF03PLA13", eixo: "PLA",
    requer: ["EF03PLA07"],
    titulo: "Comprar por comprar",
    paginas: [
      "Toda compra deixa alguma coisa de fora. Consumismo é comprar sem precisar, só pela vontade do momento, e pagar esse custo sem perceber.",
      "Comprar uma coisa e nunca usar mostra que ela não era preciso. Esperar um dia antes de decidir revela se a vontade era de verdade.",
    ],
  },
  {
    bcb: "EF03PLA14", eixo: "PLA",
    requer: ["EF03PLA13"],
    titulo: "Quem paga a propaganda",
    paginas: [
      "A vontade do momento não nasce sozinha. A propaganda mostra crianças felizes com o brinquedo para você ligar o produto à felicidade.",
      "Quem paga o anúncio é quem vende. Um youtuber que elogia um produto pode ter recebido para isso. Pergunte se você queria aquilo antes do anúncio.",
    ],
  },
  {
    bcb: "EF03PLA03", eixo: "PLA",
    requer: ["EF03PLA13"],
    titulo: "A lista vem antes da loja",
    paginas: [
      "Contra a compra por impulso existe uma defesa: decidir antes de chegar na loja. A lista escolhe no lugar da vontade, e com fome tudo parece necessário.",
      "No plano da casa vêm primeiro os gastos que se repetem todo mês: luz, água e aluguel. O que sobra depois deles é o que dá para escolher.",
    ],
  },
  {
    bcb: "EF03PLA05", eixo: "PLA",
    requer: ["EF03PLA04"],
    titulo: "Por que o preço muda",
    paginas: [
      "O dinheiro acaba, e os produtos também acabam. Quando muita gente quer uma coisa que está faltando, o preço sobe. Quando tem de sobra, o preço cai.",
      "Na época da colheita a feira fica cheia de manga e ela fica barata. Comprar fruta da época custa menos pelo mesmo produto.",
    ],
    tea: {
      paginas: [
        "O dinheiro acaba. Os produtos também podem faltar. Quando um produto está faltando e muita gente quer, o preço sobe. Quando sobra produto, o preço cai.",
        "Na época da colheita a feira fica cheia de manga. Aí a manga fica barata. Comprar fruta da época custa menos.",
      ],
    },
  },
  {
    bcb: "EF03PLA08", eixo: "PLA",
    requer: ["EF03PLA05"],
    titulo: "O preço não é só o preço",
    paginas: [
      "O preço da etiqueta nem sempre é tudo o que você paga. Entrega e taxas entram na conta e podem mudar qual loja sai mais barata.",
      "Um tênis de R$ 150 com R$ 20 de entrega custa R$ 170. Antes de comparar duas lojas, some tudo em cada uma.",
    ],
  },
  {
    bcb: "EF04PLA09", eixo: "PLA",
    requer: ["EF03PLA08"],
    titulo: "Qual embalagem compensa",
    paginas: [
      "Somar o total você já faz. Falta dividir: para comparar tamanhos diferentes, veja quanto custa cada unidade.",
      "2 litros por R$ 10 dá R$ 5 o litro. 1 litro por R$ 6 dá R$ 6 o litro. O pacote grande costuma compensar, mas nem sempre: faça a conta.",
    ],
  },
  {
    bcb: "EF04PLA10", eixo: "PLA",
    requer: ["EF04PLA09"],
    titulo: "Como ler um desconto",
    paginas: [
      "Preço por unidade você já calcula. Porcentagem é a mesma ideia de dividir: 50% é metade do preço, e 20% é R$ 20 a menos em cada R$ 100.",
      "Um jogo de R$ 100 com 20% de desconto custa R$ 80. Confira o preço antigo em outra loja: às vezes ele subiu pouco antes da promoção.",
    ],
  },
  {
    bcb: "EF04PLA02", eixo: "PLA",
    requer: ["EF03PLA08"],
    titulo: "Marca ou produto",
    paginas: [
      "Comparar o total você já faz. Agora compare o valor: o que uma coisa vale depende do uso que ela tem para você, e não do nome na etiqueta.",
      "Dois cadernos iguais custam diferente só pela marca da capa. E a mesma internet é necessidade para estudar e desejo para passar o tempo.",
    ],
  },
  {
    bcb: "EF03PLA02", eixo: "PLA",
    requer: ["EF03PLA08"],
    titulo: "Dividir o custo",
    paginas: [
      "Somar o custo total você já faz. Dividir é o contrário: quando várias pessoas pagam juntas, a parte de cada uma fica menor.",
      "Três amigos e uma pizza de R$ 60 dá R$ 20 para cada. Dá para dividir jogo, presente e lanche. Combine antes quanto cada um entra.",
    ],
  },
  {
    bcb: "EF04PLA03", eixo: "PLA",
    requer: ["EF03PLA04"],
    titulo: "Débito e crédito",
    paginas: [
      "O dinheiro acaba, e as duas formas de pagar tratam isso de jeitos opostos. No débito o valor sai da conta na hora. No crédito ele sai quando a fatura chega.",
      "Por isso o débito ajuda a perceber quanto você já gastou: o saldo da conta diminui na mesma hora da compra.",
    ],
  },
  {
    bcb: "EF04PLA04", eixo: "PLA",
    requer: ["EF04PLA03"],
    titulo: "O crédito não é seu",
    paginas: [
      "No crédito o valor sai depois, e existe um motivo: o dinheiro é do banco. Ele paga a loja por você e cobra de você mais tarde.",
      "Até a fatura ser paga, aquilo é uma dívida sua. O limite do cartão é quanto o banco deixa você dever, não quanto você tem.",
    ],
  },
  {
    bcb: "EF04PLA05", eixo: "PLA",
    requer: ["EF04PLA04"],
    titulo: "O que é a fatura",
    paginas: [
      "A dívida do cartão chega num papel só. A fatura é a conta com tudo o que foi gasto no crédito durante o mês.",
      "Ela junta compras de dias diferentes num valor único. É por isso que o valor assusta quando ninguém anotou nada no caminho.",
    ],
  },
  {
    bcb: "EF04PLA07", eixo: "PLA",
    requer: ["EF04PLA05", "EF04PLA10"],
    titulo: "À vista ou parcelado",
    paginas: [
      "Você já soma valores e já lê porcentagem. Use os dois: o parcelado só é igual ao à vista quando a soma das parcelas dá o mesmo total.",
      "3 vezes de R$ 35 dá R$ 105, e à vista sai R$ 90. Parcelar ajuda quando falta dinheiro agora, mas aqui custou R$ 15 a mais.",
    ],
  },
  {
    bcb: "EF03PLA12", eixo: "PLA",
    requer: [],
    titulo: "De onde vem a renda",
    paginas: [
      "Renda é o dinheiro que entra para uma pessoa. Quem trabalha recebe pelo que faz. Quem tem uma loja recebe pelo que vende.",
      "Só que o dono da loja paga mercadoria, luz e aluguel antes. Vender muito não é ganhar muito: conta o que sobra no fim do mês.",
    ],
  },
  {
    bcb: "EF03PLA10", eixo: "PLA",
    requer: ["EF03PLA12"],
    titulo: "Aprender vale dinheiro",
    paginas: [
      "A renda vem do trabalho, e nem todo trabalho paga igual. Quem aprende coisas que poucas pessoas sabem fazer costuma receber mais por elas.",
      "O resultado demora a aparecer, e aparece. Diferente do dinheiro, o que você aprende não acaba quando é usado.",
    ],
  },
  {
    bcb: "EF04PLA12", eixo: "PLA",
    requer: ["EF03PLA12", "EF03PLA08"],
    titulo: "O caminho do alimento",
    paginas: [
      "Quem vende tem custos antes de vender, e o preço final carrega todos eles. Antes de chegar ao mercado, o alimento é plantado, colhido, transportado e guardado.",
      "Cada etapa custou dinheiro. Por isso a fruta na feira custa mais que na roça: alguém pagou o caminho entre as duas.",
    ],
    tea: {
      paginas: [
        "Quem vende paga custos antes de vender. Esses custos entram no preço final. O alimento é plantado, colhido, transportado e guardado antes de chegar ao mercado.",
        "Cada etapa custou dinheiro. Por isso a fruta custa mais na feira do que na roça. O transporte foi pago por alguém.",
      ],
    },
  },
  {
    bcb: "EF04PLA11", eixo: "PLA",
    requer: ["EF03PLA08"],
    titulo: "Troco e nota fiscal",
    paginas: [
      "Conferir o que você paga vale também depois da compra. Se o vendedor devolver troco a mais, o certo é avisar: o dinheiro é da loja e faz falta para ela.",
      "A nota fiscal prova que a compra aconteceu. Sem ela fica difícil trocar um produto com defeito ou usar a garantia.",
    ],
  },

  // ===========================================================================
  // Eixo POU - poupança ativa
  //
  // A raiz do eixo NÃO é "poupar é bom": é o custo de oportunidade do eixo
  // PLA, visto ao contrário. Poupar é abrir mão do agora para ter o depois, e
  // uma criança que ainda não entendeu que escolher deixa algo de fora não tem
  // onde encaixar isso.
  // ===========================================================================
  {
    bcb: "EF03POU02", eixo: "POU",
    requer: ["EF03PLA07"],
    titulo: "Poupar é escolher a hora",
    paginas: [
      "Escolher deixa algo de fora, e poupar é escolher ao contrário: você deixa de gastar hoje para poder gastar depois.",
      "Não é perder o dinheiro. Ele continua seu. O que muda é a hora de usar, e esperar costuma comprar mais.",
    ],
  },
  {
    bcb: "EF03POU03", eixo: "POU",
    requer: ["EF03POU02"],
    titulo: "Pouco por vez vira muito",
    paginas: [
      "Esperar sozinho não junta nada. O que junta é repetir: um valor pequeno guardado muitas vezes vira um valor grande.",
      "R$ 10 por mês durante um ano dá R$ 120. Quem começa mais cedo termina com mais, porque passou mais tempo guardando.",
    ],
  },
  {
    bcb: "EF03POU06", eixo: "POU",
    requer: ["EF03POU03"],
    titulo: "Quanto guardar por mês",
    paginas: [
      "Repetir um valor pequeno funciona, e dá para calcular o valor exato: divida a meta pelos meses que você tem.",
      "R$ 240 em 12 meses dá R$ 20 por mês. Se R$ 20 não couber, aumente o prazo em vez de desistir da meta.",
    ],
  },
  {
    bcb: "EF03POU05", eixo: "POU",
    requer: ["EF03POU06"],
    titulo: "Anotar mostra o que falta",
    paginas: [
      "Você já calcula quanto precisa guardar por mês. Anotar quanto já guardou mostra a outra metade da conta: o quanto ainda falta.",
      "Ver o valor subir todo mês dá vontade de continuar. Quem não anota perde a conta e acha que não avançou nada.",
    ],
    tea: {
      paginas: [
        "Você já calcula quanto guardar por mês. Anotar quanto já guardou mostra a outra parte da conta: quanto ainda falta.",
        "Ver o valor subir todo mês dá vontade de continuar. Quem não anota não sabe quanto já juntou.",
      ],
    },
  },
  {
    bcb: "EF04POU04", eixo: "POU",
    requer: ["EF03POU06"],
    titulo: "Quando a meta não fecha",
    paginas: [
      "Nem todo mês cabe o valor que você calculou. Juntar R$ 70 de uma meta de R$ 100 não é fracasso: faltam R$ 30.",
      "Dá para aumentar o prazo ou baixar o valor da meta. Desistir apaga o que já foi juntado, e pegar emprestado costuma sair pior.",
    ],
  },
  {
    bcb: "EF04POU03", eixo: "POU",
    requer: ["EF03POU03"],
    titulo: "Guardar primeiro",
    paginas: [
      "Repetir o valor é mais fácil quando ele sai antes do resto. Guardar no começo do mês funciona melhor que guardar o que sobrar, porque quase nunca sobra.",
      "Guarde num lugar separado do dinheiro de gastar. Assim o valor cobre um imprevisto sem virar dívida, e não some em compras pequenas.",
    ],
    tea: {
      paginas: [
        "Repetir o valor é mais fácil quando ele sai antes do resto. Guardar no começo do mês funciona melhor que guardar o que sobrar. Quase nunca sobra.",
        "Guarde o valor num lugar separado do dinheiro de gastar. Dinheiro que está perto é gasto sem pensar.",
      ],
    },
  },
  {
    bcb: "EF03POU04", eixo: "POU",
    requer: ["EF03POU02"],
    titulo: "A caderneta de poupança",
    paginas: [
      "Guardar precisa de um lugar. A poupança é uma conta do banco feita para isso: o dinheiro fica separado do dinheiro do dia a dia.",
      "É simples e segura. Não deixa ninguém rico, e o dinheiro não some. Para quem está começando a guardar, ela basta.",
    ],
  },
  {
    bcb: "EF03POU01", eixo: "POU",
    requer: ["EF03POU04"],
    titulo: "Dinheiro que rende",
    paginas: [
      "Na poupança o dinheiro não fica parado: o banco paga um valor a você por deixar ele ali. Esse valor é o rendimento.",
      "No segundo ano o rendimento vem do que você guardou mais o que já tinha rendido. É por isso que o tempo muda tanto o resultado.",
    ],
  },
  {
    bcb: "EF04POU05", eixo: "POU",
    requer: ["EF03POU01"],
    titulo: "O que é aplicar",
    paginas: [
      "Render não acontece só na poupança. Aplicar é colocar o dinheiro num lugar onde ele rende, em vez de deixar ele parado.",
      "Existem lugares que rendem mais. Antes de escolher, pergunte três coisas: quanto rende, quanto custa e quando dá para tirar.",
    ],
  },
  {
    bcb: "EF04POU01", eixo: "POU",
    requer: ["EF04POU05"],
    titulo: "Seguro ou arriscado",
    paginas: [
      "Lugar que rende mais costuma ter mais risco. Risco é a chance de o resultado ser pior do que você esperava.",
      "Na poupança você sabe que o dinheiro vai estar lá. Quem promete deixar você rico rápido costuma estar aplicando um golpe.",
    ],
  },
  {
    bcb: "EF04POU02", eixo: "POU",
    requer: ["EF04POU05"],
    titulo: "Mover dinheiro pode custar",
    paginas: [
      "Antes de tirar o dinheiro de um lugar e levar para outro, confira a taxa. Algumas aplicações cobram para entrar ou para sair.",
      "Uma taxa pequena repetida muitas vezes reduz boa parte do rendimento. Pergunte quanto custa antes de mudar o dinheiro de lugar.",
    ],
  },

  // ===========================================================================
  // Eixo CRE - uso do crédito
  //
  // A raiz do eixo é a fatura do cartão (PLA04), e não uma definição solta de
  // crédito: o cartão é o crédito que a criança de 8 anos já viu em casa. Daí
  // em diante o eixo generaliza para qualquer empréstimo.
  // ===========================================================================
  {
    bcb: "EF03CRE01", eixo: "CRE",
    requer: ["EF04PLA04"],
    titulo: "O crédito adianta dinheiro",
    paginas: [
      "O cartão de crédito usa dinheiro do banco, e isso vale para qualquer crédito: ele adianta um dinheiro que você ainda não tem.",
      "Ele não aumenta o que você ganha. Só muda a data. O que vem para hoje vai faltar no mês seguinte.",
    ],
  },
  {
    bcb: "EF03CRE03", eixo: "CRE",
    requer: ["EF03CRE01"],
    titulo: "Juros, o preço do crédito",
    paginas: [
      "Adiantar dinheiro custa. Quando você pega emprestado, devolve mais do que pegou, e essa diferença se chama juro.",
      "Quanto mais tempo demora a pagar, maior fica a dívida, porque o juro se soma a cada mês. Cada parcela compromete um mês seguinte.",
    ],
  },
  {
    bcb: "EF04CRE03", eixo: "CRE",
    requer: ["EF03CRE01"],
    titulo: "Para que serve o crédito",
    paginas: [
      "Adiantar dinheiro resolve um problema real: ter agora algo que você só teria depois de juntar por muito tempo.",
      "Compensa quando é urgente ou quando a coisa dura anos. Para o que acaba rápido, a dívida costuma durar mais que o produto.",
    ],
  },
  {
    bcb: "EF04CRE04", eixo: "CRE",
    requer: ["EF04CRE03", "EF03CRE03"],
    titulo: "Quando vale pegar",
    paginas: [
      "Juntando as duas ideias: o crédito serve para o que dura, e cobra juros. Então ele compensa quando a compra dura mais que a dívida.",
      "Se dois lugares emprestam o mesmo valor, escolha o de juros menores. A diferença só aparece quando você soma o total.",
    ],
    tea: {
      titulo: "Quando pegar emprestado",
      paginas: [
        "O crédito serve para comprar o que dura. O crédito cobra juros. Então pegar emprestado compensa quando a compra dura mais tempo que a dívida.",
        "Dois lugares emprestam o mesmo valor com juros diferentes. Escolha o de juros menores. Some o total para ver a diferença.",
      ],
    },
  },
  {
    bcb: "EF04CRE05", eixo: "CRE",
    requer: ["EF03CRE03", "EF04PLA07"],
    titulo: "Com juros e sem juros",
    paginas: [
      "Somar as parcelas você já faz. Sem juros, a soma dá o mesmo que o preço à vista. Com juros, dá mais, e a diferença é o preço do crédito.",
      "Quem deixa de pagar entra numa lista de devedores. Depois disso fica difícil conseguir crédito por um bom tempo.",
    ],
  },
  {
    bcb: "EF04CRE01", eixo: "CRE",
    requer: ["EF03CRE03"],
    titulo: "Para quem o banco empresta",
    paginas: [
      "Como o crédito cobra juros, quem empresta quer receber de volta. O banco empresta para quem mostra que consegue pagar.",
      "Emprestar para quem não pode pagar faz mal aos dois. Se um amigo não devolveu, combinar um novo prazo resolve mais que brigar.",
    ],
  },
  {
    bcb: "EF04CRE02", eixo: "CRE",
    requer: ["EF03PLA07"],
    titulo: "Emprestar também custa",
    paginas: [
      "Custo de oportunidade vale também quando é você quem empresta: enquanto o objeto está com o outro, você não pode usar.",
      "Emprestar o videogame e ficar uma semana sem ele tem esse custo. Combine a data da volta antes de entregar.",
    ],
  },
];
