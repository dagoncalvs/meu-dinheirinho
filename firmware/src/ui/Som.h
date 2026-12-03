#pragma once
#include <Arduino.h>
// =============================================================================
// Som — avisos curtos, NÃO bloqueantes. Um `delay()` pra segurar a nota
// congelaria a tela, que é exatamente o defeito que esta fase veio corrigir.
// A nota é agendada e encerrada no tick().
//
// O volume vem do /device/config e é definido pelo responsável no app — o
// firmware só lê e obedece (Seção 4 do guia).
// =============================================================================
namespace Som {

  void begin();

  // 0–100, como vem da API. 0 silencia de verdade.
  void definirVolume(int pct);

  // Chame no loop(): encerra a nota atual e emenda a próxima da sequência.
  void tick();

  void sucesso();   // tarefa avisada, quiz certo
  void erro();      // quiz errado — grave e curto, não punitivo
  void moeda();     // dinheiro entrou (mesada)
}
