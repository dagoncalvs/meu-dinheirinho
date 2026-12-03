#pragma once
#include <Arduino.h>
// =============================================================================
// Formato — centavos viram texto aqui, e só aqui. A API nunca formata dinheiro
// (Seção 4 do guia); ter uma única função evita que uma tela mostre
// "R$ 1234,50" e a vizinha "R$ 1.234,50".
// =============================================================================
namespace Formato {

  // 128450 -> "R$ 1.234,50". Negativos viram "R$ -1.234,50".
  String reais(long centavos);
}
