#include "ui/TelaQuiz.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"
#include <Arduino.h>
#include <esp_random.h>

struct AlvoAlt { TelaQuiz* tela; int indice; };
static AlvoAlt s_alvos[6];

static void aoTocarAlternativa(lv_event_t* e) {
  AlvoAlt* a = (AlvoAlt*)lv_event_get_user_data(e);
  a->tela->responder(a->indice);
}

void TelaQuiz::construir(lv_obj_t* raiz) {
  // Título VAZIO de propósito: o Widgets::cabecalho desenha o seu rótulo em
  // (56,19), exatamente onde o indicador de progresso fica. Passar "Quiz" aqui
  // punha duas etiquetas no mesmo pixel e uma saía por cima da outra.
  // Agora a posição tem um dono só - este rótulo -, que mostra o progresso
  // quando há pergunta e a palavra "Quiz" quando não há.
  Widgets::cabecalho(raiz, "");

  cabecalho_ = Widgets::texto(raiz, "Quiz", Tema::fSecundario(), Tema::ambarEscuro());
  lv_obj_align(cabecalho_, LV_ALIGN_TOP_LEFT, 56, 19);

  recompensa_ = Widgets::pilula(raiz, "", Tema::verdeClaro(), Tema::verde(),
                                Tema::fSecundario());
  lv_obj_align(recompensa_, LV_ALIGN_TOP_RIGHT, -14, 14);
  lv_obj_add_flag(recompensa_, LV_OBJ_FLAG_HIDDEN);

  // Container SEM rolagem e com posições fixas.
  //
  // Antes isto era um flex rolável de 184 px de altura. Só que três
  // alternativas de 50 px mais os espaçamentos já ocupavam 174, sobrando 10 px
  // para um enunciado que precisa de 20 na melhor das hipóteses: as 215
  // perguntas do catálogo, TODAS, exigiam rolagem. No touch resistivo isso
  // significa a criança arrastando o dedo para ler e respondendo sem querer.
  //
  // Agora o orçamento é medido (ver prisma/dados/tela.ts no back-end, que
  // valida o texto em pixel contra estas mesmas fontes) e cada peça tem lugar
  // fixo. Nada rola porque nada precisa rolar.
  conteudo_ = lv_obj_create(raiz);
  lv_obj_set_size(conteudo_, 320, 240);
  lv_obj_align(conteudo_, LV_ALIGN_TOP_LEFT, 0, 0);
  lv_obj_set_style_bg_opa(conteudo_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(conteudo_, 0, 0);
  lv_obj_set_style_pad_all(conteudo_, 0, 0);
  // NAO CLICAVEL: este container cobre a tela inteira (320x240, em 0,0) e é
  // criado DEPOIS do cabeçalho, então fica por cima do botão voltar. No LVGL 8
  // o lv_obj_create já nasce com LV_OBJ_FLAG_CLICKABLE, e o container engolia
  // o toque - o botão de voltar simplesmente não respondia. Sem a marca de
  // clicável, o teste de acerto do LVGL atravessa e encontra o botão embaixo.
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_CLICKABLE);

  // Voltando do ensinamento a pergunta JÁ está em mãos: refazer a busca
  // sortearia outra e jogaria fora o texto que a criança acabou de ler.
  if (preservarEstado_) {
    preservarEstado_ = false;
    if (carregado_) montar();
  } else {
    carregado_ = false;
    ensinamentoMostrado_ = false;
  }
}

