#include "net/Rede.h"
#include "config.h"
#include <Arduino.h>
#include <freertos/FreeRTOS.h>
#include <freertos/task.h>
#include <freertos/semphr.h>

// O loop() do Arduino roda no núcleo 1. A rede vai pro 0, que fica ocioso.
static const BaseType_t NUCLEO_REDE = 0;
// HTTPClient + parse de JSON. 8KB é folgado; abaixo disso o parse estoura.
// 16 KB e nao 10: o handshake TLS do mbedTLS consome varios KB de pilha, e um
// estouro aqui nao da erro de rede — da reset do dispositivo, intermitente e
// dificil de rastrear.
static const uint32_t PILHA_REDE = 16384;

static SemaphoreHandle_t s_temPedido  = nullptr;
static SemaphoreHandle_t s_temResposta = nullptr;
static std::function<ApiStatus()>* s_chamada = nullptr;
static volatile ApiStatus s_resultado = ApiStatus::ErroRede;
static volatile bool s_ocupada = false;
static void (*s_bombear)() = nullptr;
static bool (*s_abortar)() = nullptr;

static void tarefaRede(void*) {
  for (;;) {
    xSemaphoreTake(s_temPedido, portMAX_DELAY);
    s_resultado = (*s_chamada)();     // aqui pode bloquear à vontade
    xSemaphoreGive(s_temResposta);
  }
}

// Espera mantendo a tela viva. É o coração da fase: sem isto, nada muda.
// Devolve false se a espera foi cortada por um pedido de navegação.
static bool esperarBombeando(uint32_t ms) {
  uint32_t fim = millis() + ms;
  while ((int32_t)(millis() - fim) < 0) {
    if (s_bombear) s_bombear();
    if (s_abortar && s_abortar()) return false;
    delay(5);
  }
  return true;
}

static ApiStatus umaTentativa(std::function<ApiStatus()>& chamada) {
  s_chamada = &chamada;   // válido até esta função retornar
  xSemaphoreGive(s_temPedido);

  while (xSemaphoreTake(s_temResposta, 0) != pdTRUE) {
    if (s_bombear) s_bombear();
    delay(5);
  }
  return s_resultado;
}

namespace Rede {

  void begin(void (*bombear)(), bool (*abortar)()) {
    s_bombear = bombear;
    s_abortar = abortar;
    // O task watchdog do Arduino vigia a task OCIOSA do core 0 e aborta o
    // dispositivo se ela não rodar por 5 segundos. Esse vigia parte de uma
    // suposição que este projeto quebra de propósito: a de que nenhuma task
    // monopoliza um núcleo por muito tempo. Aqui o core 0 é dedicado a chamadas
    // de rede BLOQUEANTES, com timeout de 15 segundos — três vezes o limite do
    // watchdog. Qualquer requisição lenta (handshake TLS, DNS que não responde,
    // Wi-Fi fraco) reiniciava o cofrinho na cara da criança.
    //
    // Não é esconder um travamento: um travamento de verdade continua visível,
    // porque a tela é desenhada no core 1 e congelaria. O que se desliga aqui é
    // uma heurística que não vale para este desenho.
    disableCore0WDT();

    s_temPedido   = xSemaphoreCreateBinary();
    s_temResposta = xSemaphoreCreateBinary();
    xTaskCreatePinnedToCore(tarefaRede, "rede", PILHA_REDE, nullptr,
                            1, nullptr, NUCLEO_REDE);
  }

  bool ocupada() { return s_ocupada; }

  ApiStatus executar(const char* contexto, std::function<ApiStatus()> chamada) {
    // Reentrância: enquanto esperamos, o LVGL continua despachando eventos, e
    // um toque pode disparar OUTRA chamada (ex.: "Já fiz!" durante o carregamento
    // da lista). Duas chamadas ao mesmo tempo corromperiam o ponteiro
    // compartilhado — então a segunda é recusada como falha de rede, que é um
    // estado que todas as telas já sabem tratar.
    if (s_ocupada) {
      Serial.printf("[rede/%s] recusada: ja ha uma chamada em voo\n", contexto);
      return ApiStatus::ErroRede;
    }
    s_ocupada = true;

    ApiStatus st = ApiStatus::ErroRede;
    for (size_t tentativa = 0; ; tentativa++) {
      st = umaTentativa(chamada);
      if (st != ApiStatus::ErroRede) break;          // ok ou erro definitivo
      if (tentativa >= BACKOFF_LEN) {
        Serial.printf("[rede/%s] desisto apos %u tentativas\n",
                      contexto, (unsigned)(BACKOFF_LEN + 1));
        break;
      }
      // A tentativa EM VOO não é interrompida (ela escreve em memória de quem
      // chamou), mas novas tentativas não começam: o usuário quer sair daqui.
      if (s_abortar && s_abortar()) {
        Serial.printf("[rede/%s] navegacao pedida, nao insisto\n", contexto);
        break;
      }
      Serial.printf("[rede/%s] erro de rede, retry #%u em %lums\n",
                    contexto, (unsigned)(tentativa + 1), BACKOFF_MS[tentativa]);
      if (!esperarBombeando(BACKOFF_MS[tentativa])) {
        Serial.printf("[rede/%s] navegacao pedida durante o backoff\n", contexto);
        break;
      }
    }

    s_ocupada = false;
    return st;
  }
}
