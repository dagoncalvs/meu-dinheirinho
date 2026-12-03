#pragma once
#include "ui/Tela.h"
#include "ui/TelaTarefaFeita.h"
#include "domain/Models.h"
// =============================================================================
// TelaTarefas — tela 03 do design 320x240.
//
// O design mostra UMA tarefa por vez, com pontinhos de paginação no topo — não
// uma lista rolável (era o que eu tinha feito lendo o design de 4,3"). A troca
// é por ARRASTO lateral, que é o gesto que os pontinhos anunciam; os próprios
// pontinhos também são tocáveis, porque arrastar num painel resistivo não é
// garantido.
// =============================================================================
class TelaTarefas : public Tela {
public:
  static const size_t MAX = 8;

  void definirDestino(TelaTarefaFeita* t) { feita_ = t; }

  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "tarefas"; }

  void concluir();          // "Já fiz!" na tarefa visível
  void irPara(int indice);  // pontinho tocado ou arrasto

private:
  void carregar();
  void montarConteudo();
  void montarPontos();

  TelaTarefaFeita* feita_ = nullptr;

  lv_obj_t* conteudo_ = nullptr;
  lv_obj_t* pontos_   = nullptr;

  Tarefa tarefas_[MAX];
  size_t qtd_ = 0;
  int    atual_ = 0;
  bool   carregado_ = false;
  bool   remontar_  = false;
};
