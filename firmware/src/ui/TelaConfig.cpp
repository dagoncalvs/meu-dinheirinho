#include "ui/TelaConfig.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"
#include <Arduino.h>

struct AlvoCfg { TelaConfig* tela; int valor; };
static AlvoCfg s_alvoPorquinho[5];
static AlvoCfg s_alvoCor[Tema::NUM_TEMAS];

static void aoEscolherPorquinho(lv_event_t* e) {
  AlvoCfg* a = (AlvoCfg*)lv_event_get_user_data(e);
  a->tela->escolherPorquinho(a->valor);
}
static void aoEscolherCor(lv_event_t* e) {
  AlvoCfg* a = (AlvoCfg*)lv_event_get_user_data(e);
  a->tela->escolherCor(a->valor);
}
static void aoSalvar(lv_event_t* e) {
  ((TelaConfig*)lv_event_get_user_data(e))->salvar();
}
static void aoVoltar(lv_event_t*) { Navegador::voltar(); }

void TelaConfig::construir(lv_obj_t* raiz) {
  const DeviceConfig& cfg = Sessao::config();
  porquinho_ = (cfg.porquinhoId >= 1 && cfg.porquinhoId <= 5) ? cfg.porquinhoId : 1;
  corIdx_ = Tema::temaDoHex(cfg.corTema);
  if (corIdx_ < 0) corIdx_ = 0;

  // ---- barra branca do topo ----
  lv_obj_t* barra = lv_obj_create(raiz);
  lv_obj_set_size(barra, 320, 49);
  lv_obj_align(barra, LV_ALIGN_TOP_LEFT, 0, 0);
  lv_obj_set_style_bg_color(barra, Tema::branco(), 0);
  lv_obj_set_style_radius(barra, 0, 0);
  lv_obj_set_style_border_width(barra, 0, 0);
  lv_obj_set_style_pad_all(barra, 0, 0);
  lv_obj_clear_flag(barra, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(barra, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_t* voltar = lv_btn_create(barra);
  lv_obj_set_size(voltar, 34, 34);
  lv_obj_align(voltar, LV_ALIGN_LEFT_MID, 12, 0);
  lv_obj_set_style_bg_color(voltar, lv_color_hex(0xEEF1F7), 0);
  lv_obj_set_style_radius(voltar, 10, 0);
  lv_obj_set_style_shadow_width(voltar, 0, 0);
  lv_obj_add_event_cb(voltar, aoVoltar, LV_EVENT_CLICKED, NULL);
  lv_obj_t* ch = lv_label_create(voltar);
  lv_label_set_text(ch, LV_SYMBOL_LEFT);
  lv_obj_set_style_text_color(ch, Tema::tinta(), 0);
  lv_obj_center(ch);

  lv_obj_t* tit = Widgets::texto(barra, "Configurações", Tema::fCorpo(), Tema::tinta());
  lv_obj_align(tit, LV_ALIGN_LEFT_MID, 56, 0);

  lv_obj_t* salvar = lv_btn_create(barra);
  lv_obj_set_size(salvar, 72, 34);
  lv_obj_align(salvar, LV_ALIGN_RIGHT_MID, -12, 0);
  lv_obj_set_style_bg_color(salvar, Tema::azul(), 0);
  lv_obj_set_style_radius(salvar, 11, 0);
  lv_obj_set_style_shadow_width(salvar, 0, 0);
  lv_obj_add_event_cb(salvar, aoSalvar, LV_EVENT_CLICKED, this);
  lv_obj_t* ls = Widgets::texto(salvar, "Salvar", Tema::fSecundario(), Tema::branco());
  lv_obj_center(ls);

  // ---- prévia à esquerda, no gradiente do tema escolhido ----
  previa_ = lv_obj_create(raiz);
  lv_obj_set_size(previa_, 112, 168);
  lv_obj_align(previa_, LV_ALIGN_TOP_LEFT, 14, 58);
  lv_obj_set_style_radius(previa_, 15, 0);
  lv_obj_set_style_border_width(previa_, 0, 0);
  lv_obj_set_style_pad_all(previa_, 8, 0);
  lv_obj_set_style_bg_grad_dir(previa_, LV_GRAD_DIR_VER, 0);
  lv_obj_clear_flag(previa_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(previa_, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_t* rp = Widgets::rotulo(previa_, "PRÉVIA", Tema::branco());
  lv_obj_set_style_text_opa(rp, LV_OPA_80, 0);
  lv_obj_align(rp, LV_ALIGN_TOP_LEFT, 0, 0);

  previaMascote_ = lv_img_create(previa_);
  lv_obj_align(previaMascote_, LV_ALIGN_TOP_MID, 0, 24);

  lv_obj_t* apel = Widgets::texto(previa_,
      cfg.apelido.length() ? cfg.apelido.c_str()
                           : (cfg.nome.length() ? cfg.nome.c_str() : "Cofrinho"),
      Tema::fCorpo(), Tema::branco());
  lv_obj_set_width(apel, 96);
  lv_label_set_long_mode(apel, LV_LABEL_LONG_DOT);
  lv_obj_set_style_text_align(apel, LV_TEXT_ALIGN_CENTER, 0);
  lv_obj_align(apel, LV_ALIGN_BOTTOM_MID, 0, -18);

  lv_obj_t* sld = Widgets::texto(previa_, "", Tema::fRotulo(), Tema::branco());
  lv_obj_set_style_text_opa(sld, LV_OPA_80, 0);
  lv_obj_align(sld, LV_ALIGN_BOTTOM_MID, 0, 0);
  lv_label_set_text(sld, "do meu jeito");

  // ---- coluna direita ----
  const int X = 138;
  lv_obj_t* rotApelido = Widgets::rotulo(raiz, "APELIDO", Tema::tintaSuave());
  lv_obj_align(rotApelido, LV_ALIGN_TOP_LEFT, X, 58);

  lv_obj_t* campo = lv_obj_create(raiz);
  lv_obj_set_size(campo, 168, 34);
  lv_obj_align(campo, LV_ALIGN_TOP_LEFT, X, 72);
  lv_obj_set_style_bg_color(campo, Tema::branco(), 0);
  lv_obj_set_style_radius(campo, 10, 0);
  lv_obj_set_style_border_width(campo, 1, 0);
  lv_obj_set_style_border_color(campo, Tema::linha(), 0);
  lv_obj_set_style_pad_all(campo, 8, 0);
  lv_obj_clear_flag(campo, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(campo, LV_OBJ_FLAG_CLICKABLE);
  // Somente leitura: não há teclado nesta tela de 320x240 (ROADMAP §2). Quem
  // edita o apelido é o responsável, no app, que tem teclado de verdade.
  lv_obj_t* va = Widgets::texto(campo,
      cfg.apelido.length() ? cfg.apelido.c_str() : "(definido no app)",
      Tema::fCorpo(), cfg.apelido.length() ? Tema::tinta() : Tema::tintaSuave());
  lv_obj_set_width(va, 150);
  lv_label_set_long_mode(va, LV_LABEL_LONG_DOT);
  lv_obj_align(va, LV_ALIGN_LEFT_MID, 0, 0);

  lv_obj_t* rotPorq = Widgets::rotulo(raiz, "PORQUINHO", Tema::tintaSuave());
  lv_obj_align(rotPorq, LV_ALIGN_TOP_LEFT, X, 114);

  for (int i = 0; i < 5; i++) {
    lv_obj_t* t = lv_obj_create(raiz);
    lv_obj_set_size(t, 30, 28);
    lv_obj_align(t, LV_ALIGN_TOP_LEFT, X + i * 35, 128);
    lv_obj_set_style_bg_color(t, Tema::branco(), 0);
    lv_obj_set_style_radius(t, 9, 0);
    lv_obj_set_style_pad_all(t, 0, 0);
    lv_obj_set_style_border_color(t, Tema::destaque(), 0);
    lv_obj_clear_flag(t, LV_OBJ_FLAG_SCROLLABLE);
    s_alvoPorquinho[i].tela = this;
    s_alvoPorquinho[i].valor = i + 1;
    lv_obj_add_event_cb(t, aoEscolherPorquinho, LV_EVENT_CLICKED, &s_alvoPorquinho[i]);

    lv_obj_t* img = lv_img_create(t);
    lv_img_set_src(img, Tema::mascoteConfig(i + 1));
    lv_img_set_zoom(img, 85);   // 84x70 -> ~28x23, cabe no seletor
    lv_obj_center(img);
    lv_obj_clear_flag(img, LV_OBJ_FLAG_CLICKABLE);

    tilesPorquinho_[i] = t;
  }

  lv_obj_t* rotCor = Widgets::rotulo(raiz, "COR DO FUNDO", Tema::tintaSuave());
  lv_obj_align(rotCor, LV_ALIGN_TOP_LEFT, X, 164);

  for (int i = 0; i < Tema::NUM_TEMAS; i++) {
    lv_obj_t* s = lv_obj_create(raiz);
    lv_obj_set_size(s, 30, 28);
    lv_obj_align(s, LV_ALIGN_TOP_LEFT, X + i * 35, 178);
    lv_obj_set_style_bg_color(s, Tema::temaAmostra(i), 0);
    lv_obj_set_style_radius(s, 9, 0);
    lv_obj_set_style_pad_all(s, 0, 0);
    lv_obj_set_style_border_color(s, Tema::tinta(), 0);
    lv_obj_clear_flag(s, LV_OBJ_FLAG_SCROLLABLE);
    s_alvoCor[i].tela = this;
    s_alvoCor[i].valor = i;
    lv_obj_add_event_cb(s, aoEscolherCor, LV_EVENT_CLICKED, &s_alvoCor[i]);
    tilesCor_[i] = s;
  }

  lblStatus_ = Widgets::texto(raiz, "", Tema::fRotulo(), Tema::tintaSuave());
  lv_obj_align(lblStatus_, LV_ALIGN_BOTTOM_LEFT, X, -6);

  marcarSelecionados();
}

// A seleção é uma borda: com cinco opções lado a lado em 168px, qualquer
// "cartão de seleção" maior comeria o espaço das próprias opções.
void TelaConfig::marcarSelecionados() {
  for (int i = 0; i < 5; i++) {
    if (tilesPorquinho_[i]) {
      lv_obj_set_style_border_width(tilesPorquinho_[i], (i + 1) == porquinho_ ? 3 : 0, 0);
    }
  }
  for (int i = 0; i < Tema::NUM_TEMAS; i++) {
    if (tilesCor_[i]) {
      lv_obj_set_style_border_width(tilesCor_[i], i == corIdx_ ? 3 : 0, 0);
    }
  }
  if (previaMascote_) lv_img_set_src(previaMascote_, Tema::mascoteConfig(porquinho_));
  if (previa_) {
    // A prévia mostra o gradiente do tema selecionado ANTES de salvar — é o
    // ponto da tela: ver como vai ficar.
    lv_obj_set_style_bg_color(previa_, Tema::temaAmostra(corIdx_), 0);
    lv_obj_set_style_bg_grad_color(previa_,
        lv_color_darken(Tema::temaAmostra(corIdx_), 60), 0);
  }
}

void TelaConfig::escolherPorquinho(int id) { porquinho_ = id; marcarSelecionados(); }
void TelaConfig::escolherCor(int i)        { corIdx_ = i;     marcarSelecionados(); }

void TelaConfig::salvar() {
  DeviceConfigUpdate upd;
  upd.temPorquinhoId = true;
  upd.porquinhoId = porquinho_;
  upd.temCorTema = true;
  upd.corTema = Tema::temaHex(corIdx_);

  DeviceConfig nova;
  ApiStatus st = Rede::executar("put-config",
      [&]{ return DeviceApi::putConfig(upd, nova); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) {
    lv_label_set_text(lblStatus_, "não consegui salvar");
    return;
  }

  // Relê pela Sessao pra que o Tema adote a cor nova: as telas remontadas
  // daqui pra frente já nascem com ela.
  Sessao::carregarConfig();
  Navegador::voltar();
}
