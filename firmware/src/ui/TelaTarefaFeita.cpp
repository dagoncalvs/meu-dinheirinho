#include "ui/TelaTarefaFeita.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Formato.h"
#include "ui/Som.h"
#include "app/Sessao.h"

void TelaTarefaFeita::construir(lv_obj_t* raiz) {
  Som::sucesso();

  const String& nome = Sessao::config().nome;

  Widgets::Comemoracao c;
  c.emblema       = "R$";
  c.fEmblema      = Tema::fTitulo();
  c.corEmblemaBg  = Tema::ambar();
  c.corEmblemaFg  = Tema::branco();
  c.titulo        = nome.length() ? (String("Boa, ") + nome + "!") : String("Boa!");
  // O design diz "Você ganhou +R$ 2,00 / Novo saldo: R$ 130,50". Aqui isso
  // seria MENTIRA: POST /device/tarefas/{id}/concluir não credita nada — só
  // avisa o responsável, que credita depois de conferir. Mostrar saldo novo
  // ensinaria que apertar o botão cria dinheiro, e o valor "voltaria atrás"
  // no próximo refresh.
  // Primeira pessoa, e "seus pais" explícito: no teste de campo a criança não
  // ligou o "avisamos"/"confirmarem" a ninguém em particular. Sem sujeito claro
  // a tela não ensina QUEM decide — que é justamente o ponto da mediação.
  c.apoio         = "Avisei que você fez!";
  c.pilula        = String("Quando seus pais confirmarem: +") + Formato::reais(tarefa_.valorCentavos);
  c.pilulaBranca  = true;
  c.corPilulaTexto = Tema::verde();

  Widgets::comemoracao(raiz, c);
}
