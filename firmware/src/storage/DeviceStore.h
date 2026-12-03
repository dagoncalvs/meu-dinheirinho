#pragma once
#include <Arduino.h>
// =============================================================================
// DeviceStore — persistência em NVS (flash) via <Preferences.h>.
// É AQUI que o token de dispositivo deve morar (Seção 3 do guia):
// nunca em código versionado, nunca em texto plano no Git.
//
// NVS sobrevive a reboots e reflash do firmware — é o lugar certo pro token
// e (opcionalmente) pras credenciais de Wi-Fi recebidas no provisionamento.
// =============================================================================
namespace DeviceStore {

  // Abre o namespace de NVS. Chame uma vez no setup().
  void begin();

  // Token de dispositivo -------------------------------------------------------
  String getToken();                 // "" se nunca foi gravado
  bool   hasToken();
  void   setToken(const String& t);
  void   clearToken();               // ex.: ao receber 401 (revogado)

  // O secrets.h ainda carrega um token de prototipagem, semeado no NVS no
  // primeiro boot. Depois que o cofrinho parear por código (ou tomar um 401),
  // essa semente está morta — e sem esta marca ela voltaria a ser plantada no
  // boot seguinte, dando 401 de novo antes de cair na tela de pareamento.
  bool   seedUsado();
  void   marcarSeedUsado();

  // Calibração do touch (Fase 1) ----------------------------------------------
  // Quatro leituras CRUAS do XPT2046: o par lido no alvo superior-esquerdo e o
  // lido no inferior-direito. Guardar o cru (e não um fator já calculado) deixa
  // a conversão pra tela toda no Touch — se um dia a rotação do display mudar,
  // só a fórmula muda, a calibração continua válida.
  // Fica no NVS porque é propriedade física DESTE painel: recalibrar a cada
  // boot seria pedir pra criança tocar em dois alvos toda vez que liga.
  bool getCalibTouch(int16_t& x1, int16_t& y1, int16_t& x2, int16_t& y2, bool& trocado);
  void setCalibTouch(int16_t x1, int16_t y1, int16_t x2, int16_t y2, bool trocado);
  void clearCalibTouch();

  // Credenciais de Wi-Fi vindas do portal de configuração ---------------------
  // Ficam no NVS pelo mesmo motivo da calibração: são propriedade DESTE
  // cofrinho nesta casa. Trocar de casa é esquecer e reconfigurar, não
  // regravar firmware.
  String getWifiSsid();
  String getWifiPass();
  bool   hasWifi();
  void   setWifi(const String& ssid, const String& pass);
  void   clearWifi();

  // Mesma marca do token: o secrets.h semeia o Wi-Fi uma vez só. Sem ela, um
  // cofrinho reconfigurado pelo portal voltaria à rede do secrets.h no próximo
  // boot e ignoraria o que o responsável acabou de escolher.
  bool   seedWifiUsado();
  void   marcarSeedWifiUsado();

  // Senha do portal de configuração. Guardada, e não sorteada a cada abertura:
  // o celular memoriza a rede do cofrinho, e trocar a senha a cada tentativa
  // fazia o telefone falhar em silêncio na segunda vez — o usuário via "a
  // página não abre" sem nunca entender que era a senha.
  String getSenhaPortal();
  void   setSenhaPortal(const String& s);
}
