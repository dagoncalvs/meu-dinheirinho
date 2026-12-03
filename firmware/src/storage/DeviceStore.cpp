#include "storage/DeviceStore.h"
#include <Preferences.h>

// Preferences grava no NVS. Namespace curto (<=15 chars).
static Preferences prefs;
static const char* NS       = "mdinheirinho";
static const char* KEY_TOKEN = "devtoken";
// Chaves do NVS têm limite de 15 caracteres — daí os nomes curtos.
// "calok2": a calibração antiga tinha só 2 pontos e não sabia detectar eixos
// trocados. Trocar a chave descarta o dado velho e força uma recalibração.
static const char* KEY_SEED_OK = "seedok";
static const char* KEY_WIFI_SSID = "wifissid";
static const char* KEY_WIFI_PASS = "wifipass";
static const char* KEY_WIFI_SEED = "wifiseedok";
static const char* KEY_SENHA_AP  = "apsenha";
static const char* KEY_CAL_OK = "calok2";
static const char* KEY_CAL_SWAP = "calswap";
static const char* KEY_CAL_X1 = "calx1";
static const char* KEY_CAL_Y1 = "caly1";
static const char* KEY_CAL_X2 = "calx2";
static const char* KEY_CAL_Y2 = "caly2";

namespace DeviceStore {

  void begin() {
    // false = modo leitura/escrita
    prefs.begin(NS, /*readOnly=*/false);
  }

  String getToken() {
    return prefs.getString(KEY_TOKEN, "");
  }

  bool hasToken() {
    return getToken().length() > 0;
  }

  void setToken(const String& t) {
    prefs.putString(KEY_TOKEN, t);
    // TODO: logar apenas "token gravado (N chars)" — NUNCA imprimir o token.
  }

  void clearToken() {
    prefs.remove(KEY_TOKEN);
  }

  String getWifiSsid() { return prefs.getString(KEY_WIFI_SSID, ""); }
  String getWifiPass() { return prefs.getString(KEY_WIFI_PASS, ""); }

  bool hasWifi() { return getWifiSsid().length() > 0; }

  void setWifi(const String& ssid, const String& pass) {
    prefs.putString(KEY_WIFI_PASS, pass);
    // SSID por ÚLTIMO: hasWifi() olha para ele, então uma queda de energia no
    // meio deixa o cofrinho sem credencial em vez de com meia credencial.
    prefs.putString(KEY_WIFI_SSID, ssid);
  }

  void clearWifi() {
    prefs.remove(KEY_WIFI_SSID);
    prefs.remove(KEY_WIFI_PASS);
  }

  String getSenhaPortal() { return prefs.getString(KEY_SENHA_AP, ""); }
  void   setSenhaPortal(const String& s) { prefs.putString(KEY_SENHA_AP, s); }

  bool seedWifiUsado() { return prefs.getBool(KEY_WIFI_SEED, false); }

  void marcarSeedWifiUsado() { prefs.putBool(KEY_WIFI_SEED, true); }

  bool seedUsado() { return prefs.getBool(KEY_SEED_OK, false); }

  void marcarSeedUsado() { prefs.putBool(KEY_SEED_OK, true); }

  bool getCalibTouch(int16_t& x1, int16_t& y1, int16_t& x2, int16_t& y2, bool& trocado) {
    if (!prefs.getBool(KEY_CAL_OK, false)) return false;
    x1 = prefs.getShort(KEY_CAL_X1, 0);
    y1 = prefs.getShort(KEY_CAL_Y1, 0);
    x2 = prefs.getShort(KEY_CAL_X2, 0);
    y2 = prefs.getShort(KEY_CAL_Y2, 0);
    trocado = prefs.getBool(KEY_CAL_SWAP, false);
    return true;
  }

  void setCalibTouch(int16_t x1, int16_t y1, int16_t x2, int16_t y2, bool trocado) {
    prefs.putShort(KEY_CAL_X1, x1);
    prefs.putShort(KEY_CAL_Y1, y1);
    prefs.putShort(KEY_CAL_X2, x2);
    prefs.putShort(KEY_CAL_Y2, y2);
    prefs.putBool(KEY_CAL_SWAP, trocado);
    // O flag é gravado por ÚLTIMO: se faltar energia no meio, o próximo boot vê
    // "sem calibração" e refaz, em vez de ler quatro valores pela metade.
    prefs.putBool(KEY_CAL_OK, true);
  }

  void clearCalibTouch() {
    prefs.remove(KEY_CAL_OK);
  }
}
