#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaQuizResultado — tela 08 do design, também no caso de erro.
// A `explicacao` vem da API tanto no acerto quanto no erro: ela é pedagógica,
// não prêmio. Quando vier vazia, a área simplesmente não aparece.
// =============================================================================
class TelaQuizResultado : public Tela {
public:
  void definirResultado(const QuizResultado& r, long recompensaCentavos) {
    resultado_ = r;
    recompensa_ = recompensaCentavos;
  }

  // Acerto usa o azul->teal do design (tela 08). Erro NÃO vira tela vermelha:
  // o quiz é pedagógico, e a explicação vem nos dois casos.
  Fundo fundo() const override {
    return resultado_.acertou ? Tema::fundoQuizCerto() : Tema::fundoRepouso();
  }
  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "quiz-resultado"; }

private:
  QuizResultado resultado_;
  long recompensa_ = 0;
};
