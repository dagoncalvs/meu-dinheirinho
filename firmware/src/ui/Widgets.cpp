#include "ui/Widgets.h"
#include "ui/Navegador.h"

static void aoVoltar(lv_event_t*) { Navegador::voltar(); }

namespace Widgets {

  lv_obj_t* texto(lv_obj_t* pai, const char* txt, const lv_font_t* fonte,
                  lv_color_t cor) {
    lv_obj_t* l = lv_label_create(pai);
    lv_label_set_text(l, txt);
    lv_obj_set_style_text_color(l, cor, 0);
    if (fonte) lv_obj_set_style_text_font(l, fonte, 0);
    return l;
  }

  lv_obj_t* rotulo(lv_obj_t* pai, const char* txt, lv_color_t cor) {
    lv_obj_t* l = texto(pai, txt, Tema::fRotulo(), cor);
    // O design usa caixa alta COM espaçamento — sem o tracking o texto de
    // 10px vira um borrão.
    lv_obj_set_style_text_letter_space(l, 1, 0);
    return l;
  }

  void cabecalho(lv_obj_t* raiz, const char* titulo) {
    lv_obj_t* voltar = lv_btn_create(raiz);
    lv_obj_set_size(voltar, 34, 34);
    lv_obj_align(voltar, LV_ALIGN_TOP_LEFT, 12, 10);
    lv_obj_set_style_bg_color(voltar, lv_color_hex(0xEEF1F7), 0);
    lv_obj_set_style_radius(voltar, 10, 0);
    lv_obj_set_style_shadow_width(voltar, 0, 0);
    lv_obj_add_event_cb(voltar, aoVoltar, LV_EVENT_CLICKED, NULL);
    // Sem fonte custom: o chevron vem da fonte de símbolos embutida do LVGL,
    // que a Nunito (Latin-1) não tem.
    lv_obj_t* ch = lv_label_create(voltar);
    lv_label_set_text(ch, LV_SYMBOL_LEFT);
    lv_obj_set_style_text_color(ch, Tema::tinta(), 0);
    lv_obj_center(ch);

    lv_obj_t* t = texto(raiz, titulo, Tema::fCorpo(), Tema::tinta());
    lv_obj_align(t, LV_ALIGN_TOP_LEFT, 56, 19);
  }

  lv_obj_t* textoAjustado(lv_obj_t* pai, const char* txt, int larguraPx,
                          int alturaMaxPx, lv_color_t cor) {
    // Da maior para a menor: o texto curto continua grande, como no design.
    const lv_font_t* candidatas[] = { Tema::fTitulo(), Tema::fEnunciado(),
                                      Tema::fCorpo() };
    const lv_font_t* escolhida = candidatas[2];
    lv_point_t medida;
    for (const lv_font_t* f : candidatas) {
      lv_txt_get_size(&medida, txt, f, 0, 0, larguraPx, LV_TEXT_FLAG_NONE);
      if (medida.y <= alturaMaxPx) { escolhida = f; break; }
    }

    lv_obj_t* l = texto(pai, txt, escolhida, cor);
    lv_obj_set_width(l, larguraPx);

    lv_txt_get_size(&medida, txt, escolhida, 0, 0, larguraPx, LV_TEXT_FLAG_NONE);
    if (medida.y > alturaMaxPx) {
      // Nem na menor fonte coube: trava a altura e deixa o LVGL pôr as
      // reticências. Sem altura fixa o LONG_DOT não tem onde cortar.
      lv_obj_set_height(l, alturaMaxPx);
      lv_label_set_long_mode(l, LV_LABEL_LONG_DOT);
    } else {
      lv_label_set_long_mode(l, LV_LABEL_LONG_WRAP);
    }
    return l;
  }

