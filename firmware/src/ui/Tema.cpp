#include "ui/Tema.h"
#include "config.h"
#include <Arduino.h>

LV_IMG_DECLARE(porquinho_1);
LV_IMG_DECLARE(porquinho_2);
LV_IMG_DECLARE(porquinho_3);
LV_IMG_DECLARE(porquinho_4);
LV_IMG_DECLARE(porquinho_5);
LV_IMG_DECLARE(porquinho_repouso_1);
LV_IMG_DECLARE(porquinho_repouso_2);
LV_IMG_DECLARE(porquinho_repouso_3);
LV_IMG_DECLARE(porquinho_repouso_4);
LV_IMG_DECLARE(porquinho_repouso_5);

static const lv_img_dsc_t* CONFIG_PIGS[] = {
    &porquinho_1, &porquinho_2, &porquinho_3, &porquinho_4, &porquinho_5};
static const lv_img_dsc_t* REPOUSO_PIGS[] = {
    &porquinho_repouso_1, &porquinho_repouso_2, &porquinho_repouso_3,
    &porquinho_repouso_4, &porquinho_repouso_5};

// Os cinco temas da tela 11, na ordem dos seletores do design.
//
// `hex` é a IDENTIDADE do tema: é o valor gravado no banco e o que casa na
// releitura. `de`/`para` são as cores efetivamente desenhadas. Os dois diferem
// no âmbar e no coral de propósito — ver abaixo —, e mexer no `hex` faria as
// escolhas já salvas deixarem de casar com qualquer tema.
//
// Todo o texto do repouso é branco, então a cor de fundo decide a legibilidade.
// Nas cores originais do design o contraste ficava em 2,05:1 (âmbar) e 2,80:1
// (coral), bem abaixo dos 4,5:1 recomendados para texto corrido — o relógio de
// 46px ainda se lia, mas a data de 13px e os rótulos de 10px ficavam lavados.
// As duas foram escurecidas mantendo matiz, saturação e a mesma distância
// entre as pontas do gradiente. Teal segue em 3,08:1: aceitável para os
// números grandes, limítrofe para o texto pequeno.
struct TemaCor { const char* hex; uint32_t de; uint32_t para; };
static const TemaCor TEMAS[Tema::NUM_TEMAS] = {
    { "#0FA3A6", 0x0FA3A6, 0x0B8385 },   // teal   3,08:1
    { "#2563EB", 0x2E6BF3, 0x1D4ED8 },   // azul   4,65:1
    { "#7C5CFF", 0x7C5CFF, 0x5B3FE0 },   // roxo   4,35:1
    { "#FF9F1C", 0xAD6400, 0x814B00 },   // âmbar  4,57:1 (era 2,05:1)
    { "#FF6B57", 0xE81C00, 0xA8181C },   // coral  4,57:1 (era 2,80:1)
};

// O repouso do design é azul -> teal; é o que vale quando a criança ainda não
// escolheu cor (corTema vem null do banco, como no cadastro de teste).
static uint32_t s_repousoDe   = 0x1D4ED8;
static uint32_t s_repousoPara = 0x0FA3A6;

static const int CANAL_BACKLIGHT = 0;

static bool parseHex(const String& hex, uint32_t& out) {
  if (hex.length() != 7 || hex[0] != '#') return false;
  char* fim = nullptr;
  long v = strtol(hex.c_str() + 1, &fim, 16);
  if (fim == nullptr || *fim != '\0') return false;
  out = (uint32_t)v;
  return true;
}

static Fundo mk(uint32_t de, uint32_t para) {
  Fundo f;
  f.de = lv_color_hex(de);
  f.para = lv_color_hex(para);
  return f;
}

namespace Tema {

  void begin() {
    ledcSetup(CANAL_BACKLIGHT, 5000, 8);
    ledcAttachPin(PIN_BACKLIGHT, CANAL_BACKLIGHT);
    aplicarBrilho(100);
  }

