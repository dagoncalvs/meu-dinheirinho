#include "ui/TelaMetas.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"

struct AlvoPontoMeta { TelaMetas* tela; int indice; };
static AlvoPontoMeta s_pontos[TelaMetas::MAX];

static void aoTocarPonto(lv_event_t* e) {
  AlvoPontoMeta* a = (AlvoPontoMeta*)lv_event_get_user_data(e);
  a->tela->irPara(a->indice);
}
static void aoArrastar(lv_event_t* e) {
  TelaMetas* self = (TelaMetas*)lv_event_get_user_data(e);
  lv_dir_t d = lv_indev_get_gesture_dir(lv_indev_get_act());
  if (d == LV_DIR_LEFT)  self->irPara(+1000);
  if (d == LV_DIR_RIGHT) self->irPara(-1000);
}
static void aoTocarConquista(lv_event_t* e) {
  ((TelaMetas*)lv_event_get_user_data(e))->abrirConquista();
}
static void aoTocarFalta(lv_event_t* e) {
  ((TelaMetas*)lv_event_get_user_data(e))->tocarFalta();
}
static void aoTocarSonho(lv_event_t* e) {
  ((TelaMetas*)lv_event_get_user_data(e))->tocarSonho();
}
static void aoFecharMensagem(lv_event_t* e) {
  ((TelaMetas*)lv_event_get_user_data(e))->fecharMensagem();
}
// Separado do de cima só para o serial distinguir o botão do fundo. Quando o X
// não respondia, era impossível saber se o toque não chegava nele ou se ele
// chegava e não fechava - com dois rótulos, o log responde sozinho.
static void aoFecharBotao(lv_event_t* e) {
  Serial.println("[metas] toque no X");
  ((TelaMetas*)lv_event_get_user_data(e))->fecharMensagem();
}

// -----------------------------------------------------------------------------
// As frases.
//
// Escritas sob as mesmas regras do catálogo de perguntas: sem linguagem
// figurada, uma ideia por frase e nada fora do Latin-1. Medidas em PIXEL contra
// a fonte do cofrinho antes de entrar aqui - a pior delas ocupa 4 linhas de 20
// px na largura de 244, e o cartão foi dimensionado por esse pior caso.
//
// Elas afirmam o que é verdade e não prometem resultado: "continue" e não "você
// vai conseguir". A meta depende de depósitos que a criança não controla
// sozinha, e o dispositivo não deve prometer o que não pode cumprir.
// -----------------------------------------------------------------------------
static const char* const FRASES_FALTA[] = {
  "Faltar pouco quer dizer que você já andou bastante. Cada moeda guardada deixa a meta mais perto.",
  "Juntar leva tempo. Quem guarda um pouco toda semana chega antes de quem desiste no meio.",
  "O que falta hoje é menos do que faltava ontem. Continue do mesmo jeito.",
  "Ninguém junta tudo de uma vez. Junta um pouco, muitas vezes.",
};
static const char* const FRASES_SONHO[] = {
  "Esta meta é sua. Você escolheu, e é você quem decide quando chegar nela.",
  "Um sonho vira meta quando ganha valor e prazo. O seu já tem os dois.",
  "Guardar para algo que você quer de verdade é mais fácil que guardar por guardar.",
  "Um dia isso vai ser seu. Falta só continuar guardando.",
};
static const uint8_t N_FALTA = sizeof(FRASES_FALTA) / sizeof(FRASES_FALTA[0]);
static const uint8_t N_SONHO = sizeof(FRASES_SONHO) / sizeof(FRASES_SONHO[0]);

