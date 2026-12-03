#pragma once
// =============================================================================
// Calibracao — os dois toques que ensinam o firmware a converter as leituras
// do painel resistivo em pixels. Roda dentro do setup(), antes de existir
// navegação: por isso é um fluxo bloqueante, e não uma Tela.
// =============================================================================
namespace Calibracao {

  // Calibra se ainda não houver calibração no NVS, ou se o dedo estiver na
  // tela durante o boot (gesto de recalibrar). Caso contrário, não faz nada.
  void executarSePreciso();
}
