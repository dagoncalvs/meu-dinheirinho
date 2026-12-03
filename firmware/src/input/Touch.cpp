#include "input/Touch.h"
#include "config.h"
#include "storage/DeviceStore.h"
#include <SPI.h>
#include <lvgl.h>

// -----------------------------------------------------------------------------
// Comandos do XPT2046 (12 bits, modo diferencial).
//   0xD1 = eixo X, ADC ligado (PD=01)
//   0x91 = eixo Y, ADC ligado (PD=01)
//   0xD0 = PD=00: desliga o ADC e REABILITA o pino IRQ.
// A última leitura da rajada tem que ser com PD=00, senão o IRQ fica mudo e o
// próximo toque nunca é detectado.
// -----------------------------------------------------------------------------
static const uint8_t CMD_X        = 0xD1;
static const uint8_t CMD_Y        = 0x91;
static const uint8_t CMD_POWERDOWN = 0xD0;

// Leituras encostadas nos extremos da escala não são toque — são o painel
// flutuando (contato ruim, ruído). Descartar evita cliques fantasma no canto.
static const uint16_t RAW_MIN = 100;
static const uint16_t RAW_MAX = 4000;

// O display fica no VSPI (default do TFT_eSPI); o touch usa o outro barramento.
static SPIClass s_spi(HSPI);
static TouchCalib s_cal;
static bool s_debug = false;

namespace Touch {
  // Alvos afastados ~20px das bordas: perto demais da borda o painel resistivo
  // é menos linear e estragaria a reta de conversão.
  const int16_t ALVO1_X = 20,          ALVO1_Y = 20;
  const int16_t ALVO2_X = SCR_W - 20,  ALVO2_Y = SCR_H - 20;
  // Fora da diagonal de propósito: é o único jeito de distinguir um painel com
  // eixos trocados de um normal. Nos dois casos, TL e BR continuam sendo
  // cantos opostos e produzem a MESMA reta — a diferença só aparece aqui.
  const int16_t ALVO3_X = SCR_W - 20,  ALVO3_Y = 20;
}

// Uma conversão do ADC: manda o comando, lê 16 bits, fica com os 12 de cima.
static uint16_t lerCanal(uint8_t cmd) {
  s_spi.transfer(cmd);
  uint8_t hi = s_spi.transfer(0x00);
  uint8_t lo = s_spi.transfer(0x00);
  return (uint16_t)(((uint16_t)hi << 8 | lo) >> 3);
}

static void ordenar(uint16_t* v, int n) {
  for (int i = 1; i < n; i++) {           // insertion sort: n = 7, é de graça
    uint16_t k = v[i];
    int j = i - 1;
    while (j >= 0 && v[j] > k) { v[j + 1] = v[j]; j--; }
    v[j + 1] = k;
  }
}

// Converte um valor cru na coordenada de tela, pela reta definida pelos dois
// alvos da calibração. A inclinação pode ser NEGATIVA — é o que resolve
// sozinho os eixos invertidos do painel em relação à rotação do display.
static int16_t mapear(int32_t raw, int32_t raw1, int32_t raw2,
                      int32_t tela1, int32_t tela2, int32_t limite) {
  if (raw2 == raw1) return (int16_t)tela1;          // calibração degenerada
  int32_t v = tela1 + (raw - raw1) * (tela2 - tela1) / (raw2 - raw1);
  if (v < 0) v = 0;
  if (v > limite) v = limite;
  return (int16_t)v;
}

namespace Touch {

  void begin() {
    pinMode(TOUCH_CS, OUTPUT);
    digitalWrite(TOUCH_CS, HIGH);
    pinMode(TOUCH_IRQ, INPUT);   // GPIO36 é só entrada; o pull-up é da placa
    s_spi.begin(TOUCH_CLK, TOUCH_MISO, TOUCH_MOSI, TOUCH_CS);

    int16_t x1, y1, x2, y2;
    bool trocado = false;
    if (DeviceStore::getCalibTouch(x1, y1, x2, y2, trocado)) {
      s_cal.rawX1 = x1; s_cal.rawY1 = y1;
      s_cal.rawX2 = x2; s_cal.rawY2 = y2;
      s_cal.trocado = trocado;
      s_cal.valida = true;
      Serial.printf("[touch] calibracao do NVS: (%d,%d)-(%d,%d) eixos%s\n",
                    x1, y1, x2, y2, trocado ? " TROCADOS" : " normais");
    } else {
      Serial.println("[touch] sem calibracao gravada");
    }
  }

  bool estaCalibrado() { return s_cal.valida; }

  bool lerRaw(uint16_t& x, uint16_t& y) {
    if (digitalRead(TOUCH_IRQ) == HIGH) return false;   // ninguém encostando

    uint16_t xs[TOUCH_AMOSTRAS], ys[TOUCH_AMOSTRAS];
    s_spi.beginTransaction(SPISettings(TOUCH_SPI_HZ, MSBFIRST, SPI_MODE0));
    digitalWrite(TOUCH_CS, LOW);
    for (int i = 0; i < TOUCH_AMOSTRAS; i++) {
      ys[i] = lerCanal(CMD_Y);
      xs[i] = lerCanal(CMD_X);
    }
    lerCanal(CMD_POWERDOWN);   // devolve o IRQ pro próximo toque
    digitalWrite(TOUCH_CS, HIGH);
    s_spi.endTransaction();

    ordenar(xs, TOUCH_AMOSTRAS);
    ordenar(ys, TOUCH_AMOSTRAS);
    x = xs[TOUCH_AMOSTRAS / 2];
    y = ys[TOUCH_AMOSTRAS / 2];

    if (x < RAW_MIN || x > RAW_MAX || y < RAW_MIN || y > RAW_MAX) return false;
    return true;
  }

