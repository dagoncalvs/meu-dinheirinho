#include "ui/Display.h"
#include "ui/Tema.h"
#include "config.h"
#include <Arduino.h>
#include <lvgl.h>
#include <TFT_eSPI.h>

static TFT_eSPI tft = TFT_eSPI();
static lv_disp_draw_buf_t draw_buf;
// 20 linhas de buffer. Mais seria mais rápido, mas RAM aqui é cara e o
// gargalo real do CYD é o SPI, não o número de flushes.
static lv_color_t buf1[SCR_W * 20];
static uint32_t ultimoTick = 0;

static void flush(lv_disp_drv_t* disp, const lv_area_t* area, lv_color_t* cores) {
  uint32_t w = area->x2 - area->x1 + 1, h = area->y2 - area->y1 + 1;
  tft.startWrite();
  tft.setAddrWindow(area->x1, area->y1, w, h);
  tft.pushColors((uint16_t*)&cores->full, w * h, true);
  tft.endWrite();
  lv_disp_flush_ready(disp);
}

namespace Display {

  void begin() {
    Tema::begin();          // backlight em PWM antes de acender qualquer coisa

    tft.init();
    tft.setRotation(1);     // paisagem 320x240 (ver SCR_W/SCR_H no config.h)
    tft.invertDisplay(false);
    tft.fillScreen(TFT_BLACK);

    lv_init();
    lv_disp_draw_buf_init(&draw_buf, buf1, NULL, SCR_W * 20);
    static lv_disp_drv_t drv;
    lv_disp_drv_init(&drv);
    drv.hor_res  = SCR_W;
    drv.ver_res  = SCR_H;
    drv.flush_cb = flush;
    drv.draw_buf = &draw_buf;
    lv_disp_drv_register(&drv);

    ultimoTick = millis();
  }

  void bombear() {
    uint32_t agora = millis();
    lv_tick_inc(agora - ultimoTick);
    ultimoTick = agora;
    lv_timer_handler();
  }
}
