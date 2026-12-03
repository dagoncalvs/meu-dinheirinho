#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaEnsinamento — o texto que ENSINA, mostrado ANTES da pergunta.
//
// POR QUE ELA EXISTE
// No primeiro teste de campo a conclusão foi direta: "apenas dizer acertou ou
// errou não ensina nada". Dizer o certo DEPOIS do erro chega tarde, porque a
// criança já escolheu no escuro. Aqui o conteúdo vem primeiro e a pergunta
// passa a ser verificação do que acabou de ser lido.
//
// POR QUE PAGINADA, E NÃO ROLÁVEL
// A tela de quiz rolava, e no touch resistivo de 320x240 rolar vira toque
// acidental: a criança arrasta o dedo para ler e acaba respondendo. Aqui o
// texto é quebrado em blocos que CABEM, e ela avança por botão. Sem pressa e
// sem risco — o repouso por inatividade é de 3 minutos justamente para quem
// está aprendendo a ler.
//
// O texto já vem paginado do back-end, medido em pixel contra esta fonte.
// =============================================================================
class TelaEnsinamento : public Tela {
public:
  /** Recebe o conteúdo antes de entrar. Zera a paginação. */
  void definirConteudo(const QuizPergunta& p);

  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "ensinamento"; }

  /** Chamados pelos botões. Públicos porque o callback do LVGL é estático. */
  void avancar();
  void voltarPagina();

private:
  void montar();

  lv_obj_t* raiz_ = nullptr;
  lv_obj_t* corpo_ = nullptr;      // container do conteúdo que troca por página
  String titulo_;
  String paginas_[4];
  int numPaginas_ = 0;
  int pagina_ = 0;
};
