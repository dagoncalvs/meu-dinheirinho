#pragma once
#include "ui/Tela.h"
// =============================================================================
// TelaEmBreve — marcador de lugar das telas 03–11, que chegam na Fase 4.
// Existe pra que a navegação da Fase 3 possa ser exercitada de ponta a ponta:
// entrar, ver o título certo e voltar. Some quando as telas reais nascerem.
// =============================================================================
class TelaEmBreve : public Tela {
public:
  explicit TelaEmBreve(const char* titulo) : titulo_(titulo) {}

  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return titulo_; }

private:
  const char* titulo_;
};
