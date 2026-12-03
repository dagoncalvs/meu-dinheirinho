#include "ui/Som.h"
#include "config.h"

// Canal 1: o 0 é do backlight (ver Tema.cpp).
static const int CANAL = 1;
static const int MAX_NOTAS = 3;

struct Nota { uint32_t freq; uint16_t ms; };

static Nota    s_seq[MAX_NOTAS];
static int     s_qtd = 0;
static int     s_atual = -1;
static uint32_t s_fimNota = 0;
static int     s_volume = 50;

static void iniciarNota(const Nota& n) {
  ledcWriteTone(CANAL, n.freq);
  // ledcWriteTone deixa o duty em 50%. Reduzi-lo abaixa o volume percebido;
  // é grosseiro, mas é o que dá pra fazer sem um DAC.
  ledcWrite(CANAL, (uint32_t)(128 * s_volume / 100));
  s_fimNota = millis() + n.ms;
}

static void silenciar() {
  ledcWriteTone(CANAL, 0);
  ledcWrite(CANAL, 0);
}

static void tocar(const Nota* notas, int qtd) {
  if (s_volume <= 0) return;   // volume 0 = silêncio de verdade
  s_qtd = qtd < MAX_NOTAS ? qtd : MAX_NOTAS;
  for (int i = 0; i < s_qtd; i++) s_seq[i] = notas[i];
  s_atual = 0;
  iniciarNota(s_seq[0]);
}

namespace Som {

  void begin() {
    ledcSetup(CANAL, 2000, 8);
    ledcAttachPin(PIN_BUZZER, CANAL);
    silenciar();
  }

  void definirVolume(int pct) {
    s_volume = pct < 0 ? 0 : (pct > 100 ? 100 : pct);
  }

  void tick() {
    if (s_atual < 0) return;
    if ((int32_t)(millis() - s_fimNota) < 0) return;

    s_atual++;
    if (s_atual >= s_qtd) { s_atual = -1; silenciar(); return; }
    iniciarNota(s_seq[s_atual]);
  }

  void sucesso() {
    static const Nota n[] = { {880, 90}, {1319, 130} };   // lá -> mi, subindo
    tocar(n, 2);
  }

  void erro() {
    static const Nota n[] = { {330, 160} };               // curto e grave
    tocar(n, 1);
  }

  void moeda() {
    static const Nota n[] = { {1047, 70}, {1568, 70}, {2093, 120} };
    tocar(n, 3);
  }
}
