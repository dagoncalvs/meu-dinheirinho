#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaMetaAtingida — tela 06 do design: comemoração de ponta a ponta em
// âmbar->coral. Não é "detalhe da meta" (isso é a tela 05, em TelaMetas): é o
// momento de conquista, aberto ao tocar numa meta já atingida.
// =============================================================================
class TelaMetaAtingida : public Tela {
public:
  void definirMeta(const Meta& m) { meta_ = m; }

  Fundo fundo() const override { return Tema::fundoConquista(); }
  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "meta-atingida"; }

private:
  Meta meta_;
};
