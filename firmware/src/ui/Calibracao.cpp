#include "ui/Calibracao.h"
#include "ui/Display.h"
#include "ui/Tema.h"
#include "input/Touch.h"
#include <Arduino.h>
#include <lvgl.h>

// Dois alvos bastam: a conversão cru->pixel é uma reta por eixo, e dois pontos
// definem uma reta. Em cantos opostos, que é a maior distância possível entre
// as amostras — quanto mais longe, menor o erro da inclinação.
static void moverAlvo(lv_obj_t* h, lv_obj_t* v, int16_t x, int16_t y) {
  lv_obj_set_pos(h, x - 12, y - 1);
  lv_obj_set_pos(v, x - 1,  y - 12);
}

static void capturarPonto(int16_t ax, int16_t ay, int16_t& rx, int16_t& ry,
                          lv_obj_t* h, lv_obj_t* v, lv_obj_t* dica) {
  moverAlvo(h, v, ax, ay);
  lv_label_set_text(dica, "Toque no centro da cruz");
  Display::bombear();

  uint16_t x, y;
  // 1) Espera soltar: pode já estar tocando (gesto de recalibrar, alvo anterior).
  while (Touch::lerRaw(x, y)) { Display::bombear(); delay(10); }

  // 2) Só aceita um toque que se MANTÉM: encostar e sair é ruído, não intenção.
  const int NECESSARIAS = 8;
  int n = 0; uint32_t sx = 0, sy = 0;
  while (n < NECESSARIAS) {
    if (Touch::lerRaw(x, y)) { sx += x; sy += y; n++; }
    else { n = 0; sx = sy = 0; }   // soltou no meio: recomeça a contagem
    Display::bombear();
    delay(10);
  }
  rx = (int16_t)(sx / NECESSARIAS);
  ry = (int16_t)(sy / NECESSARIAS);

  lv_label_set_text(dica, "Pode soltar");
  Display::bombear();
  while (Touch::lerRaw(x, y)) { Display::bombear(); delay(10); }
}

static void executar() {
  Serial.println("[touch] calibrando (toque nos dois alvos)");
  lv_obj_t* anterior = lv_scr_act();
  lv_obj_t* scr = lv_obj_create(NULL);
  lv_obj_clear_flag(scr, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_set_style_bg_color(scr, lv_color_hex(0x0F172A), 0);
  lv_scr_load(scr);

  lv_obj_t* titulo = lv_label_create(scr);
  lv_label_set_text(titulo, "Vamos acertar o toque");
  lv_obj_set_style_text_color(titulo, Tema::branco(), 0);
  lv_obj_set_style_text_font(titulo, Tema::fTitulo(), 0);
  lv_obj_align(titulo, LV_ALIGN_CENTER, 0, -14);

  lv_obj_t* dica = lv_label_create(scr);
  lv_label_set_text(dica, "");
  lv_obj_set_style_text_color(dica, Tema::branco(), 0);
  lv_obj_set_style_text_opa(dica, LV_OPA_70, 0);
  lv_obj_set_style_text_font(dica, Tema::fCorpo(), 0);
  lv_obj_align(dica, LV_ALIGN_CENTER, 0, 16);

  // A cruz são dois retângulos — mais barato que desenhar linhas.
  lv_obj_t* h = lv_obj_create(scr);
  lv_obj_t* v = lv_obj_create(scr);
  for (lv_obj_t* o : { h, v }) {
    lv_obj_clear_flag(o, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_set_style_bg_color(o, Tema::branco(), 0);
    lv_obj_set_style_border_width(o, 0, 0);
    lv_obj_set_style_radius(o, 0, 0);
    lv_obj_set_style_pad_all(o, 0, 0);
  }
  lv_obj_set_size(h, 25, 3);
  lv_obj_set_size(v, 3, 25);

  TouchCalib c;
  int16_t trX = 0, trY = 0;   // leitura no alvo superior-DIREITO
  capturarPonto(Touch::ALVO1_X, Touch::ALVO1_Y, c.rawX1, c.rawY1, h, v, dica);
  capturarPonto(Touch::ALVO2_X, Touch::ALVO2_Y, c.rawX2, c.rawY2, h, v, dica);
  capturarPonto(Touch::ALVO3_X, Touch::ALVO3_Y, trX,     trY,     h, v, dica);

  // ---- detecção de eixos trocados ----
  // O alvo 3 fica no canto superior-DIREITO: mesma altura do alvo 1, mesma
  // coluna do alvo 2. Então:
  //   eixos normais  -> o rawX do alvo 3 parece o do alvo 2 (mudou a coluna);
  //   eixos trocados -> o rawX do alvo 3 parece o do alvo 1 (o rawX do painel
  //                     está seguindo a LINHA, não a coluna).
  // Dois alvos em cantos opostos não distinguem os dois casos: em ambos eles
  // são diagonais e produzem a mesma reta. Daí o terceiro ponto.
  long pertoDoAlvo1 = labs((long)trX - c.rawX1);
  long pertoDoAlvo2 = labs((long)trX - c.rawX2);
  c.trocado = pertoDoAlvo1 < pertoDoAlvo2;

  if (c.trocado) {
    // Grava já na convenção da TELA: a partir daqui rawX1/rawX2 são o eixo
    // horizontal da tela, e o Touch só precisa trocar a leitura ao vivo.
    int16_t t;
    t = c.rawX1; c.rawX1 = c.rawY1; c.rawY1 = t;
    t = c.rawX2; c.rawX2 = c.rawY2; c.rawY2 = t;
  }
  Serial.printf("[touch] alvo3=(%d,%d) dist1=%ld dist2=%ld -> eixos %s\n",
                trX, trY, pertoDoAlvo1, pertoDoAlvo2,
                c.trocado ? "TROCADOS" : "normais");

  Touch::aplicarCalib(c);

  lv_scr_load(anterior);
  Display::bombear();   // deixa o LVGL efetivar a troca antes de apagar
  lv_obj_del(scr);
}

namespace Calibracao {

  void executarSePreciso() {
    // Janela curta (não instantânea) pra não exigir timing perfeito de quem
    // está segurando o dedo; sai na hora assim que detecta o toque.
    if (Touch::estaCalibrado()) {
      uint16_t rx, ry;
      uint32_t limite = millis() + 600;
      while (millis() < limite) {
        if (Touch::lerRaw(rx, ry)) {
          Serial.println("[touch] dedo na tela durante o boot -> recalibrar");
          Touch::limparCalib();
          break;
        }
        delay(10);
      }
    }
    if (!Touch::estaCalibrado()) executar();
  }
}
