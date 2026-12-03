#pragma once
// =============================================================================
// Display — TFT_eSPI + LVGL num lugar só. Ninguém mais no firmware fala com o
// TFT_eSPI diretamente.
// =============================================================================
namespace Display {

  // Liga o painel, o LVGL e o backlight. Chame antes de qualquer tela.
  void begin();

  // "Bombeia" o LVGL: avança o relógio interno e processa timers/animações.
  // Precisa ser chamado tanto pelo loop() quanto por fluxos que rodam FORA
  // dele (a calibração, por exemplo) — sem isso a tela congela.
  void bombear();
}
