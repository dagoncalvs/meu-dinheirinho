#pragma once
#include <functional>
#include "domain/Models.h"
// =============================================================================
// Rede — executa chamadas de API SEM congelar a tela, com retry/backoff.
//
// O problema: HTTPClient bloqueia até a resposta chegar (ou o timeout de 8s).
// Chamado direto do loop(), ele para o LVGL — a tela trava e todo toque nesse
// intervalo é perdido. Não há como "bombear" o LVGL de dentro de uma chamada
// bloqueante numa thread só.
//
// A solução: a chamada roda numa task no OUTRO núcleo do ESP32, e o loop fica
// desenhando enquanto espera. As telas continuam escrevendo código síncrono —
// muda só o envelope:
//
//     ApiStatus st = Rede::executar("resumo", [&]{ return DeviceApi::getResumo(r); });
//
// O backoff (2s/5s/15s do config.h) também acontece aqui, e também sem
// congelar: as esperas são "bombeadas" igual.
// =============================================================================
namespace Rede {

  // `bombear` é chamado enquanto se espera — passe Display::bombear.
  // `abortar` é consultado entre tentativas: quando devolve true, o backoff é
  // interrompido. Passe Navegador::temPedidoPendente — o usuário pediu pra
  // trocar de tela e não pode ficar 22s (2+5+15) esperando a rede desistir.
  // Os dois entram como parâmetro pra que net/ não dependa de ui/.
  void begin(void (*bombear)(), bool (*abortar)() = nullptr);

  // Executa a chamada. Repete só em ErroRede (5xx/timeout): 401/403/404 são
  // respostas definitivas e retentar não mudaria nada.
  // `contexto` só aparece no log.
  ApiStatus executar(const char* contexto, std::function<ApiStatus()> chamada);

  // true enquanto uma chamada está em voo.
  bool ocupada();
}