void TelaQuiz::atualizar() {
  if (carregado_) return;
  carregado_ = true;
  carregar();
  montar();

  // Distingue as DUAS razões possíveis para a criança cair direto na pergunta:
  // o back-end não mandou ensinamento (habilidade sem texto, ou já lido hoje)
  // ou o firmware decidiu não mostrar. Sem isto, as duas são indistinguíveis
  // na tela, e o diagnóstico vira adivinhação.
  if (temPergunta_) {
    Serial.printf("[quiz] pergunta #%ld | ensinamento: %s | ja mostrado: %s\n",
                  pergunta_.id,
                  pergunta_.temEnsinamento()
                      ? pergunta_.ensinamentoTitulo.c_str()
                      : "NENHUM (back-end nao enviou)",
                  ensinamentoMostrado_ ? "SIM" : "nao");
  }

  // Ensinamento antes da pergunta. A pergunta já está montada por baixo: ao
  // voltar do ensinamento a tela aparece pronta, sem nova chamada de rede.
  // Vem vazio quando a habilidade ainda não tem texto escrito ou quando a
  // criança já leu este hoje - quem decide isso é o back-end.
  if (temPergunta_ && pergunta_.temEnsinamento() && !ensinamentoMostrado_ &&
      ensinamento_ != nullptr) {
    ensinamentoMostrado_ = true;
    preservarEstado_ = true;
    ensinamento_->definirConteudo(pergunta_);
    Navegador::ir(ensinamento_);
  }
}

void TelaQuiz::carregar() {
  ApiStatus st = Rede::executar("quiz", [&]{ return DeviceApi::getQuizProxima(pergunta_); });
  Sessao::tratarStatus(st);
  temPergunta_ = (st == ApiStatus::Ok);
  if (temPergunta_) return;

  // 403 e 404 não são falha de rede: são respostas de negócio e merecem
  // mensagens diferentes, senão a criança acha que o cofrinho quebrou.
  switch (st) {
    case ApiStatus::Bloqueado:
      motivo_ = "O quiz está desligado agora.";
      break;
    case ApiStatus::LimiteAtingido:
      // Cota diária definida pelo responsável. Não é falha nem castigo — a
      // mensagem precisa dizer que há um amanhã.
      motivo_ = "Você já respondeu suas perguntas de hoje. Volte amanhã!";
      break;
    case ApiStatus::SemConteudo:
      motivo_ = "Sem perguntas novas por enquanto.";
      break;
    default:
      motivo_ = "Não consegui buscar a pergunta.";
      break;
  }
}

