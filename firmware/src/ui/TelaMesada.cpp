#include "ui/TelaMesada.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Formato.h"
#include "ui/Som.h"

void TelaMesada::construir(lv_obj_t* raiz) {
  Som::moeda();

  Widgets::Comemoracao c;
  c.emblema      = "R$";
  c.fEmblema     = Tema::fTitulo();
  c.corEmblemaBg = Tema::ambar();
  c.corEmblemaFg = Tema::branco();
  c.titulo       = descricao_.length() ? descricao_ : String("Você recebeu!");
  // Aqui o "novo saldo" é VERDADE: o depósito já está no ledger (foi lido do
  // extrato). Diferente da tela de tarefa, onde nada foi creditado ainda.
  c.apoio        = String("Novo saldo: ") + Formato::reais(saldo_);
  c.pilula       = String("+") + Formato::reais(valor_);
  c.pilulaBranca = true;
  c.corPilulaTexto = Tema::verde();

  Widgets::comemoracao(raiz, c);
}
