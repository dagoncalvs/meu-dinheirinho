#pragma once
#include "ui/Tela.h"
#include "ui/TelaQuizResultado.h"
#include "ui/TelaEnsinamento.h"
#include "domain/Models.h"
// =============================================================================
// TelaQuiz — tela 07 do design. Posições FIXAS e nada rola: o orçamento de
// cada região é medido em pixel e o catálogo é validado contra ele.
//
// A alternativa correta NUNCA chega aqui — quem decide é a API.
// =============================================================================
class TelaQuiz : public Tela {
public:
  void definirDestino(TelaQuizResultado* r) { resultado_ = r; }
  /** Opcional: sem ela, o quiz segue indo direto à pergunta. */
  void definirEnsinamento(TelaEnsinamento* e) { ensinamento_ = e; }

  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "quiz"; }

  void responder(int indice);

private:
  void carregar();
  void montar();

  TelaQuizResultado* resultado_ = nullptr;
  TelaEnsinamento* ensinamento_ = nullptr;

  lv_obj_t* conteudo_ = nullptr;
  lv_obj_t* cabecalho_ = nullptr;
  lv_obj_t* recompensa_ = nullptr;

  QuizPergunta pergunta_;
  bool temPergunta_ = false;
  bool carregado_ = false;
  bool ensinamentoMostrado_ = false;  // um ensinamento por pergunta sorteada
  bool preservarEstado_ = false;      // voltando do ensinamento: não rebuscar
  String motivo_;          // por que não há pergunta (403/404/erro)
};
