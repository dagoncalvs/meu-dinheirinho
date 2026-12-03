#include "ui/TelaQuizResultado.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Formato.h"
#include "ui/Som.h"

void TelaQuizResultado::construir(lv_obj_t* raiz) {
  if (resultado_.acertou) Som::sucesso(); else Som::erro();

  Widgets::Comemoracao c;
  c.emblema      = resultado_.acertou ? LV_SYMBOL_OK : LV_SYMBOL_REFRESH;
  c.fEmblema     = nullptr;
  c.corEmblemaBg = Tema::branco();
  c.corEmblemaFg = resultado_.acertou ? Tema::verde() : Tema::azul();
  c.titulo       = resultado_.acertou ? "Acertou!" : "Quase!";
  c.apoio        = resultado_.explicacao;   // vem nos dois casos; pode ser vazia

  // Só anuncia valor quando a API confirmou que recompensou. Acertar de novo
  // uma pergunta já paga devolve acertou=true com recompensada=false (regra
  // anti-farm) — anunciar "+R$" ali seria dinheiro que não existe.
  if (resultado_.recompensada) {
    c.pilula         = String("+") + Formato::reais(recompensa_);
    c.pilulaBranca   = true;
    c.corPilulaTexto = Tema::verde();
  } else if (resultado_.acertou) {
    c.pilula = "Essa você já tinha ganhado";
  }

  Widgets::comemoracao(raiz, c);
}
