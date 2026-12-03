import type { VarianteTea } from "./quiz-tipos";

// =============================================================================
// Variantes TEA do catálogo — redação literal da MESMA pergunta.
//
// A fundamentação e as sete regras de reescrita (R1 a R7) estão em
// `quiz-tipos.ts`, junto da definição de VarianteTea. Em uma linha: Kalandadze
// et al. (2018) mostram desvantagem média de g = -0,57 na compreensão de
// linguagem figurada no TEA, que some quando os grupos são pareados por
// habilidade linguística. Logo, o enunciado figurado mede linguagem, não
// finanças — e é o enunciado que muda aqui, nunca o conteúdo.
//
// POR QUE A CHAVE É O ENUNCIADO PADRÃO
// É a mesma chave natural que o seeder usa para reconhecer uma pergunta sem
// duplicá-la. Chave de texto quebra em silêncio se o padrão for reescrito, e
// por isso `npm run quiz:validar` RECUSA o catálogo quando uma chave daqui não
// casa com nenhuma pergunta — o erro aparece antes de chegar ao banco.
//
// POR QUE NEM TODA PERGUNTA ESTÁ AQUI
// Ausência não é lacuna: significa que o enunciado padrão já passa nas sete
// regras e é servido aos dois perfis sem alteração. Duplicar texto idêntico
// inflaria a cobertura no relatório sem adaptar nada, e esconderia quais
// perguntas de fato exigiam trabalho. O validador imprime os dois números.
// =============================================================================

