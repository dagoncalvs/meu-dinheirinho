#pragma once
#include "ui/Tela.h"
// =============================================================================
// TelaConfig — tela 11 do design, adaptada. O design tem apelido editável,
// prévia grande, mascote e cor; em 320×240 e SEM teclado na tela, a v1 edita
// só mascote e cor (ROADMAP §2). O apelido continua vindo do app do
// responsável, que tem teclado de verdade.
//
// `nome` nunca é enviado: a API ignora, e a criança não troca o próprio nome
// sem o responsável (Seção 5.2 da arquitetura).
// =============================================================================
class TelaConfig : public Tela {
public:
  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "config"; }

  void escolherPorquinho(int id);
  void escolherCor(int indice);
  void salvar();

private:
  void marcarSelecionados();

  lv_obj_t* tilesPorquinho_[5] = {nullptr};
  lv_obj_t* tilesCor_[Tema::NUM_TEMAS] = {nullptr};
  lv_obj_t* lblStatus_         = nullptr;
  lv_obj_t* previa_            = nullptr;
  lv_obj_t* previaMascote_     = nullptr;

  int porquinho_ = 1;
  int corIdx_    = 0;
};
