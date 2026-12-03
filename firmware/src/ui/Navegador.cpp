#include "ui/Navegador.h"
#include "ui/Tema.h"
#include "config.h"
#include <Arduino.h>

// 4 níveis cobrem o fluxo mais fundo do design (repouso > menu > tarefa >
// tarefa concluída). Estourar não é erro do usuário, é bug de navegação —
// por isso avisa no log em vez de falhar em silêncio.
static const int MAX_PILHA = 4;

static Tela* s_pilha[MAX_PILHA];
static int   s_topo = -1;

// Monta a tela numa raiz nova e descarta a anterior. O auto_del do
// lv_scr_load_anim cuida de apagar a tela velha na hora certa — apagar na mão
// logo depois do load é uma corrida conhecida do LVGL.
static void montar(Tela* t) {
  lv_obj_t* raiz = lv_obj_create(NULL);
  lv_obj_clear_flag(raiz, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_set_style_border_width(raiz, 0, 0);
  lv_obj_set_style_pad_all(raiz, 0, 0);

  // Cada tela declara o próprio fundo. O LVGL só faz gradiente vertical ou
  // horizontal; o design usa 160°, e vertical é a aproximação mais próxima.
  Fundo f = t->fundo();
  lv_obj_set_style_bg_color(raiz, f.de, 0);
  if (f.gradiente()) {
    lv_obj_set_style_bg_grad_color(raiz, f.para, 0);
    lv_obj_set_style_bg_grad_dir(raiz, LV_GRAD_DIR_VER, 0);
  }

  t->construir(raiz);
  lv_scr_load_anim(raiz, LV_SCR_LOAD_ANIM_NONE, 0, 0, /*auto_del=*/true);
  Serial.printf("[nav] -> %s\n", t->nome());
}

// ---------------------------------------------------------------------------
// Navegação PEDIDA x EXECUTADA.
//
// Quase todo ir()/voltar() nasce dentro de um callback de clique do LVGL — e
// trocar de tela ali é proibido: com tempo 0, lv_scr_load_anim() chama
// lv_obj_del(tela_antiga) de forma SÍNCRONA (lv_disp.c). A tela antiga é dona
// do botão que está despachando o evento naquele instante, então apagá-la é
// use-after-free — o firmware reinicia, e de forma intermitente.
//
// Por isso o pedido é só anotado; quem troca de verdade é o tick(), que roda
// no loop(), fora do despacho de eventos.
// ---------------------------------------------------------------------------
enum class Pedido { Nenhum, Ir, IrDoZero, Voltar, Inicio };
static Pedido s_pedido  = Pedido::Nenhum;
static Tela*  s_destino = nullptr;

static void executarIr(Tela* destino) {
  if (!destino) return;
  if (s_topo + 1 >= MAX_PILHA) {
    Serial.println("[nav] pilha cheia — navegacao ignorada");
    return;
  }
  s_pilha[++s_topo] = destino;
  montar(destino);
}

namespace Navegador {

  // begin() é chamado do setup(), não de um callback: pode montar na hora.
  void begin(Tela* raiz) {
    s_topo = 0;
    s_pilha[0] = raiz;
    s_pedido = Pedido::Nenhum;
    montar(raiz);
  }

  void ir(Tela* destino) { s_pedido = Pedido::Ir; s_destino = destino; }
  void irDoZero(Tela* destino) { s_pedido = Pedido::IrDoZero; s_destino = destino; }
  void voltar()          { s_pedido = Pedido::Voltar; }
  void voltarAoInicio()  { s_pedido = Pedido::Inicio; }

  Tela* atual() { return s_topo >= 0 ? s_pilha[s_topo] : nullptr; }

  bool temPedidoPendente() { return s_pedido != Pedido::Nenhum; }

  void tick() {
    if (s_topo < 0) return;

    if (s_pedido != Pedido::Nenhum) {
      Pedido p = s_pedido;
      s_pedido = Pedido::Nenhum;      // limpa ANTES: montar() pode pedir outra
      switch (p) {
        case Pedido::Ir:     executarIr(s_destino); break;
        case Pedido::IrDoZero: s_topo = 0; executarIr(s_destino); break;
        case Pedido::Voltar: if (s_topo > 0) montar(s_pilha[--s_topo]); break;
        case Pedido::Inicio: if (s_topo > 0) { s_topo = 0; montar(s_pilha[0]); } break;
        default: break;
      }
      return;   // a tela mudou; o atualizar() fica pro próximo tick
    }

    // O próprio LVGL já mede o tempo desde o último evento de entrada — não
    // precisamos instrumentar o Touch pra isso.
    if (s_topo > 0 && !s_pilha[s_topo]->fixa() &&
        lv_disp_get_inactive_time(NULL) > TIMEOUT_TELA_MS) {
      Serial.println("[nav] inatividade -> repouso");
      s_topo = 0;
      montar(s_pilha[0]);
      return;
    }

    s_pilha[s_topo]->atualizar();
  }
}