export const variantesTea: Record<string, VarianteTea> = {
  // ===========================================================================
  // 6 e 7 anos
  // ===========================================================================
  "Por que uma nota de papel tem valor?": {
    enunciado: "Uma nota de papel vale dinheiro por qual motivo?",
    alternativas: ["Porque compra coisas", "Porque o papel é caro", "Porque tem ouro dentro"],
    motivos: ["opcoes"],
  },
  "Qual destes é um bem, uma coisa que dá para pegar?": {
    // R2: a definição vinha encaixada entre vírgulas dentro da pergunta.
    enunciado: "Bem é uma coisa que dá para pegar. Qual destes é um bem?",
    motivos: ["clausulas"],
  },
  "Quando alguém compra alguma coisa, chamamos isso de...": {
    enunciado: "Comprar um bem ou um serviço tem um nome. Qual é?",
    alternativas: ["Consumo", "Poupança", "Empréstimo"],
    motivos: ["clausulas", "opcoes"],
  },
  "O mesmo caderno custa R$ 8 numa loja e R$ 6 na outra. Onde comprar?": {
    // R4: "onde comprar?" pede uma decisão sua; a resposta honesta de quem lê
    // ao pé da letra pode ser "onde eu quiser". Vira pergunta de fato.
    enunciado: "O mesmo caderno custa R$ 8 e R$ 6 em duas lojas. Onde custa menos?",
    alternativas: ["Na loja de R$ 6", "Na loja de R$ 8", "Custa igual nas duas"],
    motivos: ["hipotetico"],
  },
  "Antes de comprar um brinquedo, o que ajuda a decidir?": {
    enunciado: "Qual par de coisas ajuda a decidir uma compra?",
    alternativas: ["O preço e o uso", "A cor e o brilho", "O peso e o tamanho"],
    motivos: ["avaliativo", "opcoes"],
  },
  "Um brinquedo caro é sempre melhor que um barato?": {
    // R5: pergunta retórica, com a resposta já embutida no "sempre".
    enunciado: "O que mostra se um brinquedo serve para você?",
    alternativas: ["O que ele faz", "O preço dele", "A marca dele"],
    motivos: ["avaliativo", "retorico"],
  },
  "Numa promoção, o que é bom conferir?": {
    // R6: a armadilha (loja inventar o preço antigo) estava subentendida; aqui
    // ela é dita, e a pergunta deixa de exigir desconfiança para ser resolvida.
    enunciado: "Uma loja pode inventar o preço antigo. Como conferir a promoção?",
    alternativas: ["Vendo o preço em outra loja", "Vendo a cor do cartaz", "Vendo o tamanho da caixa"],
    motivos: ["implicito", "avaliativo"],
  },
  "Você paga R$ 10 por algo de R$ 7. Quanto deve voltar de troco?": {
    enunciado: "Um doce custa R$ 7. Você paga com R$ 10. Qual é o troco?",
    motivos: ["implicito"],
  },
  "Além de dinheiro em papel, como mais dá para pagar uma compra?": {
    enunciado: "O que serve para pagar sem usar dinheiro de papel?",
    alternativas: ["O cartão", "A moeda", "A cédula"],
    motivos: ["implicito", "opcoes"],
  },
  "Quando um adulto paga com cartão, o dinheiro...": {
    enunciado: "Um adulto paga com cartão de débito. O dinheiro sai de onde?",
    alternativas: ["Da conta do banco dele", "De lugar nenhum", "Do caixa da loja"],
    explicacao: "O cartão não cria dinheiro. Ele tira da conta o valor que foi gasto.",
    motivos: ["clausulas", "implicito"],
  },
  "O que é uma conta no banco?": {
    // R7: "uma conta de luz" jogava com os dois sentidos de "conta".
    enunciado: "O que é uma conta de banco?",
    alternativas: ["Onde o dinheiro fica guardado", "Um papel para pagar a luz", "Uma lista de compras"],
    motivos: ["opcoes"],
  },
  "De onde vem o dinheiro que a sua família usa nas contas?": {
    enunciado: "De onde vem o dinheiro que uma família usa para pagar?",
    motivos: ["implicito", "opcoes"],
  },
  "Quem vende pão na padaria recebe dinheiro por quê?": {
    enunciado: "Por que quem vende pão na padaria recebe dinheiro?",
    alternativas: ["Pelo trabalho que faz", "Porque pediu o dinheiro", "Porque o pão é barato"],
    motivos: ["clausulas"],
  },
  "Ganhar dinheiro no aniversário é o mesmo que ganhar trabalhando?": {
    enunciado: "Qual destes é salário?",
    alternativas: ["Dinheiro de um trabalho", "Dinheiro de presente", "Dinheiro achado na rua"],
    motivos: ["retorico"],
  },
  "A propaganda diz que o brinquedo é o melhor. Isso é sempre verdade?": {
    // R5 + R6: exigia perceber a intenção de quem anuncia. Agora pergunta o
    // fato de onde essa intenção vem - quem paga o anúncio.
    enunciado: "Quem paga a propaganda de um brinquedo?",
    alternativas: ["Quem vende o brinquedo", "Quem compra o brinquedo", "A televisão"],
    explicacao: "Quem paga o anúncio quer vender. Por isso ele mostra só o lado bom.",
    motivos: ["retorico", "implicito"],
  },
  "Comer é uma necessidade ou um desejo?": {
    enunciado: "Comer é uma necessidade ou um desejo?",
    alternativas: ["Necessidade", "Desejo", "Nenhum dos dois"],
    motivos: ["opcoes"],
  },
  "Qual destes é um desejo, e não uma necessidade?": {
    enunciado: "Desejo é o que você quer mas não precisa. Qual destes é desejo?",
    motivos: ["clausulas", "retorico"],
  },
  "Se o dinheiro não dá para tudo, o que se compra primeiro?": {
    enunciado: "O dinheiro não dá para tudo. O que a família compra primeiro?",
    motivos: ["clausulas"],
  },
  "Você tem R$ 5. O doce custa R$ 5 e o suco R$ 5. Dá para os dois?": {
    enunciado: "Doce custa R$ 5. Suco custa R$ 5. Com R$ 5 dá para comprar quantos?",
    alternativas: ["Só um", "Os dois", "Nenhum"],
    motivos: ["retorico", "clausulas"],
  },
  "Você recebeu R$ 20. O que é mais cuidadoso fazer primeiro?": {
    // R3: "mais cuidadoso" pede inferir um padrão de conduta não declarado.
    enunciado: "Pensar antes de gastar evita qual problema?",
    alternativas: ["Comprar o que não queria", "Ganhar menos dinheiro", "Perder o troco"],
    motivos: ["avaliativo"],
  },
  "Você quer um doce só porque o amigo comprou. É um bom motivo?": {
    enunciado: "Você compra um doce só porque o amigo comprou. Quem escolheu?",
    alternativas: ["O seu amigo", "Você", "A loja"],
    explicacao: "Comprar porque o outro comprou gasta o seu dinheiro com o desejo dele.",
    motivos: ["avaliativo", "retorico"],
  },
  "Levar lanche de casa em vez de comprar na escola faz o quê?": {
    enunciado: "Levar lanche de casa custa menos que comprar. O que sobra?",
    alternativas: ["Mais dinheiro", "Menos dinheiro", "O mesmo dinheiro"],
    motivos: ["implicito"],
  },
  "Ter um cachorro custa dinheiro depois de levá-lo para casa?": {
    enunciado: "Depois de levar um cachorro para casa, o que ainda custa?",
    alternativas: ["A comida e o remédio", "O preço já pago", "A viagem até a loja"],
    motivos: ["retorico"],
  },
  "Um brinquedo a pilha custa R$ 30. O que mais vai dar gasto?": {
    enunciado: "Um brinquedo a pilha custa R$ 30. O que você ainda vai pagar?",
    alternativas: ["As pilhas novas", "A caixa do brinquedo", "O manual do brinquedo"],
    motivos: ["implicito"],
  },
  "Comprar menos coisas ajuda o planeta?": {
    // R1: "ajudar o planeta" é figurado. Aqui a relação é dita pelo que é.
    enunciado: "Cada coisa comprada usou água e energia. Comprar menos usa quanto?",
    alternativas: ["Menos água e energia", "Mais água e energia", "A mesma quantidade"],
    explicacao: "Tudo que se compra usou água, energia e material para ser feito.",
    motivos: ["figurado", "retorico"],
  },
  "Guardar um pouquinho toda semana funciona?": {
    enunciado: "Em um ano, quem junta mais dinheiro?",
    alternativas: ["Quem guarda toda semana", "Quem guarda uma vez só", "Os dois juntam igual"],
    explicacao: "Pouco e sempre vira muito: R$ 5 por semana viram R$ 260 em um ano.",
    motivos: ["retorico", "avaliativo"],
  },
  "Você ganhou R$ 10. Qual escolha deixa você com algo guardado?": {
    enunciado: "Você ganhou R$ 10. Qual escolha deixa dinheiro guardado?",
    motivos: ["implicito"],
  },
  "Você quer um jogo de R$ 60 e junta R$ 10 por semana. Quantas semanas?": {
    enunciado: "Um jogo custa R$ 60. Você junta R$ 10 por semana. Quantas semanas?",
    motivos: ["clausulas"],
  },
  "Sua meta é R$ 40 e você já tem R$ 25. Quanto falta?": {
    enunciado: "Sua meta é R$ 40. Você já tem R$ 25. Quanto falta?",
    motivos: ["clausulas"],
  },
  "Qual destas é uma meta boa de guardar dinheiro?": {
    // R3: "boa" virou critério declarado - ter valor E prazo.
    enunciado: "Uma meta precisa ter valor e prazo. Qual destas tem os dois?",
    alternativas: ["Juntar R$ 50 em 10 semanas", "Guardar dinheiro um dia", "Ficar rico"],
    motivos: ["avaliativo"],
  },
  "Ter uma meta ajuda a não gastar à toa?": {
    enunciado: "Ter uma meta ajuda a recusar qual tipo de compra?",
    alternativas: ["A compra não planejada", "A compra de comida", "A compra da sua meta"],
    motivos: ["figurado", "retorico"],
  },
  "Você gastou toda a mesada num doce. O que perdeu junto?": {
    enunciado: "Você gastou toda a mesada num doce. Dá para comprar o quê?",
    alternativas: ["Nada, o dinheiro acabou", "Outro doce igual", "Um brinquedo"],
    motivos: ["implicito"],
  },
  "Entre um doce agora e dois doces amanhã, o que rende mais?": {
    // R1: doce não "rende". O verbo financeiro aplicado a doce é metáfora.
    enunciado: "Um doce hoje ou dois doces amanhã. Qual dá mais doces?",
    alternativas: ["Dois doces amanhã", "Um doce hoje", "As duas dão igual"],
    motivos: ["figurado", "clausulas"],
  },
  "Esperar para comprar algo melhor é sinal de quê?": {
    enunciado: "Esperar para juntar mais dinheiro tem um nome. Qual é?",
    alternativas: ["Paciência", "Preguiça", "Pressa"],
    motivos: ["figurado", "avaliativo"],
  },
  "Colocar dinheiro na conta do banco se chama...": {
    enunciado: "Qual é o nome de colocar dinheiro na conta do banco?",
    alternativas: ["Depósito", "Saque", "Troco"],
    motivos: ["clausulas", "opcoes"],
  },
  "Tirar dinheiro da conta do banco se chama...": {
    enunciado: "Qual é o nome de tirar dinheiro da conta do banco?",
    alternativas: ["Saque", "Depósito", "Desconto"],
    motivos: ["clausulas", "opcoes"],
  },
  "Guardar para comprar algo na semana que vem é um plano de...": {
    enunciado: "Guardar para comprar na semana que vem é de qual prazo?",
    alternativas: ["Curto prazo", "Longo prazo", "Prazo nenhum"],
    motivos: ["clausulas", "opcoes"],
  },
  "Guardar dinheiro para quando você for adulto é um plano de...": {
    enunciado: "Guardar para quando você for adulto é de qual prazo?",
    alternativas: ["Longo prazo", "Curto prazo", "Prazo de um dia"],
    motivos: ["clausulas", "opcoes"],
  },
  "Por que é mais fácil guardar num cofrinho que no bolso?": {
    enunciado: "O dinheiro fica mais difícil de gastar em qual lugar?",
    alternativas: ["No cofrinho", "No bolso", "Na mão"],
    motivos: ["avaliativo"],
  },
  "É melhor guardar o dinheiro ou deixar solto no bolso?": {
    enunciado: "O que costuma acontecer com dinheiro solto no bolso?",
    alternativas: ["Ele é gasto sem pensar", "Ele rende mais", "Ele dobra de valor"],
    motivos: ["avaliativo"],
  },
  "Contar quanto você já juntou ajuda em quê?": {
    enunciado: "Contar quanto você já juntou mostra o quê?",
    alternativas: ["Quanto ainda falta", "Quanto você vai gastar", "Quanto o banco rende"],
    motivos: ["implicito"],
  },
  "Contar para a família qual é a sua meta ajuda?": {
    enunciado: "Falar da sua meta para a família traz o quê?",
    alternativas: ["Ajuda e lembretes", "Mais gastos", "Menos dinheiro"],
    motivos: ["retorico", "opcoes"],
  },
  "Se você tirar um pouco da sua poupança toda semana, a meta...": {
    enunciado: "Você tira um pouco da poupança toda semana. A meta chega quando?",
    alternativas: ["Mais tarde", "Mais cedo", "No mesmo dia"],
    motivos: ["clausulas"],
  },
  "Fazer um plano de quanto guardar por semana serve para quê?": {
    enunciado: "Um plano diz quanto guardar por semana. Ele mostra o quê?",
    alternativas: ["A data que a meta chega", "O preço do produto", "O valor da mesada"],
    motivos: ["clausulas"],
  },
  "Quem guarda dinheiro consegue comprar coisas maiores?": {
    enunciado: "Juntar dinheiro por vários meses permite comprar o quê?",
    alternativas: ["Coisas mais caras", "Coisas mais baratas", "Nada a mais"],
    motivos: ["retorico"],
  },
  "Você empresta o seu brinquedo para quem?": {
    // R4: perguntava a sua preferência e pontuava uma única resposta.
    enunciado: "Quem devolve o brinquedo emprestado ganha o quê?",
    alternativas: ["Chance de pegar de novo", "Um brinquedo de presente", "Dinheiro pelo empréstimo"],
    motivos: ["hipotetico"],
  },
  "Se você esquecer de devolver o que pegou emprestado, o que acontece?": {
    enunciado: "Você não devolveu o que pegou emprestado. O que acontece?",
    motivos: ["clausulas"],
  },
  "Levar algo da loja hoje e pagar depois significa que...": {
    enunciado: "Você leva um produto hoje e paga depois. Você vai pagar?",
    alternativas: ["Sim, na data combinada", "Não, é de graça", "Não, já foi pago"],
    motivos: ["clausulas", "implicito"],
  },
  "Comprar fiado no mercado quer dizer...": {
    enunciado: "Comprar fiado é o nome de qual forma de pagar?",
    alternativas: ["Levar agora e pagar depois", "Pagar antes de levar", "Pagar menos que o preço"],
    motivos: ["clausulas", "opcoes"],
  },
  "Pedir dinheiro emprestado resolve tudo?": {
    // R5: "resolve tudo" é exagero retórico. Vira um caso com número.
    enunciado: "Você pega R$ 10 emprestado hoje. Quanto devolve depois?",
    alternativas: ["R$ 10", "R$ 0", "R$ 5"],
    explicacao: "Empréstimo adianta o dinheiro, não cria. O que vem hoje volta depois.",
    motivos: ["retorico", "figurado"],
  },

  // ===========================================================================
  // 8 e 9 anos
  // ===========================================================================
  "Dizer que o dinheiro é limitado quer dizer o quê?": {
    enunciado: "O que significa dizer que o dinheiro é limitado?",
    motivos: ["clausulas"],
  },
  "Quando muita gente quer um produto que está faltando, o preço...": {
    enunciado: "Um produto está faltando. Muita gente quer. O preço faz o quê?",
    alternativas: ["Sobe", "Cai", "Fica igual"],
    motivos: ["clausulas", "opcoes"],
  },
  "Na época da colheita tem muita manga na feira. O preço dela...": {
    enunciado: "Na colheita tem muita manga na feira. O preço dela faz o quê?",
    alternativas: ["Cai", "Sobe", "Fica igual"],
    motivos: ["clausulas", "opcoes"],
  },
  "Escolher uma coisa e abrir mão de outra tem um nome. Qual?": {
    // R1: "abrir mão" é expressão idiomática - ninguém abre a mão de nada.
    enunciado: "Escolher uma coisa e não levar a outra tem um nome. Qual é?",
    motivos: ["figurado"],
  },
  "Você usou R$ 40 num jogo em vez do tênis. O custo de oportunidade foi...": {
    enunciado: "Você comprou o jogo e não o tênis. O custo de oportunidade foi qual?",
    alternativas: ["O tênis", "Os R$ 40 do jogo", "Nenhum"],
    motivos: ["clausulas"],
  },
  "Um fone de R$ 50 dura 2 anos. Um de R$ 30 dura 3 meses. Qual compensa?": {
    enunciado: "Fone de R$ 50 dura 2 anos. O de R$ 30 dura 3 meses. Qual gasta menos?",
    alternativas: ["O de R$ 50", "O de R$ 30", "Os dois gastam igual"],
    motivos: ["avaliativo"],
  },
  "Comprar um jogo junto com os amigos para jogar todos faz o quê?": {
    enunciado: "Três amigos compram um jogo juntos. O custo de cada um faz o quê?",
    alternativas: ["Fica menor", "Fica maior", "Fica igual"],
    motivos: ["clausulas", "opcoes"],
  },
  "Um combo nem sempre é mais barato. Como descobrir?": {
    enunciado: "Qual conta mostra se o pacote grande custa menos?",
    alternativas: ["Preço dividido pelo peso", "Preço mais o peso", "Preço vezes o peso"],
    motivos: ["implicito"],
  },
  "À vista sai R$ 90. Ou 3 vezes de R$ 35. Qual é o total parcelado?": {
    enunciado: "À vista custa R$ 90. Parcelado são 3 vezes de R$ 35. Qual é o total?",
    motivos: ["clausulas"],
  },
  "Pagar 3 vezes de R$ 35 ou R$ 90 à vista. O que é melhor?": {
    enunciado: "Pagar 3 vezes de R$ 35 ou R$ 90 à vista. Qual custa menos?",
    alternativas: ["R$ 90 à vista", "3 vezes de R$ 35", "Custam igual"],
    motivos: ["avaliativo"],
  },
  "Por que o cartão de crédito não é dinheiro seu?": {
    enunciado: "O dinheiro gasto no cartão de crédito é de quem?",
    alternativas: ["Do banco, emprestado", "Seu, já guardado", "Da loja, de presente"],
    motivos: ["retorico"],
  },
  "A conta que chega com tudo que foi gasto no cartão se chama...": {
    enunciado: "Qual é o nome do papel com tudo que foi gasto no cartão?",
    alternativas: ["Fatura", "Extrato", "Recibo"],
    motivos: ["clausulas", "opcoes"],
  },
  "Qual jeito de pagar ajuda mais a perceber quanto você já gastou?": {
    enunciado: "Com qual forma de pagar você vê o dinheiro diminuir?",
    alternativas: ["Dinheiro em papel", "Cartão de crédito", "Pagamento por Pix"],
    motivos: ["implicito"],
  },
  "Comprar algo e nunca usar é sinal de quê?": {
    enunciado: "Você comprou uma coisa e nunca usou. O que isso mostra?",
    motivos: ["figurado"],
  },
  "Por que a propaganda mostra crianças felizes com o brinquedo?": {
    enunciado: "A propaganda mostra crianças felizes para causar o quê?",
    alternativas: ["Vontade de ter igual", "Vontade de economizar", "Vontade de estudar"],
    motivos: ["implicito"],
  },
  "Um youtuber diz que um produto é ótimo. O que vale lembrar?": {
    enunciado: "Um youtuber elogia um produto. Ele pode ter recebido o quê?",
    alternativas: ["Dinheiro para falar bem", "Nada, ele só gostou", "Um pedido dos pais"],
    motivos: ["avaliativo", "implicito"],
  },
  "Estudar e aprender coisas novas ajuda a ganhar mais no futuro?": {
    enunciado: "Estudar e aprender coisas novas muda o quê no trabalho?",
    alternativas: ["Abre mais escolhas", "Fecha as escolhas", "Não muda nada"],
    motivos: ["retorico"],
  },
  "O vendedor devolveu troco a mais por engano. O que fazer?": {
    // R4: "o que fazer?" pontuava uma conduta. Aqui o fato é de quem é o troco.
    enunciado: "O vendedor deu troco a mais por engano. Esse dinheiro é de quem?",
    alternativas: ["Da loja", "Seu", "De ninguém"],
    explicacao: "O troco a mais continua sendo da loja. Avisar e devolver é o certo.",
    motivos: ["hipotetico"],
  },
  "Antes de chegar ao mercado, o alimento passa por...": {
    enunciado: "Por quais etapas o alimento passa antes de chegar ao mercado?",
    alternativas: ["Plantio e transporte", "Apenas a loja", "Apenas a fábrica"],
    motivos: ["clausulas", "opcoes"],
  },
  "Ir ao mercado com uma lista pronta ajuda em quê?": {
    enunciado: "Ir ao mercado com uma lista evita comprar o quê?",
    alternativas: ["O que não está na lista", "O que está na lista", "A comida do mês"],
    motivos: ["implicito"],
  },
  "Por que não é bom ir ao mercado com fome?": {
    enunciado: "Ir ao mercado com fome faz a pessoa comprar quanto?",
    alternativas: ["Mais do que precisa", "Menos do que precisa", "O que está na lista"],
    motivos: ["avaliativo", "retorico"],
  },
  "Luz, água e aluguel são gastos que acontecem...": {
    enunciado: "Luz, água e aluguel são gastos que se repetem quando?",
    alternativas: ["Todo mês", "Uma vez só", "Quando sobra dinheiro"],
    motivos: ["clausulas", "opcoes"],
  },
  "Dois cadernos iguais, o de marca famosa custa o dobro. Vale a pena?": {
    // R1 + R3: "vale a pena" é idiomático E avaliativo, e a resposta certa do
    // padrão ("depende do que muda") não é determinada. A variante pergunta o
    // que CONFERIR, que tem uma resposta só.
    enunciado: "Dois cadernos iguais. Um de marca custa o dobro. O que conferir?",
    alternativas: ["Se a qualidade muda", "Se a marca é famosa", "Se a loja é grande"],
    explicacao: "Às vezes a marca entrega mais qualidade, às vezes só o nome.",
    motivos: ["figurado", "avaliativo", "clausulas"],
  },
  "Internet para estudar é necessidade ou desejo?": {
    enunciado: "Uma criança usa a internet para estudar. Para ela, isso é o quê?",
    alternativas: ["Necessidade", "Desejo", "Nenhum dos dois"],
    explicacao: "Depende do uso. A mesma coisa pode ser necessidade para um e desejo para outro.",
    motivos: ["implicito", "opcoes"],
  },
  "O que quer dizer que o dinheiro guardado no banco rende?": {
    enunciado: "Dinheiro guardado no banco rende. Isso significa o quê?",
    motivos: ["clausulas"],
  },
  "Juros a favor de quem poupa quer dizer o quê?": {
    enunciado: "Quem deixa dinheiro guardado recebe juros. Isso é o quê?",
    alternativas: ["Ganho por ter guardado", "Custo por ter guardado", "Perda do valor"],
    motivos: ["clausulas", "figurado"],
  },
  "No segundo ano, o dinheiro guardado rende sobre o quê?": {
    // R6: a pergunta é sorteada e chega sozinha - "no segundo ano" de quê?
    enunciado: "No segundo ano de poupança, o rendimento vem de qual valor?",
    alternativas: ["Do valor com o que rendeu", "Só do valor do começo", "De nenhum valor"],
    motivos: ["implicito"],
  },
  "O que é a caderneta de poupança?": {
    enunciado: "O que é a caderneta de poupança?",
    alternativas: ["Uma conta que rende", "Um caderno de escrever", "Um cartão do banco"],
    motivos: ["opcoes"],
  },
  "Começar a guardar mais cedo faz diferença no total?": {
    enunciado: "Quem começa a guardar mais cedo junta mais ou menos?",
    alternativas: ["Mais", "Menos", "A mesma coisa"],
    motivos: ["retorico", "opcoes"],
  },
  "Guardar dinheiro para um imprevisto serve para quê?": {
    enunciado: "Imprevisto é um gasto não planejado. A reserva evita o quê?",
    alternativas: ["Precisar de dívida", "Precisar de poupança", "Precisar de lista"],
    motivos: ["implicito"],
  },
  "Sua meta era R$ 100 e você juntou R$ 70. O que fazer?": {
    enunciado: "Sua meta era R$ 100. Você juntou R$ 70. O que resolve isso?",
    alternativas: ["Dar mais tempo à meta", "Desistir da meta", "Pegar emprestado"],
    motivos: ["hipotetico", "clausulas"],
  },
  "Quando prometem deixar você rico rápido, isso costuma ser o quê?": {
    // R1: "cilada" é gíria figurada.
    enunciado: "Alguém promete deixar você rico rápido. Isso costuma ser o quê?",
    alternativas: ["Um golpe", "Uma boa chance", "Um negócio seguro"],
    motivos: ["figurado", "clausulas"],
  },
  "Mexer o dinheiro de um lugar para outro pode ter custo?": {
    enunciado: "Tirar o dinheiro de uma aplicação pode cobrar o quê?",
    alternativas: ["Uma taxa", "Um juro a seu favor", "Nada nunca"],
    motivos: ["retorico", "implicito"],
  },
  "Poupar é deixar de gastar hoje para...": {
    enunciado: "Quem poupa deixa de gastar hoje para fazer o quê depois?",
    alternativas: ["Gastar em algo maior", "Nunca mais gastar", "Ficar sem dinheiro"],
    motivos: ["clausulas", "opcoes"],
  },
  "Anotar quanto você já guardou ajuda em quê?": {
    enunciado: "Anotar quanto você já guardou mostra o quê?",
    alternativas: ["O seu progresso", "O preço da meta", "O juro do banco"],
    motivos: ["implicito"],
  },
  "Um gráfico que sobe a cada mês mostra o quê na sua poupança?": {
    enunciado: "A sua poupança aumenta a cada mês. Isso mostra o quê?",
    alternativas: ["Guardou mais que tirou", "Tirou mais que guardou", "O preço subiu"],
    motivos: ["figurado"],
  },
  "Entre guardar primeiro e guardar o que sobrar, o que funciona mais?": {
    enunciado: "Guardar no começo do mês ou guardar o que sobrar. Qual junta mais?",
    alternativas: ["Guardar no começo", "Guardar o que sobrar", "Os dois juntam igual"],
    motivos: ["avaliativo", "clausulas"],
  },
  "Dá para ter mais de uma meta de poupança ao mesmo tempo?": {
    enunciado: "Você tem duas metas ao mesmo tempo. O que acontece com elas?",
    alternativas: ["Andam mais devagar", "Andam mais rápido", "Uma delas some"],
    motivos: ["retorico"],
  },
  "Separar uma parte para doar atrapalha a sua meta?": {
    enunciado: "Você planejou doar R$ 5 por mês. Isso atrapalha a sua meta?",
    alternativas: ["Não, já estava no plano", "Sim, atrasa a meta", "Sim, cancela a meta"],
    motivos: ["retorico", "implicito"],
  },
  "Você está quase na meta e vê um doce. O que ajuda a resistir?": {
    enunciado: "Você está quase na meta e vê um doce. O que ajuda a não comprar?",
    motivos: ["implicito"],
  },
  "Guardar o dinheiro da meta longe do dinheiro do dia a dia ajuda?": {
    enunciado: "Separar o dinheiro da meta do dinheiro de gastar evita o quê?",
    alternativas: ["Gastar sem perceber", "Guardar sem perceber", "Render sem perceber"],
    motivos: ["retorico"],
  },
  "Juros são o quê, quando você pega dinheiro emprestado?": {
    enunciado: "Você pega dinheiro emprestado. Os juros são o quê?",
    alternativas: ["O custo de usar o valor", "Um desconto no valor", "Um presente do banco"],
    motivos: ["clausulas"],
  },
  "Quanto mais tempo você demora a pagar uma dívida, ela...": {
    enunciado: "Você demora mais para pagar uma dívida. Ela fica como?",
    alternativas: ["Maior", "Menor", "Igual"],
    motivos: ["clausulas", "opcoes"],
  },
  "Parcelar sem juros e parcelar com juros é a mesma coisa?": {
    enunciado: "Parcelar com juros custa mais ou menos que sem juros?",
    alternativas: ["Mais", "Menos", "O mesmo"],
    motivos: ["retorico", "opcoes"],
  },
  "Comprar parcelado compromete o seu dinheiro de quais meses?": {
    enunciado: "Comprar parcelado usa o dinheiro de quais meses?",
    motivos: ["figurado"],
  },
  "Por que o banco não empresta dinheiro para qualquer pessoa?": {
    enunciado: "O banco empresta dinheiro para qual tipo de pessoa?",
    alternativas: ["Quem costuma pagar", "Quem pede primeiro", "Quem tem cartão"],
    motivos: ["retorico"],
  },
  "Você emprestou seu videogame e ficou sem ele uma semana. Isso foi...": {
    enunciado: "Você emprestou o videogame e ficou sem ele uma semana. Isso é o quê?",
    alternativas: ["O custo de emprestar", "O ganho de emprestar", "O juro de emprestar"],
    motivos: ["clausulas", "opcoes"],
  },
  "Qual é o benefício de pegar algo emprestado?": {
    enunciado: "Pegar um objeto emprestado permite fazer o quê?",
    alternativas: ["Usar sem comprar", "Ter o objeto sempre", "Vender o objeto"],
    motivos: ["implicito", "opcoes"],
  },
  "Pegar dinheiro emprestado faz mais sentido para o quê?": {
    enunciado: "Em qual situação pegar dinheiro emprestado é necessário?",
    alternativas: ["Numa emergência", "Para comprar doce", "Para seguir a moda"],
    motivos: ["avaliativo"],
  },
  "Dois lugares emprestam o mesmo valor com juros diferentes. Qual escolher?": {
    enunciado: "Dois bancos emprestam o mesmo valor. Qual cobra menos no fim?",
    alternativas: ["O de juros menores", "O mais perto de casa", "O que atende rápido"],
    motivos: ["hipotetico"],
  },
  "O que acontece com quem deixa de pagar o que deve?": {
    // R1: "nome sujo" é a metáfora mais comum do crédito no Brasil, e estava
    // na alternativa CERTA. Quem lê ao pé da letra procura sujeira num nome.
    enunciado: "Uma pessoa deixou de pagar o que devia. O que acontece com ela?",
    alternativas: ["Entra na lista de devedores", "Nada muda para ela", "Tem a dívida perdoada"],
    explicacao: "O nome entra numa lista de devedores e fica difícil conseguir crédito.",
    motivos: ["figurado"],
  },
  "Seu amigo não devolveu o dinheiro. O que é melhor fazer?": {
    enunciado: "Seu amigo não devolveu o dinheiro. O que resolve a situação?",
    alternativas: ["Combinar um novo prazo", "Contar para todo mundo", "Nunca mais falar"],
    motivos: ["avaliativo", "hipotetico"],
  },
  "O que o crédito faz com o seu dinheiro?": {
    enunciado: "O crédito deixa você usar hoje o dinheiro de quando?",
    alternativas: ["De depois", "De antes", "De nenhum mês"],
    motivos: ["implicito"],
  },

  // ===========================================================================
  // 10 a 13 anos
  // ===========================================================================
  "Se as despesas passam as receitas, o mês fecha...": {
    // R1: "no vermelho" e "no azul" estavam nas DUAS alternativas principais.
    // São metáforas contábeis; nenhuma delas diz o que de fato aconteceu.
    enunciado: "As despesas passaram as receitas. O que a família tem agora?",
    alternativas: ["Uma dívida", "Um lucro", "Uma sobra"],
    explicacao: "Gastar mais do que entra cria dívida. A dívida de um mês pesa no seguinte.",
    motivos: ["figurado", "clausulas"],
  },
  "Por que é difícil seguir um orçamento?": {
    enunciado: "O que mais atrapalha quem tenta seguir um orçamento?",
    alternativas: ["A vontade do momento", "A dificuldade da conta", "A mudança dos preços"],
    motivos: ["figurado"],
  },
  "O que mais ajuda a resistir a uma compra por impulso?": {
    enunciado: "Qual atitude desfaz a maioria das compras por impulso?",
    alternativas: ["Esperar um dia", "Comprar e ver depois", "Perguntar ao vendedor"],
    motivos: ["avaliativo"],
  },
  "Você viu no extrato uma compra que não fez. O que fazer?": {
    enunciado: "No extrato há uma compra que você não fez. Quem avisar?",
    alternativas: ["O banco, na hora", "A loja, depois", "Ninguém"],
    motivos: ["hipotetico"],
  },
  "À vista com 10% ou em 10 vezes sem juros. A escolha depende de quê?": {
    enunciado: "À vista com 10% ou 10 vezes sem juros. Depende de quê?",
    alternativas: ["De ter o dinheiro agora", "Do tamanho da loja", "Da marca do produto"],
    motivos: ["clausulas", "opcoes"],
  },
  "Antes de uma compra grande, o que vale definir primeiro?": {
    enunciado: "Antes de uma compra grande, o que deve ser definido antes?",
    motivos: ["avaliativo"],
  },
  "Qual é a diferença entre cartão de débito e cartão de crédito?": {
    enunciado: "Qual é a diferença entre cartão de débito e de crédito?",
    alternativas: ["O débito sai na hora", "O débito cobra juros", "Os dois são iguais"],
    motivos: ["opcoes"],
  },
  "Usar o crédito como se fosse dinheiro seu leva a quê?": {
    enunciado: "Quem trata o limite do cartão como salário acaba fazendo o quê?",
    alternativas: ["Gastando mais que tem", "Economizando mais", "Rendendo mais juros"],
    motivos: ["figurado"],
  },
  "Pagar só o valor mínimo da fatura do cartão faz o quê?": {
    enunciado: "Você paga só o mínimo da fatura. O resto do valor vira o quê?",
    alternativas: ["Uma dívida cara", "Um crédito a seu favor", "Nada, está pago"],
    motivos: ["implicito"],
  },
  "O crédito rotativo do cartão é conhecido por quê?": {
    enunciado: "O crédito rotativo do cartão cobra juros de que tamanho?",
    alternativas: ["Muito altos", "Muito baixos", "Nenhum juro"],
    motivos: ["implicito", "opcoes"],
  },
  "Comprar pela internet e se arrepender em 7 dias dá direito a quê?": {
    enunciado: "Você comprou pela internet. Em 7 dias tem direito a quê?",
    alternativas: ["Desistir e ser reembolsado", "Nada, a compra é final", "Só trocar por outro"],
    motivos: ["clausulas"],
  },
  "Uma mensagem pede a sua senha dizendo ser do banco. O que fazer?": {
    enunciado: "Uma mensagem diz ser do banco e pede a sua senha. Ela é o quê?",
    alternativas: ["Uma tentativa de golpe", "Um aviso do banco", "Um pedido do governo"],
    explicacao: "Banco nunca pede senha por mensagem. Senha não se divide nem com amigo.",
    motivos: ["hipotetico", "clausulas"],
  },
  "Um anúncio vende um celular caro pela metade do preço. Isso é...": {
    enunciado: "Um anúncio vende um celular caro pela metade. Isso é o quê?",
    alternativas: ["Sinal de golpe", "Uma boa oportunidade", "Normal na internet"],
    motivos: ["clausulas", "opcoes"],
  },
  "Quando os preços sobem no geral, o seu dinheiro...": {
    enunciado: "Os preços sobem no geral. O seu dinheiro compra quanto?",
    alternativas: ["Menos coisas", "Mais coisas", "As mesmas coisas"],
    motivos: ["clausulas", "opcoes"],
  },
  "Do salário saem descontos antes de o dinheiro chegar na conta?": {
    enunciado: "O que sai do salário antes de o dinheiro chegar na conta?",
    alternativas: ["Impostos e INSS", "Aluguel e luz", "Nenhum valor"],
    motivos: ["retorico", "opcoes"],
  },
  "Aplicações que prometem ganhar mais costumam ter o quê?": {
    enunciado: "Uma aplicação promete ganhar mais. Ela costuma ter o quê?",
    motivos: ["clausulas"],
  },
  "Por que não é bom colocar todo o dinheiro num lugar só?": {
    enunciado: "Todo o dinheiro num lugar só. O que acontece se der errado?",
    alternativas: ["Perde tudo de uma vez", "Perde só uma parte", "Não perde nada"],
    motivos: ["avaliativo", "retorico"],
  },
  "Antes de começar a investir, o que é bom já ter guardado?": {
    enunciado: "Antes de investir, o que deve estar guardado primeiro?",
    motivos: ["avaliativo"],
  },
  "Quanto se costuma guardar numa reserva de emergência?": {
    enunciado: "Quanto se guarda numa reserva de emergência?",
    motivos: ["clausulas"],
  },
  "Juntar para uma viagem daqui a 2 anos é um plano de...": {
    enunciado: "Juntar para uma viagem daqui a 2 anos é de qual prazo?",
    alternativas: ["Médio prazo", "Curto prazo", "Longo prazo"],
    motivos: ["clausulas", "opcoes"],
  },
  "Você não conseguiu juntar o valor da meta. Qual é a melhor saída?": {
    // R1: "saída" aqui não é porta nenhuma.
    enunciado: "Você não juntou o valor da meta. O que mantém o hábito?",
    alternativas: ["Rever prazo ou valor", "Abandonar a meta", "Parcelar no cartão"],
    motivos: ["figurado", "avaliativo"],
  },
  "Por que começar a poupar cedo rende tanto?": {
    enunciado: "Começar a poupar cedo rende mais por qual motivo?",
    alternativas: ["Os juros rendem sobre juros", "O preço das coisas cai", "O banco cobra menos"],
    motivos: ["implicito", "opcoes"],
  },
  "Deixar dinheiro parado em casa durante anos faz o quê?": {
    enunciado: "Dinheiro guardado em casa por anos perde ou ganha valor?",
    alternativas: ["Perde valor", "Ganha valor", "Fica igual"],
    motivos: ["implicito", "opcoes"],
  },
  "Investir sem saber para quê costuma dar no quê?": {
    enunciado: "Quem investe sem ter um objetivo costuma fazer o quê?",
    motivos: ["figurado", "clausulas"],
  },
  "Uma taxa alta de administração faz o quê com o seu rendimento?": {
    enunciado: "Uma taxa alta de administração muda o rendimento como?",
    alternativas: ["Diminui o que sobra", "Aumenta o ganho", "Não muda nada"],
    motivos: ["clausulas"],
  },
  "Poupar no automático todo mês ajuda porque...": {
    enunciado: "Poupar no automático todo mês ajuda por qual motivo?",
    alternativas: ["Guarda antes de gastar", "Rende mais que o normal", "Evita pagar taxa"],
    explicacao: "O valor sai automático e não disputa com a vontade do momento.",
    motivos: ["clausulas", "figurado"],
  },
  "Antes de escolher onde guardar, o que vale comparar?": {
    enunciado: "Antes de escolher onde guardar, o que deve ser comparado?",
    motivos: ["avaliativo"],
  },
  "Revisar o plano de poupança de vez em quando serve para quê?": {
    enunciado: "Revisar o plano de poupança todo ano serve para quê?",
    motivos: ["implicito"],
  },
  "Comprar parcelado é parecido com o quê?": {
    // R1: a pergunta pedia uma analogia, que é inferência de semelhança.
    enunciado: "Comprar parcelado usa dinheiro de qual origem?",
    alternativas: ["De um empréstimo", "De um desconto", "De uma poupança"],
    motivos: ["figurado"],
  },
  "O que é entrar no rotativo do cartão?": {
    enunciado: "O que é o rotativo do cartão?",
    alternativas: ["A fatura que não foi paga", "Um cartão novo do banco", "Um aumento do limite"],
    motivos: ["figurado"],
  },
  "O que fazer quando a dívida do cartão saiu do controle?": {
    enunciado: "A dívida do cartão ficou grande demais. O que reduz o custo?",
    alternativas: ["Trocar por juro menor", "Pagar o mínimo todo mês", "Esperar a dívida sumir"],
    motivos: ["figurado", "hipotetico"],
  },
  "Pagar a fatura do cartão em dia e por inteiro custa juros?": {
    enunciado: "Você paga a fatura em dia e por inteiro. Quanto custa de juros?",
    alternativas: ["Nada", "Juros do mês todo", "Juros do primeiro mês"],
    motivos: ["retorico"],
  },
  "Entre dois empréstimos, qual deles é o mais barato?": {
    enunciado: "Entre dois empréstimos, qual custa menos no total?",
    motivos: ["implicito"],
  },
  "Um empréstimo com parcela pequena e prazo longo custa...": {
    enunciado: "Um empréstimo com parcela pequena e prazo longo custa quanto?",
    alternativas: ["Mais no total", "Menos no total", "O mesmo no total"],
    motivos: ["clausulas", "opcoes"],
  },
  "Para que serve o cheque especial?": {
    // R1: "cobrir a conta no vermelho" acumulava duas metáforas na alternativa
    // certa. O nome do produto continua sendo metáfora, mas aí é o mundo real.
    enunciado: "Para que serve o cheque especial?",
    alternativas: ["Gastar além do que se tem", "Guardar dinheiro no banco", "Receber o salário antes"],
    explicacao: "É um dos créditos mais caros que existem. Usar sem perceber vira dívida.",
    motivos: ["figurado"],
  },
  "Usar o cheque especial todo mês é sinal de quê?": {
    enunciado: "Usar o cheque especial todo mês mostra o quê?",
    alternativas: ["Que falta dinheiro no mês", "Que sobra dinheiro no mês", "Que o banco confia"],
    motivos: ["figurado"],
  },
  "Antes de parcelar uma compra, qual é a pergunta mais importante?": {
    enunciado: "Antes de parcelar uma compra, o que precisa ser conferido?",
    alternativas: ["Se dá para pagar a parcela", "Se a loja fica perto", "Se o produto é novo"],
    motivos: ["figurado", "opcoes"],
  },
  "Você já tem 3 parcelamentos ativos. Assumir mais um é...": {
    enunciado: "Você já tem 3 parcelamentos. Assumir mais um é o quê?",
    alternativas: ["Arriscado", "Indiferente", "Recomendado"],
    explicacao: "Parcelas somadas comprometem meses inteiros. Um imprevisto aí gera atraso.",
    motivos: ["clausulas", "figurado"],
  },
  "O limite do cartão de crédito é dinheiro seu?": {
    enunciado: "O limite do cartão de crédito pertence a quem?",
    alternativas: ["Ao banco", "A você", "À loja"],
    motivos: ["retorico"],
  },
  "Pagar uma dívida antes do prazo pode dar o quê?": {
    enunciado: "Pagar uma dívida antes do prazo dá direito a quê?",
    alternativas: ["Desconto nos juros", "Multa por antecipar", "Aumento da dívida"],
    motivos: ["implicito"],
  },
  "O que acontece com o nome de quem paga tudo em dia?": {
    // R1: "o nome" por "o histórico de crédito" é metonímia.
    enunciado: "Quem paga todas as contas em dia consegue o quê?",
    alternativas: ["Crédito mais barato", "Crédito mais caro", "Nenhum crédito"],
    motivos: ["figurado"],
  },

  // ===========================================================================
  // Perguntas legadas
  //
  // Já estouram o orçamento de tela no padrão (dívida conhecida, ver
  // quiz-legado.ts). As variantes foram escritas DENTRO do orçamento sempre
  // que deu, então em vários casos a versão TEA cabe melhor que a original.
  // ===========================================================================
  "O que é mesada?": {
    enunciado: "O que é mesada?",
    alternativas: ["Dinheiro que você administra", "Uma refeição na mesa", "Um jogo de tabuleiro"],
    motivos: ["opcoes"],
  },
  "Se você quer comprar um brinquedo de R$ 50 e já tem R$ 30, quanto falta?": {
    enunciado: "Um brinquedo custa R$ 50. Você tem R$ 30. Quanto falta?",
    motivos: ["clausulas"],
  },
  "O que é mais importante fazer antes de gastar dinheiro?": {
    enunciado: "O que deve ser feito antes de gastar dinheiro?",
    motivos: ["avaliativo"],
  },
  "Qual destes é necessidade, e não desejo?": {
    enunciado: "Necessidade é o que não dá para viver sem. Qual destes é?",
    motivos: ["clausulas", "retorico"],
  },
  "O que acontece se você gastar mais dinheiro do que tem?": {
    enunciado: "Você gastou mais dinheiro do que tem. O que acontece?",
    motivos: ["clausulas"],
  },
  "Para que serve um banco?": {
    enunciado: "Para que serve um banco?",
    alternativas: ["Guardar seu dinheiro", "Vender brinquedos", "Fabricar o dinheiro"],
    motivos: ["opcoes"],
  },
  "Doar parte do seu dinheiro para ajudar outras pessoas é...": {
    // R3: a resposta certa era um juízo de valor ("uma atitude generosa"), e
    // juízo de valor não se verifica. A variante pergunta um fato.
    enunciado: "Você doa parte do seu dinheiro. Quem recebe esse valor?",
    alternativas: ["Quem precisa de ajuda", "Você mesmo depois", "O banco"],
    explicacao: "Doar é escolher mandar parte do seu dinheiro para quem precisa.",
    motivos: ["clausulas", "avaliativo"],
  },
  "O que é mais sábio fazer com o dinheiro de um trabalho ou tarefa feita?": {
    enunciado: "Você recebeu por uma tarefa. Qual opção guarda uma parte?",
    // Legada: `correta` é 1, não 0. A ordem aqui copia a do padrão.
    alternativas: ["Gastar tudo hoje", "Guardar parte do valor", "Esconder o dinheiro"],
    motivos: ["avaliativo"],
  },
  "Por que é bom comparar preços antes de comprar algo?": {
    enunciado: "Comparar preços antes de comprar evita o quê?",
    alternativas: ["Pagar caro demais", "Demorar na loja", "Achar o mesmo preço"],
    motivos: ["avaliativo"],
  },
  "O que significa 'poupar' dinheiro?": {
    enunciado: "O que significa poupar dinheiro?",
    motivos: ["clausulas"],
  },
  "Se você ganha R$ 10 e gasta R$ 4, quanto sobra?": {
    enunciado: "Você ganha R$ 10. Você gasta R$ 4. Quanto sobra?",
    motivos: ["clausulas"],
  },
  "O que é uma meta financeira?": {
    enunciado: "O que é uma meta financeira?",
    alternativas: ["Um objetivo de economia", "Um tipo de conta", "Um prazo do banco"],
    motivos: ["opcoes"],
  },
  "É uma boa ideia gastar toda a mesada no primeiro dia?": {
    enunciado: "Você gasta toda a mesada no primeiro dia. O que acontece?",
    // Legada: `correta` é 1, não 0. A ordem aqui copia a do padrão.
    alternativas: ["Sobra dinheiro", "Fica sem dinheiro", "O valor dobra"],
    motivos: ["avaliativo", "retorico"],
  },
};