  void aplicarConfig(const DeviceConfig& c) {
    int t = temaDoHex(c.corTema);
    if (t >= 0) {
      s_repousoDe = TEMAS[t].de;
      s_repousoPara = TEMAS[t].para;
    } else {
      uint32_t cor;
      if (parseHex(c.corTema, cor)) {
        // Hex fora dos cinco (veio do app): usa a cor como base e escurece a
        // outra ponta, pra continuar existindo um gradiente.
        s_repousoDe = cor;
        s_repousoPara = lv_color_to32(lv_color_darken(lv_color_hex(cor), 60)) & 0xFFFFFF;
      } else {
        s_repousoDe = 0x1D4ED8;      // sem cor definida: o azul->teal do design
        s_repousoPara = 0x0FA3A6;
      }
    }
    aplicarBrilho(c.brilho);
  }

  Fundo fundoClaro()     { return mk(0xF4F6FB, 0xF4F6FB); }
  Fundo fundoRepouso()   { return mk(s_repousoDe, s_repousoPara); }
  Fundo fundoSucesso()   { return mk(0x12A150, 0x0FA36E); }
  Fundo fundoConquista() { return mk(0xFF9F1C, 0xFF6B57); }
  Fundo fundoQuizCerto() { return mk(0x2E6BF3, 0x0FA3A6); }

  lv_color_t tinta()       { return lv_color_hex(0x15223B); }
  lv_color_t tintaSuave()  { return lv_color_hex(0x6B7A90); }
  lv_color_t linha()       { return lv_color_hex(0xE7EBF1); }
  lv_color_t branco()      { return lv_color_white(); }
  lv_color_t superficie()  { return lv_color_white(); }
  lv_color_t tileIcone()   { return lv_color_hex(0xEAF1FF); }
  lv_color_t trilho()      { return lv_color_hex(0xE1E7F0); }
  lv_color_t verde()       { return lv_color_hex(0x12A150); }
  lv_color_t verdeClaro()  { return lv_color_hex(0xE5F6EC); }
  lv_color_t ambar()       { return lv_color_hex(0xFF9F1C); }
  lv_color_t ambarEscuro() { return lv_color_hex(0xEF8A00); }
  lv_color_t ambarClaro()  { return lv_color_hex(0xFFF3DE); }
  lv_color_t azul()        { return lv_color_hex(0x2563EB); }
  lv_color_t coral()       { return lv_color_hex(0xFF6B57); }
  lv_color_t vermelho()    { return lv_color_hex(0xE5484D); }
  lv_color_t destaque()    { return lv_color_hex(s_repousoDe); }

  const lv_font_t* fRelogio()     { return &nunito_black_46; }
  const lv_font_t* fSaldo()       { return &nunito_black_38; }
  const lv_font_t* fComemoracao() { return &nunito_black_30; }
  const lv_font_t* fTitulo()      { return &nunito_black_22; }
  const lv_font_t* fEnunciado()   { return &nunito_black_18; }
  const lv_font_t* fCorpo()       { return &nunito_black_15; }
  const lv_font_t* fSecundario()  { return &nunito_black_13; }
  const lv_font_t* fRotulo()      { return &nunito_black_10; }

  const lv_img_dsc_t* mascoteRepouso(int id) {
    int i = id - 1;
    if (i < 0 || i >= 5) i = 0;
    return REPOUSO_PIGS[i];
  }

  const lv_img_dsc_t* mascoteConfig(int id) {
    int i = id - 1;
    if (i < 0 || i >= 5) i = 0;
    return CONFIG_PIGS[i];
  }

  const char* temaHex(int i) {
    if (i < 0 || i >= NUM_TEMAS) i = 0;
    return TEMAS[i].hex;
  }

  lv_color_t temaAmostra(int i) {
    if (i < 0 || i >= NUM_TEMAS) i = 0;
    return lv_color_hex(TEMAS[i].de);
  }

  int temaDoHex(const String& hex) {
    for (int i = 0; i < NUM_TEMAS; i++) {
      if (hex.equalsIgnoreCase(TEMAS[i].hex)) return i;
    }
    return -1;
  }

  void aplicarBrilho(int pct) {
    if (pct < BRILHO_MINIMO_PCT) pct = BRILHO_MINIMO_PCT;
    if (pct > 100) pct = 100;
    ledcWrite(CANAL_BACKLIGHT, (uint32_t)(pct * 255 / 100));
  }
}