  lv_obj_t* pilula(lv_obj_t* pai, const char* txt, lv_color_t bg,
                   lv_color_t fg, const lv_font_t* fonte) {
    lv_obj_t* l = texto(pai, txt, fonte, fg);
    lv_obj_set_style_bg_color(l, bg, 0);
    lv_obj_set_style_bg_opa(l, LV_OPA_COVER, 0);
    lv_obj_set_style_radius(l, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_pad_hor(l, 12, 0);
    lv_obj_set_style_pad_ver(l, 6, 0);
    return l;
  }

  void iconeQr(lv_obj_t* pai, int lado, lv_color_t cor) {
    // Composição descrita num espaço de 20x20 e escalada para `lado`. Os
    // blocos ficam colados (folga de 4 px no espaço de 20), que é o que faz o
    // glifo ler como QR em vez de quatro quadrados soltos.
    auto px = [lado](int v) { return v * lado / 20; };

    struct Quadro { int x, y, w; bool anel; };
    static const Quadro partes[] = {
        {0, 0, 8, true}, {12, 0, 8, true}, {0, 12, 8, true},  // marcas de canto
        {12, 12, 3, false}, {17, 12, 3, false},               // miolo
        {12, 17, 3, false}, {17, 17, 3, false},
    };

    for (const Quadro& q : partes) {
      lv_obj_t* o = lv_obj_create(pai);
      const int w = px(q.w);
      lv_obj_set_size(o, w, w);
      // Deslocamento a partir do CENTRO do pai: canto do bloco + metade dele,
      // menos metade do glifo. A versão anterior ignorava o tamanho do bloco e
      // por isso os quadrados menores saíam da área.
      lv_obj_align(o, LV_ALIGN_CENTER,
                   px(q.x) + w / 2 - lado / 2,
                   px(q.y) + w / 2 - lado / 2);
      lv_obj_set_style_radius(o, 1, 0);
      lv_obj_set_style_pad_all(o, 0, 0);
      if (q.anel) {
        // Marca de canto é vazada, como num QR de verdade. Desenhada só com
        // borda: assim não precisa saber a cor do fundo, que aqui é gradiente.
        lv_obj_set_style_bg_opa(o, LV_OPA_TRANSP, 0);
        lv_obj_set_style_border_width(o, px(2) < 2 ? 2 : px(2), 0);
        lv_obj_set_style_border_color(o, cor, 0);
      } else {
        lv_obj_set_style_bg_color(o, cor, 0);
        lv_obj_set_style_border_width(o, 0, 0);
      }
      lv_obj_clear_flag(o, LV_OBJ_FLAG_SCROLLABLE);
      lv_obj_clear_flag(o, LV_OBJ_FLAG_CLICKABLE);   // o botão é que recebe o toque
    }
  }

  lv_obj_t* tileIcone(lv_obj_t* pai, int lado, const char* simbolo,
                      lv_color_t corSimbolo) {
    lv_obj_t* t = lv_obj_create(pai);
    lv_obj_set_size(t, lado, lado);
    lv_obj_set_style_bg_color(t, Tema::tileIcone(), 0);
    lv_obj_set_style_radius(t, lado >= 60 ? 20 : 12, 0);
    lv_obj_set_style_border_width(t, 0, 0);
    lv_obj_set_style_pad_all(t, 0, 0);
    lv_obj_clear_flag(t, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_clear_flag(t, LV_OBJ_FLAG_CLICKABLE);   // decorativo: não engole toque
    if (simbolo && simbolo[0]) {
      lv_obj_t* s = lv_label_create(t);
      lv_label_set_text(s, simbolo);
      lv_obj_set_style_text_color(s, corSimbolo, 0);
      lv_obj_center(s);
    }
    return t;
  }

  lv_obj_t* cartao(lv_obj_t* pai, int w, int h) {
    lv_obj_t* c = lv_obj_create(pai);
    lv_obj_set_size(c, w, h);
    lv_obj_set_style_bg_color(c, Tema::superficie(), 0);
    lv_obj_set_style_radius(c, 15, 0);
    lv_obj_set_style_border_width(c, 0, 0);
    lv_obj_set_style_pad_all(c, 10, 0);
    lv_obj_clear_flag(c, LV_OBJ_FLAG_SCROLLABLE);
    return c;
  }

  lv_obj_t* botaoPrimario(lv_obj_t* pai, const char* txt,
                          lv_event_cb_t cb, void* userData) {
    lv_obj_t* b = lv_btn_create(pai);
    lv_obj_set_size(b, 292, 56);
    lv_obj_set_style_bg_color(b, Tema::verde(), 0);
    lv_obj_set_style_radius(b, 17, 0);
    lv_obj_set_style_shadow_width(b, 0, 0);
    if (cb) lv_obj_add_event_cb(b, cb, LV_EVENT_CLICKED, userData);
    lv_obj_t* l = texto(b, txt, Tema::fTitulo(), Tema::branco());
    lv_obj_center(l);
    return b;
  }

  lv_obj_t* botaoFechar(lv_obj_t* pai, int lado, lv_event_cb_t cb,
                        void* userData) {
    lv_obj_t* b = lv_btn_create(pai);
    lv_obj_set_size(b, lado, lado);
    lv_obj_set_style_bg_color(b, Tema::tileIcone(), 0);
    lv_obj_set_style_bg_color(b, Tema::trilho(), LV_STATE_PRESSED);
    lv_obj_set_style_radius(b, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_shadow_width(b, 0, 0);
    if (cb) lv_obj_add_event_cb(b, cb, LV_EVENT_CLICKED, userData);
    // SEM definir fonte: herda a padrão do LVGL, que tem o glifo do X.
    lv_obj_t* l = lv_label_create(b);
    lv_label_set_text(l, LV_SYMBOL_CLOSE);
    lv_obj_set_style_text_color(l, Tema::tintaSuave(), 0);
    lv_obj_center(l);
    return b;
  }

  lv_obj_t* botaoNeutro(lv_obj_t* pai, const char* txt, int w, int h,
                        lv_event_cb_t cb, void* userData) {
    lv_obj_t* b = lv_btn_create(pai);
    lv_obj_set_size(b, w, h);
    lv_obj_set_style_bg_color(b, Tema::superficie(), 0);
    lv_obj_set_style_radius(b, 14, 0);
    lv_obj_set_style_shadow_width(b, 0, 0);
    if (cb) lv_obj_add_event_cb(b, cb, LV_EVENT_CLICKED, userData);
    lv_obj_t* l = texto(b, txt, Tema::fCorpo(), Tema::tinta());
    lv_obj_center(l);
    return b;
  }

  // Confete: pontinhos soltos, como no design. Puramente decorativo, então
  // nasce não-clicável — senão engoliria o toque, que já nos custou caro.
  static void confete(lv_obj_t* raiz) {
    struct P { int16_t x, y, d; uint32_t cor; };
    static const P pontos[] = {
        { 26, 34, 11, 0xFFD37A }, { 58, 74,  9, 0xFF6B57 },
        {268, 52,  9, 0x7EF0B6 }, {248,110,  8, 0xFFFFFF },
        { 34,178,  8, 0xFFFFFF }, {286,168, 10, 0xFFD37A },
    };
    for (const P& p : pontos) {
      lv_obj_t* d = lv_obj_create(raiz);
      lv_obj_set_size(d, p.d, p.d);
      lv_obj_set_pos(d, p.x, p.y);
      lv_obj_set_style_bg_color(d, lv_color_hex(p.cor), 0);
      lv_obj_set_style_bg_opa(d, LV_OPA_80, 0);
      lv_obj_set_style_radius(d, LV_RADIUS_CIRCLE, 0);
      lv_obj_set_style_border_width(d, 0, 0);
      lv_obj_clear_flag(d, LV_OBJ_FLAG_SCROLLABLE);
      lv_obj_clear_flag(d, LV_OBJ_FLAG_CLICKABLE);
    }
  }

  void comemoracao(lv_obj_t* raiz, const Comemoracao& c) {
    // O design não põe botão nas telas de comemoração: a tela inteira é o
    // "continuar". Alvo enorme, que é o que uma criança comemorando precisa.
    lv_obj_add_flag(raiz, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_add_event_cb(raiz, aoVoltar, LV_EVENT_CLICKED, NULL);

    confete(raiz);

    // Halo translúcido + disco sólido, como nas telas 04/06/08/09.
    lv_obj_t* halo = lv_obj_create(raiz);
    // 68 e não 76: os 8 px cedidos aqui são o que falta embaixo para o texto
    // de apoio caber em três linhas sem encostar na pílula.
    lv_obj_set_size(halo, 68, 68);
    lv_obj_align(halo, LV_ALIGN_TOP_MID, 0, 14);
    lv_obj_set_style_bg_color(halo, Tema::branco(), 0);
    lv_obj_set_style_bg_opa(halo, LV_OPA_20, 0);
    lv_obj_set_style_radius(halo, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_border_width(halo, 0, 0);
    lv_obj_set_style_pad_all(halo, 0, 0);
    lv_obj_clear_flag(halo, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_clear_flag(halo, LV_OBJ_FLAG_CLICKABLE);

    lv_obj_t* disco = lv_obj_create(halo);
    lv_obj_set_size(disco, 52, 52);
    lv_obj_center(disco);
    lv_obj_set_style_bg_color(disco, c.corEmblemaBg, 0);
    lv_obj_set_style_radius(disco, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_border_width(disco, 0, 0);
    lv_obj_set_style_pad_all(disco, 0, 0);
    lv_obj_clear_flag(disco, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_clear_flag(disco, LV_OBJ_FLAG_CLICKABLE);

    lv_obj_t* em = lv_label_create(disco);
    lv_label_set_text(em, c.emblema);
    lv_obj_set_style_text_color(em, c.corEmblemaFg, 0);
    if (c.fEmblema) lv_obj_set_style_text_font(em, c.fEmblema, 0);
    lv_obj_center(em);

    // Título, apoio e pílula numa COLUNA FLEX, não ancorados cada um por conta.
    //
    // Antes o apoio era fixado em y=142 e a pílula no rodapé. Quando a
    // explicação do quiz passava de duas linhas - 74 das 215 do catálogo -
    // ela crescia para baixo e passava POR CIMA da pílula. Em flex isso é
    // impossível: o texto empurra a pílula em vez de invadi-la.
    lv_obj_t* coluna = lv_obj_create(raiz);
    lv_obj_set_size(coluna, 320, 146);
    lv_obj_align(coluna, LV_ALIGN_TOP_MID, 0, 88);
    lv_obj_set_style_bg_opa(coluna, LV_OPA_TRANSP, 0);
    lv_obj_set_style_border_width(coluna, 0, 0);
    lv_obj_set_style_pad_all(coluna, 0, 0);
    lv_obj_set_style_pad_row(coluna, 4, 0);
    lv_obj_clear_flag(coluna, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_set_flex_flow(coluna, LV_FLEX_FLOW_COLUMN);
    lv_obj_set_flex_align(coluna, LV_FLEX_ALIGN_START, LV_FLEX_ALIGN_CENTER,
                          LV_FLEX_ALIGN_CENTER);

    lv_obj_t* t = texto(coluna, c.titulo.c_str(), Tema::fComemoracao(), Tema::branco());
    lv_obj_set_style_text_align(t, LV_TEXT_ALIGN_CENTER, 0);
    lv_obj_set_width(t, 300);
    lv_label_set_long_mode(t, LV_LABEL_LONG_WRAP);

    if (c.apoio.length()) {
      lv_obj_t* a = texto(coluna, c.apoio.c_str(), Tema::fCorpo(), Tema::branco());
      lv_obj_set_style_text_align(a, LV_TEXT_ALIGN_CENTER, 0);
      lv_obj_set_width(a, 292);
      lv_label_set_long_mode(a, LV_LABEL_LONG_WRAP);
    }

    if (c.pilula.length()) {
      lv_obj_t* p;
      if (c.pilulaBranca) {
        p = pilula(coluna, c.pilula.c_str(), Tema::branco(), c.corPilulaTexto,
                   Tema::fCorpo());
      } else {
        p = texto(coluna, c.pilula.c_str(), Tema::fCorpo(), Tema::branco());
        lv_obj_set_style_bg_color(p, Tema::branco(), 0);
        lv_obj_set_style_bg_opa(p, LV_OPA_20, 0);
        lv_obj_set_style_radius(p, LV_RADIUS_CIRCLE, 0);
        lv_obj_set_style_pad_hor(p, 14, 0);
        lv_obj_set_style_pad_ver(p, 7, 0);
      }
      // A pílula dimensiona pelo conteúdo e não tinha teto: "Quando seus pais
      // confirmarem: +R$ 1.234,56" passa dos 320 px e vaza pela borda.
      lv_obj_set_style_max_width(p, 288, 0);
      lv_label_set_long_mode(p, LV_LABEL_LONG_WRAP);
      lv_obj_set_style_text_align(p, LV_TEXT_ALIGN_CENTER, 0);
    }
  }
}