void TelaMetas::construir(lv_obj_t* raiz) {
  raiz_ = raiz;
  // Obrigatório, não zelo: o Navegador destrói a raiz anterior INTEIRA, e o
  // modal era filho dela. O ponteiro é membro e sobrevive à destruição.
  modal_ = nullptr;
  Widgets::cabecalho(raiz, "Minha meta");

  pontos_ = lv_obj_create(raiz);
  lv_obj_set_size(pontos_, 90, 12);
  lv_obj_align(pontos_, LV_ALIGN_TOP_RIGHT, -14, 21);
  lv_obj_set_style_bg_opa(pontos_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(pontos_, 0, 0);
  lv_obj_set_style_pad_all(pontos_, 0, 0);
  lv_obj_clear_flag(pontos_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(pontos_, LV_OBJ_FLAG_CLICKABLE);

  conteudo_ = lv_obj_create(raiz);
  lv_obj_set_size(conteudo_, 320, 186);
  lv_obj_align(conteudo_, LV_ALIGN_TOP_LEFT, 0, 54);
  lv_obj_set_style_bg_opa(conteudo_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(conteudo_, 0, 0);
  lv_obj_set_style_pad_all(conteudo_, 0, 0);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_add_event_cb(raiz, aoArrastar, LV_EVENT_GESTURE, this);
  carregado_ = false;
}

void TelaMetas::atualizar() {
  if (!carregado_) {
    carregado_ = true;
    carregar();
    remontar_ = true;
  }
  if (remontar_) {
    remontar_ = false;
    montarConteudo();
    montarPontos();
  }
}

void TelaMetas::carregar() {
  Saldo s;
  ApiStatus st = Rede::executar("saldo", [&]{ return DeviceApi::getSaldo(s); });
  Sessao::tratarStatus(st);
  if (st == ApiStatus::Ok) saldo_ = s.saldoCentavos;

  qtd_ = 0;
  st = Rede::executar("metas", [&]{ return DeviceApi::getMetas(metas_, MAX, qtd_); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) qtd_ = 0;
  if (atual_ >= (int)qtd_) atual_ = 0;
}

void TelaMetas::montarPontos() {
  lv_obj_clean(pontos_);
  if (qtd_ <= 1) return;
  int n = (int)qtd_ > 5 ? 5 : (int)qtd_;
  int x = 90;
  for (int i = n - 1; i >= 0; i--) {
    bool ativo = (i == atual_);
    int w = ativo ? 18 : 6;
    x -= w;
    lv_obj_t* p = lv_obj_create(pontos_);
    lv_obj_set_size(p, w, 6);
    lv_obj_set_pos(p, x, 3);
    lv_obj_set_style_bg_color(p, ativo ? Tema::azul() : Tema::trilho(), 0);
    lv_obj_set_style_radius(p, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_border_width(p, 0, 0);
    lv_obj_set_style_pad_all(p, 0, 0);
    lv_obj_clear_flag(p, LV_OBJ_FLAG_SCROLLABLE);
    s_pontos[i].tela = this;
    s_pontos[i].indice = i;
    lv_obj_add_event_cb(p, aoTocarPonto, LV_EVENT_CLICKED, &s_pontos[i]);
    x -= 6;
  }
}

void TelaMetas::montarConteudo() {
  lv_obj_clean(conteudo_);

  if (qtd_ == 0) {
    lv_obj_t* v = Widgets::texto(conteudo_, "Nenhuma meta ainda",
                                 Tema::fCorpo(), Tema::tintaSuave());
    lv_obj_align(v, LV_ALIGN_TOP_MID, 0, 40);
    return;
  }

  const Meta& m = metas_[atual_];
  // Sem "pote" por meta: o guardado é o saldo único, limitado ao alvo.
  long guardado = saldo_ < m.valorAlvoCentavos ? saldo_ : m.valorAlvoCentavos;
  if (guardado < 0) guardado = 0;

  // O campo `emoji` da API não é exibido: as fontes embarcadas são Latin-1 e
  // desenhariam um retângulo vazio. Precisa de fonte com emoji ou sprites.
  lv_obj_t* ic = Widgets::tileIcone(conteudo_, 66, LV_SYMBOL_GPS, Tema::destaque());
  lv_obj_align(ic, LV_ALIGN_TOP_LEFT, 22, 6);
  // O ícone entra junto como alvo: 66x66 é um alvo confortável para dedo de
  // criança em touch resistivo, e o rótulo do nome sozinho pode ter só uma
  // linha de altura. Os dois abrem a MESMA frase - é um gesto, dois alvos.
  lv_obj_add_flag(ic, LV_OBJ_FLAG_CLICKABLE);
  lv_obj_add_event_cb(ic, aoTocarSonho, LV_EVENT_CLICKED, this);
  lv_obj_set_style_bg_opa(ic, LV_OPA_80, LV_STATE_PRESSED);

  // 40 px: é o que existe entre o nome e a barra de progresso (fixa em y=84),
  // descontando o valor logo abaixo. Cabe uma linha da fonte de título ou duas
  // da fonte de corpo - e "Controle vídeo game" precisava de duas.
  lv_obj_t* nome = Widgets::textoAjustado(conteudo_, m.descricao.c_str(),
                                          196, 40, Tema::tinta());
  lv_obj_align(nome, LV_ALIGN_TOP_LEFT, 104, 8);
  // Rótulo não nasce clicável no LVGL; aqui a gente quer que nasça.
  lv_obj_add_flag(nome, LV_OBJ_FLAG_CLICKABLE);
  lv_obj_add_event_cb(nome, aoTocarSonho, LV_EVENT_CLICKED, this);

  lv_obj_t* val = Widgets::texto(conteudo_, Formato::reais(guardado).c_str(),
                                 Tema::fTitulo(), Tema::azul());
  // Com nome de uma linha na fonte de título isto cai exatamente no y=36 do
  // design; com nome mais alto, desce junto em vez de ficar por baixo.
  lv_obj_update_layout(conteudo_);
  lv_obj_align_to(val, nome, LV_ALIGN_OUT_BOTTOM_LEFT, 0, 0);

  lv_obj_t* alvo = Widgets::texto(conteudo_,
      (String("de ") + Formato::reais(m.valorAlvoCentavos)).c_str(),
      Tema::fSecundario(), Tema::tintaSuave());
  lv_obj_align_to(alvo, val, LV_ALIGN_OUT_RIGHT_BOTTOM, 6, -3);

  lv_obj_t* barra = lv_bar_create(conteudo_);
  lv_obj_set_size(barra, 292, 20);
  lv_obj_align(barra, LV_ALIGN_TOP_LEFT, 14, 84);
  lv_obj_set_style_bg_color(barra, Tema::trilho(), LV_PART_MAIN);
  lv_obj_set_style_radius(barra, LV_RADIUS_CIRCLE, LV_PART_MAIN);
  lv_obj_set_style_bg_color(barra, Tema::azul(), LV_PART_INDICATOR);
  lv_obj_set_style_bg_grad_color(barra, Tema::destaque(), LV_PART_INDICATOR);
  lv_obj_set_style_bg_grad_dir(barra, LV_GRAD_DIR_HOR, LV_PART_INDICATOR);
  lv_obj_set_style_radius(barra, LV_RADIUS_CIRCLE, LV_PART_INDICATOR);
  lv_bar_set_range(barra, 0, 100);
  lv_bar_set_value(barra, m.percentualAtingido, LV_ANIM_OFF);
  lv_obj_clear_flag(barra, LV_OBJ_FLAG_CLICKABLE);   // não engole o toque

  lv_obj_t* pct = Widgets::texto(conteudo_, (String(m.percentualAtingido) + "%").c_str(),
                                 Tema::fSecundario(), Tema::branco());
  lv_obj_align(pct, LV_ALIGN_TOP_LEFT, 20, 87);

  long falta = m.valorAlvoCentavos - guardado;
  lv_obj_t* aviso = lv_obj_create(conteudo_);
  lv_obj_set_size(aviso, 292, 48);
  lv_obj_align(aviso, LV_ALIGN_TOP_LEFT, 14, 116);
  lv_obj_set_style_radius(aviso, 14, 0);
  lv_obj_set_style_border_width(aviso, 0, 0);
  lv_obj_set_style_pad_all(aviso, 8, 0);
  lv_obj_clear_flag(aviso, LV_OBJ_FLAG_SCROLLABLE);

  if (m.atingido) {
    lv_obj_set_style_bg_color(aviso, Tema::verdeClaro(), 0);
    lv_obj_add_flag(aviso, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_add_event_cb(aviso, aoTocarConquista, LV_EVENT_CLICKED, this);
    lv_obj_t* l = Widgets::texto(aviso, "Você conseguiu! Toque para ver",
                                 Tema::fCorpo(), Tema::verde());
    lv_obj_center(l);
  } else {
    lv_obj_set_style_bg_color(aviso, Tema::ambarClaro(), 0);
    // Era inerte de propósito, para não parecer botão. Os testes mostraram que
    // a criança toca de qualquer jeito, então o toque passa a responder.
    lv_obj_add_flag(aviso, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_add_event_cb(aviso, aoTocarFalta, LV_EVENT_CLICKED, this);
    lv_obj_set_style_bg_opa(aviso, LV_OPA_80, LV_STATE_PRESSED);
    lv_obj_t* l = Widgets::texto(aviso,
        (String("Faltam ") + Formato::reais(falta) + " — quase lá!").c_str(),
        Tema::fCorpo(), Tema::ambarEscuro());
    lv_obj_set_width(l, 272);
    lv_label_set_long_mode(l, LV_LABEL_LONG_WRAP);
    lv_obj_center(l);
  }
}

void TelaMetas::irPara(int indice) {
  // Com a mensagem aberta o arrasto não troca de meta: remontar o conteúdo por
  // baixo do modal deixaria a frase falando de uma meta que saiu da tela.
  if (modal_) return;
  if (qtd_ == 0) return;
  if (indice == 1000)       indice = (atual_ + 1) % (int)qtd_;
  else if (indice == -1000) indice = (atual_ + (int)qtd_ - 1) % (int)qtd_;
  if (indice < 0 || indice >= (int)qtd_ || indice == atual_) return;
  atual_ = indice;
  remontar_ = true;
}

void TelaMetas::abrirConquista() {
  if (qtd_ == 0 || !atingida_) return;
  atingida_->definirMeta(metas_[atual_]);
  Navegador::ir(atingida_);
}

// =============================================================================
// A mensagem.
//
// TRÊS SAÍDAS, de propósito: o X no canto, um toque em qualquer lugar do fundo
// escurecido e o tempo de inatividade da tela. O pedido era "para a criança não
// ficar presa", e um alvo só de 38x38 em touch resistivo erra com frequência.
// Nenhuma das saídas destrói nada, então fechar sem querer não custa nada.
// =============================================================================
void TelaMetas::abrirMensagem(const char* frase) {
  if (modal_ == nullptr && raiz_ != nullptr) {
    // Fundo: cobre a tela inteira e PRECISA ser clicável - é ele que impede o
    // toque de atravessar e acionar o que está embaixo. É o oposto do que
    // costuma ser preciso por aqui, onde o container some do caminho.
    modal_ = lv_obj_create(raiz_);
    lv_obj_set_size(modal_, 320, 240);
    lv_obj_align(modal_, LV_ALIGN_TOP_LEFT, 0, 0);
    lv_obj_set_style_bg_color(modal_, Tema::tinta(), 0);
    lv_obj_set_style_bg_opa(modal_, LV_OPA_50, 0);
    lv_obj_set_style_border_width(modal_, 0, 0);
    lv_obj_set_style_pad_all(modal_, 0, 0);
    lv_obj_set_style_radius(modal_, 0, 0);
    lv_obj_clear_flag(modal_, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_add_flag(modal_, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_add_event_cb(modal_, aoFecharMensagem, LV_EVENT_CLICKED, this);

    lv_obj_t* cartao = lv_obj_create(modal_);
    lv_obj_set_size(cartao, 284, 154);
    lv_obj_center(cartao);
    lv_obj_set_style_bg_color(cartao, Tema::branco(), 0);
    lv_obj_set_style_radius(cartao, 18, 0);
    lv_obj_set_style_border_width(cartao, 0, 0);
    lv_obj_set_style_pad_all(cartao, 0, 0);
    lv_obj_clear_flag(cartao, LV_OBJ_FLAG_SCROLLABLE);
    // O cartão intercepta o toque para que tocar NO TEXTO não feche junto: só
    // o fundo em volta fecha. Sem isto, ler a frase e encostar nela a some.
    lv_obj_add_flag(cartao, LV_OBJ_FLAG_CLICKABLE);

    // 44 px, não 38: é o alvo confortável que o resto do projeto usa (a
    // alternativa do quiz tem 44 de altura pelo mesmo motivo). Num touch
    // resistivo, 38 com dedo de criança erra.
    lv_obj_t* fechar = Widgets::botaoFechar(cartao, 44, aoFecharBotao, this);
    lv_obj_align(fechar, LV_ALIGN_TOP_RIGHT, -6, 6);

    // 244 px de largura e topo em +14 a partir do centro: a pior frase ocupa 4
    // linhas de 20 px, o que a deixa começando abaixo do X e terminando dentro
    // do cartão. Conferido em pixel contra a fonte, não estimado.
    lv_obj_t* txt = Widgets::texto(cartao, frase, Tema::fCorpo(), Tema::tinta());
    lv_obj_set_width(txt, 244);
    lv_label_set_long_mode(txt, LV_LABEL_LONG_WRAP);
    lv_obj_set_style_text_align(txt, LV_TEXT_ALIGN_CENTER, 0);
    lv_obj_align(txt, LV_ALIGN_CENTER, 0, 18);
  }
}

void TelaMetas::fecharMensagem() {
  if (modal_ == nullptr) return;
  Serial.println("[metas] mensagem fechada");
  // del_async e NÃO lv_obj_del: estamos DENTRO do callback de um filho deste
  // objeto. Apagar agora libera a memória que o LVGL ainda vai percorrer ao
  // voltar da pilha de eventos. O async enfileira para o fim do ciclo.
  lv_obj_del_async(modal_);
  modal_ = nullptr;
}

// O print existe pelo mesmo motivo do resto do projeto: um toque que não abriu
// nada é indistinguível de um toque que não chegou. Com a linha no serial dá
// para saber qual dos dois aconteceu sem adivinhar olhando a tela.
void TelaMetas::tocarFalta() {
  if (modal_) return;                       // já tem uma aberta
  Serial.printf("[metas] toque: caixa 'Faltam' -> frase %d/%d\n",
                giroFalta_ + 1, N_FALTA);
  abrirMensagem(FRASES_FALTA[giroFalta_]);
  giroFalta_ = (uint8_t)((giroFalta_ + 1) % N_FALTA);
}

void TelaMetas::tocarSonho() {
  if (modal_) return;
  Serial.printf("[metas] toque: nome/icone da meta -> frase %d/%d\n",
                giroSonho_ + 1, N_SONHO);
  abrirMensagem(FRASES_SONHO[giroSonho_]);
  giroSonho_ = (uint8_t)((giroSonho_ + 1) % N_SONHO);
}
