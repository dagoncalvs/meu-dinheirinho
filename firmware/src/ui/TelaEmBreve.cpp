#include "ui/TelaEmBreve.h"
#include "ui/Tema.h"
#include "ui/Navegador.h"

static void aoVoltar(lv_event_t*) { Navegador::voltar(); }

void TelaEmBreve::construir(lv_obj_t* raiz) {
  lv_obj_t* titulo = lv_label_create(raiz);
  lv_label_set_text(titulo, titulo_);
  lv_obj_set_style_text_color(titulo, Tema::tinta(), 0);
  lv_obj_set_style_text_font(titulo, Tema::fTitulo(), 0);
  lv_obj_align(titulo, LV_ALIGN_TOP_LEFT, 14, 14);

  lv_obj_t* aviso = lv_label_create(raiz);
  lv_label_set_text(aviso, "Em breve");
  lv_obj_set_style_text_color(aviso, Tema::tintaSuave(), 0);
  lv_obj_set_style_text_font(aviso, Tema::fCorpo(), 0);
  lv_obj_align(aviso, LV_ALIGN_CENTER, 0, -10);

  // 52px de altura: acima do piso de 44px para toque com dedo (ROADMAP §2).
  lv_obj_t* botao = lv_btn_create(raiz);
  lv_obj_set_size(botao, 292, 52);
  lv_obj_align(botao, LV_ALIGN_BOTTOM_MID, 0, -14);
  lv_obj_set_style_bg_color(botao, Tema::superficie(), 0);
  lv_obj_set_style_radius(botao, 14, 0);
  lv_obj_set_style_shadow_width(botao, 0, 0);
  lv_obj_add_event_cb(botao, aoVoltar, LV_EVENT_CLICKED, NULL);

  lv_obj_t* rotulo = lv_label_create(botao);
  lv_label_set_text(rotulo, "Voltar");
  lv_obj_set_style_text_color(rotulo, Tema::tinta(), 0);
  lv_obj_set_style_text_font(rotulo, Tema::fTitulo(), 0);
  lv_obj_center(rotulo);
}
