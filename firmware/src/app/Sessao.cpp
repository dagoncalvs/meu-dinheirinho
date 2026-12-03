#include "app/Sessao.h"
#include "config.h"
#include "secrets.h"
#include "net/ApiClient.h"
#include "storage/DeviceStore.h"
#include "services/DeviceApi.h"
#include "ui/Tema.h"
#include "net/Rede.h"
#include "ui/Som.h"
#include <Arduino.h>

static DeviceConfig s_config;
static bool s_precisaReparear = false;
// Espelho em RAM do que está no NVS. O loop() pergunta isto a cada volta —
// umas 200 vezes por segundo — e ir ao NVS pra ouvir sempre a mesma resposta
// é leitura de flash e alocação de String à toa.
static bool s_temToken = false;

// Ordem de confiança do token (Seção 3 do guia): NVS manda.
static String resolverToken() {
  if (DeviceStore::hasToken()) {
    Serial.println("[token] lido do NVS");
    return DeviceStore::getToken();
  }
  // Bootstrap de prototipagem: semeia o NVS a partir do secrets.h UMA vez.
  // Depois disso dá até pra apagar o token do secrets.h que continua valendo.
  // A marca impede replantar uma semente já descartada: sem ela, um cofrinho
  // que pareou por código voltaria ao token velho no próximo boot.
  String semente = DeviceStore::seedUsado() ? String("") : String(DEVICE_TOKEN);
  if (semente.length() > 0) {
    DeviceStore::setToken(semente);
    Serial.println("[token] semeado do secrets.h -> NVS (so na 1a vez)");
    return semente;
  }
  Serial.println("[token] AUSENTE — /device/* vai responder 401");
  return "";
}

namespace Sessao {

  void begin() {
    DeviceStore::begin();
    String token = resolverToken();
    s_temToken = token.length() > 0;
    ApiClient::begin(BASE_URL, token);
  }

  bool carregarConfig() {
    DeviceConfig c;
    ApiStatus st = Rede::executar("config", [&]{ return DeviceApi::getConfig(c); });
    tratarStatus(st);
    if (st != ApiStatus::Ok) return false;

    s_config = c;
    Tema::aplicarConfig(c);   // cor e brilho valem a partir da próxima tela
    Som::definirVolume(c.volume);
    Serial.printf("[sessao] nome=%s porquinho=%d cor=%s brilho=%d\n",
                  c.nome.c_str(), c.porquinhoId,
                  c.corTema.length() ? c.corTema.c_str() : "(vazia)", c.brilho);
    return true;
  }

  const DeviceConfig& config() { return s_config; }

  bool precisaReparear() { return s_precisaReparear; }

  bool temToken() { return s_temToken; }

  bool autenticada() { return temToken() && !s_precisaReparear; }

  void definirToken(const String& token) {
    DeviceStore::setToken(token);
    DeviceStore::marcarSeedUsado();
    ApiClient::setToken(token);
    s_temToken = true;
    s_precisaReparear = false;
    s_config = DeviceConfig();   // é outra criança: nome e cor vêm do zero
    Serial.printf("[token] pareado e gravado (%u chars)\n", (unsigned)token.length());
  }

  void tratarStatus(ApiStatus st) {
    if (st != ApiStatus::NaoAutorizado) return;
    s_precisaReparear = true;
    s_temToken = false;
    DeviceStore::clearToken();     // token revogado não serve pra mais nada
    DeviceStore::marcarSeedUsado();// nem a semente do secrets.h, que é a mesma
    ApiClient::setToken("");       // e nada de mandar o morto nas próximas
    Serial.println("[auth] 401: token invalido/revogado; NVS limpo, parei de tentar");
  }
}
