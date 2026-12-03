#pragma once
#include "ui/Ui.h"
// =============================================================================
// SerialUi — implementação de Ui que "desenha" no Serial Monitor.
// Serve pra desenvolver toda a lógica ANTES de ter display físico.
// =============================================================================
class SerialUi : public Ui {
public:
  void begin() override;
  void mostrarSaldo(const Saldo& s) override;
  void mostrarMetas(const Meta* metas, size_t qtd) override;
  void mostrarQuiz(const QuizPergunta& p) override;
  void mostrarResultadoQuiz(const QuizResultado& r) override;
  void mostrarErro(ApiStatus status, const char* contexto) override;
  void mostrarConectando() override;

  // Helper de formatação: 1550 -> "R$ 15,50". Útil também pro futuro display.
  static String formatarReais(long centavos);
};
