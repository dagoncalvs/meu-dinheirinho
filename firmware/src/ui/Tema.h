#pragma once
#include <lvgl.h>
#include "domain/Models.h"
// =============================================================================
// Tema — paleta, tipografia, mascotes e brilho, extraídos do design
// "Cofrinho Dispositivo 320x240". Os valores não são estimados: foram medidos
// no próprio arquivo do designer.
//
// A ideia central do design 2,8": as telas de CONTEÚDO são claras (fundo
// #F4F6FB, texto #15223B) e as de COMEMORAÇÃO são coloridas de ponta a ponta.
// Só a de repouso usa o gradiente do tema escolhido pela criança.
// =============================================================================

// Escada tipográfica. Tudo Nunito Black (900) — o design pede "nada de texto
// fino ou cinza-claro" e o mínimo é 13px em peso 800 para ~2,3mm de altura real.
LV_FONT_DECLARE(nunito_black_10);   // rótulos em caixa alta
LV_FONT_DECLARE(nunito_black_13);   // secundário, badges pequenos
LV_FONT_DECLARE(nunito_black_15);   // corpo, alternativas do quiz
LV_FONT_DECLARE(nunito_black_18);   // enunciado do quiz
LV_FONT_DECLARE(nunito_black_22);   // títulos de tela e botão principal
LV_FONT_DECLARE(nunito_black_30);   // comemorações
LV_FONT_DECLARE(nunito_black_38);   // saldo (só dígitos e pontuação)
LV_FONT_DECLARE(nunito_black_46);   // relógio (só dígitos e ":")

// Um fundo de tela: cor sólida quando as duas são iguais, senão gradiente
// vertical. O design usa gradientes a 160°, que o LVGL não faz — vertical é
// a aproximação mais próxima.
struct Fundo {
  lv_color_t de;
  lv_color_t para;
  bool gradiente() const { return de.full != para.full; }
};

namespace Tema {

  void begin();
  void aplicarConfig(const DeviceConfig& c);

  // ---- fundos de tela ----
  Fundo fundoClaro();        // telas de conteúdo (#F4F6FB)
  Fundo fundoRepouso();      // gradiente do tema escolhido
  Fundo fundoSucesso();      // verde: tarefa avisada, mesada
  Fundo fundoConquista();    // âmbar->coral: meta atingida
  Fundo fundoQuizCerto();    // azul->teal: acerto no quiz

  // ---- cores ----
  lv_color_t tinta();        // #15223B texto sobre claro
  lv_color_t tintaSuave();   // #6B7A90 secundário sobre claro
  lv_color_t linha();        // #E7EBF1 divisórias
  lv_color_t branco();
  lv_color_t superficie();   // #FFFFFF cartões sobre o fundo claro
  lv_color_t tileIcone();    // #EAF1FF fundo dos quadrados de ícone
  lv_color_t trilho();       // #E1E7F0 trilho da barra de progresso

  lv_color_t verde();        // #12A150 dinheiro, acerto, botão principal
  lv_color_t verdeClaro();   // #E5F6EC fundo do badge verde
  lv_color_t ambar();        // #FF9F1C
  lv_color_t ambarEscuro();  // #EF8A00 texto do alerta
  lv_color_t ambarClaro();   // #FFF3DE fundo do alerta
  lv_color_t azul();         // #2563EB
  lv_color_t coral();        // #FF6B57
  lv_color_t vermelho();     // #E5484D

  // Cor de destaque do tema atual (a "de" do gradiente de repouso).
  lv_color_t destaque();

  // ---- tipografia, pelo papel ----
  const lv_font_t* fRelogio();
  const lv_font_t* fSaldo();
  const lv_font_t* fComemoracao();
  const lv_font_t* fTitulo();
  const lv_font_t* fEnunciado();
  const lv_font_t* fCorpo();
  const lv_font_t* fSecundario();
  const lv_font_t* fRotulo();

  // ---- mascotes ----
  // Repouso: 96x80, claro, desenhado para o gradiente colorido.
  const lv_img_dsc_t* mascoteRepouso(int porquinhoId);
  // Config: 84x70, colorido, para a prévia e os seletores sobre fundo claro.
  const lv_img_dsc_t* mascoteConfig(int porquinhoId);

  // ---- temas de cor escolhíveis na tela 11 ----
  static const int NUM_TEMAS = 5;
  const char* temaHex(int indice);        // "#0FA3A6" etc.
  lv_color_t  temaAmostra(int indice);    // cor do seletor
  int         temaDoHex(const String& hex); // -1 se não for um dos cinco

  void aplicarBrilho(int pct);
}
