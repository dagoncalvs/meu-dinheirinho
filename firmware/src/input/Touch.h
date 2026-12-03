#pragma once
#include <Arduino.h>
// =============================================================================
// Touch — painel resistivo XPT2046 do CYD, em SPI próprio (HSPI; o display
// fica no VSPI). Dois níveis, como no resto do firmware:
//
//   lerRaw()  -> valores CRUS do ADC (0..4095). Só a tela de calibração usa.
//   lerTela() -> coordenadas em PIXEL já calibradas. É o que a UI consome.
//
// registrarLvgl() pluga o lerTela() no LVGL como ponteiro; a partir daí
// botões, listas e qualquer widget respondem ao toque sozinhos.
// =============================================================================

// As duas leituras cruas que definem a reta de conversão cru -> pixel.
struct TouchCalib {
  int16_t rawX1 = 0, rawY1 = 0;  // no alvo superior-esquerdo
  int16_t rawX2 = 0, rawY2 = 0;  // no alvo inferior-direito
  // O painel é nativamente retrato e o display roda pra paisagem, então o eixo
  // X do painel pode acompanhar o Y da tela. Quando `trocado`, a leitura crua
  // é invertida ANTES de virar pixel. Dois alvos em cantos OPOSTOS não
  // revelam isso — por isso a calibração usa três (ver ALVO3).
  bool    trocado = false;
  bool    valida = false;
};

namespace Touch {

  // Sobe o SPI e carrega a calibração do NVS (se houver). Chame no setup(),
  // depois do DeviceStore::begin().
  void begin();

  bool estaCalibrado();

  // Leitura crua do ADC. false = ninguém tocando (ou leitura descartada).
  bool lerRaw(uint16_t& x, uint16_t& y);

  // Leitura já convertida pra pixel (0..319, 0..239), respeitando a rotação.
  bool lerTela(int16_t& x, int16_t& y);

  // Grava a calibração no NVS e passa a usá-la na hora.
  void aplicarCalib(const TouchCalib& c);

  // Esquece a calibração — o próximo boot vai pedir os dois toques de novo.
  void limparCalib();

  // Liga/desliga o log de diagnóstico: imprime, a cada toque, o valor CRU do
  // ADC e o pixel resultante. É o que diferencia "o painel não leu" de "leu e
  // eu converti errado" — sem isso os dois defeitos parecem o mesmo.
  void definirDepuracao(bool ligado);
  bool depuracaoLigada();

  // Registra o dispositivo de entrada no LVGL. Chame depois do display.
  void registrarLvgl();

  // Onde a tela de calibração deve desenhar cada alvo. Ficam aqui (e não na
  // UI) porque a mesma constante tem que valer nos dois lados da conta.
  extern const int16_t ALVO1_X, ALVO1_Y;   // superior-esquerdo
  extern const int16_t ALVO2_X, ALVO2_Y;   // inferior-direito
  extern const int16_t ALVO3_X, ALVO3_Y;   // superior-DIREITO: fora da diagonal
}
