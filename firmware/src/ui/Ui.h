#pragma once
#include "domain/Models.h"
// =============================================================================
// Ui — INTERFACE abstrata da "tela". Hoje a implementação escreve no Serial
// Monitor (SerialUi). Quando o display físico chegar (OLED/TFT), basta criar
// uma nova classe (ex.: OledUi) que implemente esta mesma interface — nada no
// resto do firmware muda. É a fronteira entre "lógica" e "hardware de tela".
//
// A conversão centavos -> "R$ 15,50" acontece DENTRO da UI (o guia diz: a API
// nunca formata dinheiro; o firmware sim).
// =============================================================================
class Ui {
public:
  virtual ~Ui() {}

  virtual void begin() = 0;

  virtual void mostrarSaldo(const Saldo& s) = 0;
  virtual void mostrarMetas(const Meta* metas, size_t qtd) = 0;
  virtual void mostrarQuiz(const QuizPergunta& p) = 0;
  virtual void mostrarResultadoQuiz(const QuizResultado& r) = 0;

  // Estados que não são "dado de tela", mas precisam de feedback visível:
  virtual void mostrarErro(ApiStatus status, const char* contexto) = 0;
  virtual void mostrarConectando() = 0;
};