  void definirDepuracao(bool ligado) {
    s_debug = ligado;
    Serial.printf("[touch] depuracao %s\n", ligado ? "LIGADA" : "desligada");
    if (ligado) {
      Serial.printf("[touch] calib TL=(%d,%d) BR=(%d,%d) eixos%s\n",
                    s_cal.rawX1, s_cal.rawY1, s_cal.rawX2, s_cal.rawY2,
                    s_cal.trocado ? " TROCADOS" : " normais");
    }
  }

  bool depuracaoLigada() { return s_debug; }

  bool lerTela(int16_t& x, int16_t& y) {
    if (!s_cal.valida) return false;
    uint16_t rx, ry;
    if (!lerRaw(rx, ry)) return false;
    // A troca acontece ANTES do mapeamento, e a calibração já foi gravada
    // nessa mesma convenção — daqui pra frente rx é sempre o eixo da TELA.
    if (s_cal.trocado) { uint16_t t = rx; rx = ry; ry = t; }
    x = mapear(rx, s_cal.rawX1, s_cal.rawX2, ALVO1_X, ALVO2_X, SCR_W - 1);
    y = mapear(ry, s_cal.rawY1, s_cal.rawY2, ALVO1_Y, ALVO2_Y, SCR_H - 1);

    // Limitado a um log a cada 250ms: o LVGL lê o ponteiro dezenas de vezes
    // por segundo e um print por leitura afogaria o monitor.
    if (s_debug) {
      static uint32_t ultimoLog = 0;
      if (millis() - ultimoLog >= 250) {
        ultimoLog = millis();
        Serial.printf("[touch] cru=(%4u,%4u) -> tela=(%3d,%3d)\n", rx, ry, x, y);
      }
    }
    return true;
  }

  void aplicarCalib(const TouchCalib& c) {
    s_cal = c;
    s_cal.valida = true;
    DeviceStore::setCalibTouch(c.rawX1, c.rawY1, c.rawX2, c.rawY2, c.trocado);
    Serial.printf("[touch] calibracao gravada: (%d,%d)-(%d,%d) eixos%s\n",
                  c.rawX1, c.rawY1, c.rawX2, c.rawY2,
                  c.trocado ? " TROCADOS" : " normais");
  }

  void limparCalib() {
    s_cal.valida = false;
    DeviceStore::clearCalibTouch();
  }

  // ---- ponte pro LVGL ----
  static lv_indev_drv_t s_indev_drv;

  // Leituras válidas seguidas antes de admitir que o dedo encostou. A PRIMEIRA
  // leitura após o contato é a pior — o painel ainda está assentando — e é
  // justamente ela que o LVGL usaria pra escolher o widget do clique.
  static const int CONFIRMAR_PRESSAO = 2;

  // Leituras vazias seguidas antes de admitir que soltou. O PENIRQ oscila
  // durante o contato; sem isso, um soluço vira "soltou e apertou de novo" —
  // que o LVGL interpreta como clique fantasma ou cancela o clique em curso.
  static const int CONFIRMAR_SOLTURA = 3;

  // O LVGL lê o ponteiro por temporizador. 30ms (o padrão) dá 2 ou 3 leituras
  // num toque curto de criança; 15ms dobra isso sem custo perceptível.
  static const uint32_t PERIODO_LEITURA_MS = 15;

  static void lvglRead(lv_indev_drv_t*, lv_indev_data_t* data) {
    // O LVGL decide o widget do clique pelo ponto do PRESS e confere no
    // release — por isso o último ponto bom é mantido nos dois casos.
    static int16_t ultX = 0, ultY = 0;
    static int  amostras = 0;    // leituras boas DESTE contato (não precisam ser seguidas)
    static int  ausencias = 0;   // leituras vazias SEGUIDAS
    static bool pressionado = false;

    int16_t x, y;
    if (lerTela(x, y)) {
      ausencias = 0;
      amostras++;
      // A 1a leitura do contato é descartada (painel assentando); da 2a em
      // diante o ponto vale, e é aí que o toque começa pro LVGL.
      if (amostras >= CONFIRMAR_PRESSAO) {
        pressionado = true;
        ultX = x; ultY = y;
      }
    } else if (++ausencias >= CONFIRMAR_SOLTURA) {
      // O contato só termina após ausências SEGUIDAS. `amostras` é zerado
      // aqui, e NÃO a cada leitura vazia: o PENIRQ oscila durante o toque, e
      // zerar no meio faria o contador nunca chegar a 2 — o toque não
      // registraria nunca.
      pressionado = false;
      amostras = 0;
    }

    data->state = pressionado ? LV_INDEV_STATE_PRESSED : LV_INDEV_STATE_RELEASED;
    data->point.x = ultX;
    data->point.y = ultY;
  }

  void registrarLvgl() {
    lv_indev_drv_init(&s_indev_drv);
    s_indev_drv.type    = LV_INDEV_TYPE_POINTER;
    s_indev_drv.read_cb = lvglRead;
    lv_indev_drv_register(&s_indev_drv);
    // O registro cria o temporizador de leitura dentro do PRÓPRIO driver.
    if (s_indev_drv.read_timer) {
      lv_timer_set_period(s_indev_drv.read_timer, PERIODO_LEITURA_MS);
    }
  }
}
