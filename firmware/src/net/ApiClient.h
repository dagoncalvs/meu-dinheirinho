#pragma once
#include <Arduino.h>
// =============================================================================
// ApiClient — HTTP de BAIXO nível. Não sabe nada sobre saldo/metas/quiz.
// Só faz: montar URL, pôr o header Authorization: Bearer <token>, disparar
// GET/POST, devolver (status HTTP + corpo cru). Quem interpreta é o DeviceApi.
//
// Separar isto do "significado" das rotas facilita testar e, no futuro, trocar
// HTTP puro por HTTPS (WiFiClientSecure + setCACert) sem tocar na lógica —
// ver Seção 2 do guia (HTTPS/pinning é pendência antes de produção).
// =============================================================================

struct HttpResposta {
  int    status = 0;   // código HTTP (>0). <=0 indica falha de transporte.
  String corpo;        // corpo cru da resposta (JSON, normalmente)
  bool   transporteOk = false;  // false = timeout / sem resposta / DNS etc.
};

namespace ApiClient {

  // Guarda base URL e token pra todas as chamadas seguintes.
  void begin(const String& baseUrl, const String& bearerToken);

  // Atualiza o token em runtime (ex.: depois de ler do NVS / re-parear).
  void setToken(const String& bearerToken);

  // O servidor já respondeu alguma coisa nesta rede? Qualquer status HTTP
  // serve, inclusive 401 e 500: o que isso prova é que a rede leva até ele.
  // É o sinal que separa "esta rede não presta" de "o backend caiu".
  bool servidorJaRespondeu();
  // Chamado ao trocar de rede: o que valia para a rede anterior não vale aqui.
  void esquecerContato();

  // path começa com "/", ex.: "/device/saldo".
  //
  // `cabecalhoNome`/`cabecalhoValor` existem para o segredo do pareamento: ele
  // NÃO pode ir na query string, porque query string vira linha de log em texto
  // puro no servidor. Vazio = sem cabeçalho extra.
  HttpResposta get(const String& path,
                   const String& cabecalhoNome = "",
                   const String& cabecalhoValor = "");

  // body = string JSON já pronta.
  HttpResposta post(const String& path, const String& jsonBody);

  // PUT /device/config é o único hoje; mesma forma do post().
  HttpResposta put(const String& path, const String& jsonBody);
}
