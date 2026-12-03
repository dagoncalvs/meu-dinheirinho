#include "ui/TelaMetaAtingida.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Formato.h"
#include "ui/Som.h"
#include "app/Sessao.h"

void TelaMetaAtingida::construir(lv_obj_t* raiz) {
  Som::sucesso();
  const String& n = Sessao::config().nome;

  Widgets::Comemoracao c;
  // O design usa um troféu. As fontes embarcadas são Latin-1 e o LVGL não tem
  // símbolo de troféu — fica o "OK" até o ícone virar imagem embarcada.
  c.emblema        = LV_SYMBOL_OK;
  c.fEmblema       = nullptr;             // símbolo: fonte embutida do LVGL
  c.corEmblemaBg   = Tema::branco();
  c.corEmblemaFg   = Tema::ambarEscuro();
  c.titulo         = "Você conseguiu!";
  c.apoio          = meta_.descricao + " · " + Formato::reais(meta_.valorAlvoCentavos);
  c.pilula         = n.length() ? (String("Parabéns, ") + n + "!") : String("Parabéns!");
  c.pilulaBranca   = true;
  c.corPilulaTexto = Tema::ambarEscuro();

  Widgets::comemoracao(raiz, c);
}
