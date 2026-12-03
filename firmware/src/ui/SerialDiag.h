#pragma once
// =============================================================================
// SerialDiag — ANDAIME da Fase 2. Exercita os endpoints /device/* pelo Serial
// Monitor, antes de existir tela pra eles. Some na Fase 4, quando as telas
// 02–10 passarem a ser a forma de chegar nesses dados.
//
// Mora em ui/ porque é exatamente isso: uma interface de usuário, só que o
// "display" é o Serial Monitor e o "touch" é o teclado.
//
// AVISO: cada comando faz uma chamada HTTP BLOQUEANTE (até HTTP_TIMEOUT_MS).
// O LVGL congela nesse intervalo. Aceitável numa ferramenta de bancada; é a
// Fase 5 que torna as chamadas não-bloqueantes.
// =============================================================================
namespace SerialDiag {

  // Imprime o menu de comandos. Chame no fim do setup().
  void ajuda();

  // Lê uma tecla (se houver) e executa o comando. Chame no loop().
  void tick();
}