void TelaQuiz::montar() {
  lv_obj_clean(conteudo_);

  if (!temPergunta_) {
    lv_label_set_text(cabecalho_, "Quiz");
    lv_obj_t* msg = Widgets::texto(conteudo_, motivo_.c_str(),
                                   Tema::fCorpo(), Tema::tintaSuave());
    lv_obj_set_width(msg, 292);
    lv_label_set_long_mode(msg, LV_LABEL_LONG_WRAP);
    lv_obj_align(msg, LV_ALIGN_TOP_LEFT, 14, 72);
    return;
  }

  // O design escreve "Pergunta 1 de 3". Aqui a pergunta é SORTEADA, não
  // sequencial, então numerá-la sugeriria uma ordem que não existe:
  // `respondidas`/`total` são progresso no catálogo. A palavra "respondidas"
  // fica para impedir essa leitura errada; o "X de Y" por extenso não cabe -
  // com o catálogo em 215, "215 de 215 respondidas" invade a pílula de valor.
  lv_label_set_text(cabecalho_,
      (String(pergunta_.respondidas) + "/" + pergunta_.total + " respondidas").c_str());

  lv_label_set_text(recompensa_,
      (String("Vale ") + Formato::reais(pergunta_.recompensaCentavos)).c_str());
  lv_obj_clear_flag(recompensa_, LV_OBJ_FLAG_HIDDEN);
  lv_obj_align(recompensa_, LV_ALIGN_TOP_RIGHT, -14, 14);

  // --- Geometria medida (espelha TELA.PERGUNTA em prisma/dados/tela.ts) -----
  // enunciado: 2 linhas de fonte 15 = 40 px, a partir de y=42
  // alternativas: 3 caixas de 44 px com 6 px entre elas, de y=88 a y=232
  // O validador do catálogo garante que nenhum texto passa desses limites.
  const int MARGEM = 14;
  const int Y_ENUNCIADO = 42;
  const int Y_PRIMEIRA = 88;
  const int ALTURA_ALT = 44;
  const int ESPACO = 6;

  lv_obj_t* enunciado = Widgets::texto(conteudo_, pergunta_.enunciado.c_str(),
                                       Tema::fCorpo(), Tema::tinta());
  lv_obj_set_width(enunciado, 292);
  lv_label_set_long_mode(enunciado, LV_LABEL_LONG_WRAP);
  lv_obj_align(enunciado, LV_ALIGN_TOP_LEFT, MARGEM, Y_ENUNCIADO);

  for (int i = 0; i < pergunta_.numAlternativas; i++) {
    s_alvos[i].tela = this;
    s_alvos[i].indice = i;

    lv_obj_t* op = lv_obj_create(conteudo_);
    // Altura FIXA, não LV_SIZE_CONTENT. Com altura por conteúdo, o rótulo
    // interno é posicionado por lv_obj_align e NÃO faz a caixa crescer: texto
    // de duas linhas transbordava por cima da alternativa seguinte. Como o
    // catálogo garante uma linha, a altura fixa resolve na origem.
    lv_obj_set_size(op, 292, ALTURA_ALT);
    lv_obj_align(op, LV_ALIGN_TOP_LEFT, MARGEM,
                 Y_PRIMEIRA + i * (ALTURA_ALT + ESPACO));
    lv_obj_set_style_bg_color(op, Tema::superficie(), 0);
    lv_obj_set_style_radius(op, 14, 0);
    lv_obj_set_style_border_width(op, 0, 0);
    lv_obj_set_style_pad_all(op, 8, 0);
    lv_obj_clear_flag(op, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_add_flag(op, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_add_event_cb(op, aoTocarAlternativa, LV_EVENT_CLICKED, &s_alvos[i]);

    // Marcador A/B/C, como no design.
    lv_obj_t* marca = lv_obj_create(op);
    lv_obj_set_size(marca, 28, 28);
    lv_obj_align(marca, LV_ALIGN_LEFT_MID, 0, 0);
    lv_obj_set_style_bg_color(marca, Tema::tileIcone(), 0);
    lv_obj_set_style_radius(marca, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_border_width(marca, 0, 0);
    lv_obj_set_style_pad_all(marca, 0, 0);
    lv_obj_clear_flag(marca, LV_OBJ_FLAG_CLICKABLE);
    char letra[2] = { (char)('A' + i), '\0' };
    lv_obj_t* lm = Widgets::texto(marca, letra, Tema::fCorpo(), Tema::azul());
    lv_obj_center(lm);

    lv_obj_t* txt = Widgets::texto(op, pergunta_.alternativas[i].c_str(),
                                   Tema::fCorpo(), Tema::tinta());
    lv_obj_set_width(txt, 228);
    lv_label_set_long_mode(txt, LV_LABEL_LONG_WRAP);
    lv_obj_align(txt, LV_ALIGN_LEFT_MID, 36, 0);
  }
}

void TelaQuiz::responder(int indice) {
  if (!temPergunta_ || indice < 0 || indice >= pergunta_.numAlternativas) return;

  // REGRA DE OURO (Seção 4 do guia): a chave nasce UMA vez por tentativa e
  // seria REUSADA num reenvio. Gerar outra pra "tentar de novo" anularia a
  // proteção anti-farm.
  String idem = "esp32-" + String(pergunta_.id) + "-" + String(esp_random(), HEX);

  QuizResultado res;
  ApiStatus st = Rede::executar("responder",
      [&]{ return DeviceApi::responderQuiz(pergunta_.id, indice, idem, res); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) {
    Serial.println("[quiz] falhou ao responder; a pergunta continua na tela");
    return;
  }

  if (resultado_) {
    resultado_->definirResultado(res, pergunta_.recompensaCentavos);
    Navegador::ir(resultado_);
  }
}
