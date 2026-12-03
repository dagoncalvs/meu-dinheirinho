#include "net/ApiClient.h"
#include "config.h"
#include "ca_raizes.h"
#include <HTTPClient.h>
#include <WiFiClientSecure.h>
#include <time.h>
#include "net/WifiManager.h"

static String s_base;
static String s_token;
static bool   s_jaRespondeu = false;

/**
 * O TLS compara a validade do certificado com o relógio do dispositivo. O ESP32
 * acorda em 1970, e um certificado emitido em 2026 é "ainda não válido" para
 * ele — o handshake falha com um erro que não diz nada sobre o relógio.
 *
 * Em vez de deixar isso virar "não consegui buscar" na tela da criança, a
 * chamada falha cedo e com log claro. Como ErroRede tem retry com backoff, e o
 * NTP costuma responder em poucos segundos, isso se resolve sozinho.
 */
static bool relogioPronto() {
  // 1700000000 = nov/2023. Qualquer coisa antes disso é relógio não acertado.
  return time(nullptr) > 1700000000;
}

static bool ehHttps(const String& url) {
  return url.startsWith("https://");
}

// Monta e dispara uma requisição. Centraliza header/timeout pra GET e POST.
static HttpResposta requisitar(const char* metodo, const String& path, const String& body,
                               const String& cabecalhoNome = "",
                               const String& cabecalhoValor = "") {
  HttpResposta r;
  String url = s_base + path;

  // Sem rede não há o que tentar. Antes disto, o cofrinho disparava requisições
  // nos primeiros milissegundos do boot — o Wi-Fi ainda associando —, colhia
  // "DNS Failed" e gastava toda a sequência de retry à toa.
  if (!WifiManager::isConnected()) {
    r.transporteOk = false;
    r.status = 0;
    return r;
  }

  // CONEXÃO REAPROVEITADA ENTRE CHAMADAS.
  //
  // Antes o cliente TLS vivia na pilha desta função e morria junto com ela, o
  // que forçava um handshake COMPLETO por requisição. Medido no dispositivo:
  // 4,8 s de handshake para 0,5 s de requisição - 90% do custo era reconstruir
  // uma conexão recém-jogada fora. E como o loop() fica parado esperando a
  // resposta, e a troca de tela é diferida para o Navegador::tick(), esses
  // 5 s viravam o atraso que a criança sentia a CADA toque na tela.
  //
  // Por que ponteiro e não um objeto estático: nesta versão do core, ssl_init()
  // roda só no CONSTRUTOR do WiFiClientSecure, enquanto stop() libera o
  // contexto mbedTLS - e connect() não o reinicializa. Um mesmo objeto serve
  // para UMA conexão. Então, quando a conexão cai, o objeto é destruído e outro
  // nasce no lugar; enquanto ela está de pé, ninguém toca nele.
  static WiFiClientSecure* seguro = nullptr;
  static HTTPClient http;   // o destrutor do HTTPClient fecha a conexão, então
                            // ele também precisa sobreviver entre as chamadas
  const bool tls = ehHttps(url);
  bool reaproveitou = false;

  if (tls) {
    if (!relogioPronto()) {
      Serial.println("[api] relogio ainda nao acertado (NTP); adiando a chamada HTTPS");
      r.transporteOk = false;
      r.status = 0;
      return r;
    }

    if (seguro != nullptr && !seguro->connected()) {
      http.end();            // antes de soltar o cliente que ele referencia
      delete seguro;
      seguro = nullptr;
    }
    if (seguro == nullptr) {
      seguro = new WiFiClientSecure();
      if (seguro == nullptr) {
        r.transporteOk = false;
        return r;
      }
      // Validação de verdade: sem setCACert o cliente aceitaria qualquer
      // certificado, e aí o HTTPS viraria enfeite.
      seguro->setCACert(CA_RAIZES);
      seguro->setTimeout(HTTP_TIMEOUT_MS / 1000);
    } else {
      reaproveitou = true;
    }

    if (!http.begin(*seguro, url)) {
      Serial.println("[api] http.begin falhou (TLS)");
      r.transporteOk = false;
      return r;
    }
  } else {
    if (!http.begin(url)) {
      r.transporteOk = false;
      return r;
    }
  }

  http.setTimeout(HTTP_TIMEOUT_MS);
  // Sem isto o HTTPClient fecha a conexão no end() e o keep-alive não serve
  // de nada: o handshake voltaria a acontecer em toda chamada.
  http.setReuse(true);
  if (s_token.length() > 0) {
    http.addHeader("Authorization", "Bearer " + s_token);
  }
  if (cabecalhoNome.length() > 0) {
    http.addHeader(cabecalhoNome, cabecalhoValor);
  }

  const uint32_t t_inicio = millis();
  int code;
  if (strcmp(metodo, "GET") == 0) {
    code = http.GET();
  } else {
    http.addHeader("Content-Type", "application/json");
    code = (strcmp(metodo, "PUT") == 0) ? http.PUT(body) : http.POST(body);
  }

  const uint32_t t_resposta = millis();

  r.status = code;
  if (code > 0) {
    r.transporteOk = true;
    s_jaRespondeu = true;   // esta rede alcança o servidor
    r.corpo = http.getString();
    // Enquanto esta chamada roda, o loop() fica parado esperando — e com ele
    // a troca de tela, que é diferida para o Navegador::tick(). Ou seja: este
    // número É o atraso que a criança sente ao tocar. Medir é o único jeito
    // de saber se o custo está no handshake TLS ou na viagem até o servidor.
    Serial.printf("[api] %s %s: %lums (%s, corpo %u bytes)\n", metodo, path.c_str(),
                  (unsigned long)(t_resposta - t_inicio),
                  tls ? (reaproveitou ? "conexao reaproveitada" : "handshake novo") : "sem TLS",
                  (unsigned)r.corpo.length());
  } else {
    // code <= 0 => falha de transporte (timeout, sem rota, DNS, TLS recusado...)
    r.transporteOk = false;
    Serial.printf("[api] %s %s falhou: %s\n", metodo, path.c_str(),
                  http.errorToString(code).c_str());
    // A conexão reaproveitada pode ter sido fechada do outro lado (a borda da
    // Cloudflare derruba conexões ociosas). Descartar o cliente aqui faz a
    // próxima tentativa refazer o handshake do zero, em vez de insistir num
    // socket morto até o timeout.
    http.end();
    if (seguro != nullptr) { delete seguro; seguro = nullptr; }
    return r;
  }

  http.end();
  return r;
}

namespace ApiClient {

  void begin(const String& baseUrl, const String& bearerToken) {
    s_base  = baseUrl;
    s_token = bearerToken;
    Serial.printf("[api] base=%s (%s)\n", s_base.c_str(),
                  ehHttps(s_base) ? "HTTPS, certificado validado" : "HTTP sem TLS");
  }

  void setToken(const String& bearerToken) { s_token = bearerToken; }

  bool servidorJaRespondeu() { return s_jaRespondeu; }
  void esquecerContato() { s_jaRespondeu = false; }

  HttpResposta get(const String& path, const String& cabecalhoNome,
                   const String& cabecalhoValor) {
    return requisitar("GET", path, "", cabecalhoNome, cabecalhoValor);
  }

  HttpResposta post(const String& path, const String& jsonBody) {
    return requisitar("POST", path, jsonBody);
  }

  HttpResposta put(const String& path, const String& jsonBody) {
    return requisitar("PUT", path, jsonBody);
  }
}
