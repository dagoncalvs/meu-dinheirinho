#include "services/DeviceApi.h"
#include "net/ApiClient.h"
#include <ArduinoJson.h>

// Traduz o status HTTP cru no ApiStatus da tabela da Seção 5 do guia.
static ApiStatus classificar(const HttpResposta& r) {
  if (!r.transporteOk) return ApiStatus::ErroRede;
  if (r.status >= 200 && r.status < 300) return ApiStatus::Ok;
  switch (r.status) {
    case 401: return ApiStatus::NaoAutorizado;
    case 403: return ApiStatus::Bloqueado;
    case 429: return ApiStatus::LimiteAtingido;
    case 404: return ApiStatus::SemConteudo;
    default:  return ApiStatus::ErroRede;   // 5xx e afins
  }
}

// JSON null NÃO vira String vazia no ArduinoJson: ele serializa o valor, e o
// campo chega como o texto "null". Vários campos do backend são anuláveis
// (apelido, corTema, descricao) e apareceriam escritos "null" na tela.
static String lerString(JsonVariantConst v) {
  if (v.isNull()) return String("");
  return v.as<String>();
}

static TarefaStatus lerStatusTarefa(const String& s) {
  if (s == "PENDENTE")     return TarefaStatus::Pendente;
  if (s == "CONCLUIDA")    return TarefaStatus::Concluida;
  if (s == "RECOMPENSADA") return TarefaStatus::Recompensada;
  return TarefaStatus::Desconhecido;   // status novo no backend: não adivinha
}

static TransacaoTipo lerTipoTransacao(const String& s) {
  if (s == "DEPOSITO")          return TransacaoTipo::Deposito;
  if (s == "GASTO")             return TransacaoTipo::Gasto;
  if (s == "RECOMPENSA_TAREFA") return TransacaoTipo::RecompensaTarefa;
  if (s == "RECOMPENSA_QUIZ")   return TransacaoTipo::RecompensaQuiz;
  if (s == "AJUSTE")            return TransacaoTipo::Ajuste;
  return TransacaoTipo::Outro;
}

// Preenche um Tarefa a partir do objeto JSON (usado pela lista e pelo concluir).
static void lerTarefa(JsonObjectConst o, Tarefa& d) {
  d.id            = o["id"] | 0L;
  d.descricao     = lerString(o["descricao"]);
  d.valorCentavos = o["valorCentavos"] | 0L;
  String bruto    = lerString(o["status"]);
  d.status        = lerStatusTarefa(bruto);
  // DIAGNÓSTICO: mostra o que veio no JSON e o que foi guardado, lado a lado.
  Serial.printf("[parse] #%ld \"%s\" status_json=\"%s\" -> enum=%d\n",
                d.id, d.descricao.c_str(), bruto.c_str(), (int)d.status);
}

namespace DeviceApi {

  ApiStatus checkHealth() {
    // O ApiClient manda o Bearer aqui também; o /health ignora o header.
    HttpResposta r = ApiClient::get("/health");
    return classificar(r);
  }

  ApiStatus iniciarPareamento(Pareamento& out) {
    HttpResposta r = ApiClient::post("/device/pareamento", "{}");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    if (deserializeJson(doc, r.corpo)) return ApiStatus::ErroRede;
    out.estado            = PareamentoEstado::Aguardando;
    out.codigoUsuario     = lerString(doc["codigoUsuario"]);
    out.codigoDispositivo = lerString(doc["codigoDispositivo"]);
    out.intervaloSegundos = doc["intervaloSegundos"] | 3;
    // Só o tamanho no log. O segredo nunca vai pro Serial: qualquer um com o
    // cabo na mão resgataria o token antes do responsável.
    Serial.printf("[pareamento] codigo %s (segredo de %u chars)\n",
                  out.codigoUsuario.c_str(), (unsigned)out.codigoDispositivo.length());
    return st;
  }

  ApiStatus consultarPareamento(const String& codigoDispositivo, Pareamento& out) {
    // Em CABEÇALHO, nunca na query string: na query ele era gravado em texto
    // puro no log de acesso do servidor, e iria junto em qualquer coletor de
    // log. Credencial não anda em URL, nem uma de dez minutos e uso único.
    HttpResposta r = ApiClient::get("/device/pareamento",
                                    "X-Codigo-Dispositivo", codigoDispositivo);
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;   // 404 = código morto, peça outro

    JsonDocument doc;
    if (deserializeJson(doc, r.corpo)) return ApiStatus::ErroRede;
    String estado = lerString(doc["status"]);
    if (estado == "pareado") {
      out.estado      = PareamentoEstado::Pareado;
      out.token       = lerString(doc["token"]);
      out.nomeCrianca = lerString(doc["nomeCrianca"]);
    } else if (estado == "expirado") {
      out.estado = PareamentoEstado::Expirado;
    } else {
      out.estado = PareamentoEstado::Aguardando;
      // O backend repete o código aqui; usar o que ele devolve mantém a tela
      // fiel mesmo se o cofrinho tiver reiniciado a exibição por algum motivo.
      String cu = lerString(doc["codigoUsuario"]);
      if (cu.length()) out.codigoUsuario = cu;
    }
    return st;
  }

  ApiStatus getSaldo(Saldo& out) {
    HttpResposta r = ApiClient::get("/device/saldo");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] saldo: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;  // corpo quebrado => trata como falha
    }
    out.criancaId     = doc["criancaId"]     | 0L;
    out.saldoCentavos = doc["saldoCentavos"] | 0L;
    return st;
  }

  ApiStatus getConfig(DeviceConfig& out) {
    HttpResposta r = ApiClient::get("/device/config");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    if (deserializeJson(doc, r.corpo)) return ApiStatus::ErroRede;
    out.nome        = lerString(doc["nome"]);
    out.apelido     = lerString(doc["apelido"]);
    out.porquinhoId = doc["porquinhoId"] | 0;
    out.corTema     = lerString(doc["corTema"]);
    out.volume      = doc["volume"] | 0;
    out.brilho      = doc["brilho"] | 0;
    return st;
  }

  ApiStatus getResumo(Resumo& out) {
    HttpResposta r = ApiClient::get("/device/resumo");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    if (deserializeJson(doc, r.corpo)) return ApiStatus::ErroRede;
    out.saldoCentavos       = doc["saldoCentavos"]       | 0L;
    out.deltaSemanaCentavos = doc["deltaSemanaCentavos"] | 0L;
    out.numPontos = 0;
    for (JsonObject p : doc["serie"].as<JsonArray>()) {
      if (out.numPontos >= 7) break;
      out.serie[out.numPontos].data          = lerString(p["data"]);
      out.serie[out.numPontos].saldoCentavos = p["saldoCentavos"] | 0L;
      out.numPontos++;
    }
    return st;
  }

  ApiStatus getMetas(Meta* out, size_t maxMetas, size_t& qtdPreenchida) {
    qtdPreenchida = 0;
    HttpResposta r = ApiClient::get("/device/metas");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] metas: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    // A resposta é um ARRAY (pode ser vazio — normal).
    for (JsonObject m : doc.as<JsonArray>()) {
      if (qtdPreenchida >= maxMetas) break;   // não estoura o buffer
      Meta& d = out[qtdPreenchida++];
      d.id                 = m["id"] | 0L;
      d.descricao          = lerString(m["descricao"]);
      d.valorAlvoCentavos  = m["valorAlvoCentavos"] | 0L;
      d.emoji              = lerString(m["emoji"]);
      d.percentualAtingido = m["percentualAtingido"] | 0;  // já vem pronto
      d.atingido  = !m["atingidoEm"].isNull();
      d.resgatado = !m["resgatadoEm"].isNull();
    }
    return st;
  }

  ApiStatus putConfig(const DeviceConfigUpdate& upd, DeviceConfig& out) {
    JsonDocument body;
    // Só o que mudou entra no corpo. `nome` nunca — a API ignora, e mandar
    // daria a impressão errada de que a criança pode trocar o próprio nome.
    if (upd.temApelido)     body["apelido"]     = upd.apelido;
    if (upd.temPorquinhoId) body["porquinhoId"] = upd.porquinhoId;
    if (upd.temCorTema)     body["corTema"]     = upd.corTema;
    String json;
    serializeJson(body, json);

    HttpResposta r = ApiClient::put("/device/config", json);
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    if (deserializeJson(doc, r.corpo)) return ApiStatus::ErroRede;
    // A resposta tem o mesmo formato do GET — recarrega tudo em vez de supor
    // que a API aceitou exatamente o que foi enviado.
    out.nome        = lerString(doc["nome"]);
    out.apelido     = lerString(doc["apelido"]);
    out.porquinhoId = doc["porquinhoId"] | 0;
    out.corTema     = lerString(doc["corTema"]);
    out.volume      = doc["volume"] | 0;
    out.brilho      = doc["brilho"] | 0;
    return st;
  }

  ApiStatus getTarefas(Tarefa* out, size_t maxTarefas, size_t& qtdPreenchida) {
    qtdPreenchida = 0;
    HttpResposta r = ApiClient::get("/device/tarefas");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] tarefas: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    for (JsonObjectConst t : doc.as<JsonArrayConst>()) {
      if (qtdPreenchida >= maxTarefas) break;   // não estoura o buffer
      lerTarefa(t, out[qtdPreenchida++]);
    }
    return st;
  }

  ApiStatus concluirTarefa(long tarefaId, Tarefa& out) {
    String path = String("/device/tarefas/") + tarefaId + "/concluir";
    HttpResposta r = ApiClient::post(path, "");   // endpoint não tem corpo
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;           // 404 = tarefa não é desta criança

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] tarefa/concluir: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    lerTarefa(doc.as<JsonObjectConst>(), out);
    return st;
  }

  ApiStatus getExtrato(TransacaoDispositivo* out, size_t maxItens,
                       size_t& qtdPreenchida, int limite) {
    qtdPreenchida = 0;
    HttpResposta r = ApiClient::get(String("/device/extrato?limite=") + limite);
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] extrato: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    for (JsonObjectConst t : doc.as<JsonArrayConst>()) {
      if (qtdPreenchida >= maxItens) break;
      TransacaoDispositivo& d = out[qtdPreenchida++];
      d.tipo          = lerTipoTransacao(lerString(t["tipo"]));
      d.valorCentavos = t["valorCentavos"] | 0L;
      d.descricao     = lerString(t["descricao"]);
      d.criadoEm      = lerString(t["criadoEm"]);
    }
    return st;
  }

  ApiStatus getPix(PixBrCode& out) {
    HttpResposta r = ApiClient::get("/device/pix");
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;   // 404 = chave não cadastrada ainda

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] pix: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    out.payload        = lerString(doc["payload"]);
    out.nomeRecebedor  = lerString(doc["nomeRecebedor"]);
    out.chaveMascarada = lerString(doc["chaveMascarada"]);
    return st;
  }

  ApiStatus getQuizProxima(QuizPergunta& out) {
    HttpResposta r = ApiClient::get("/device/quiz/proxima");
    ApiStatus st = classificar(r);
    // Atenção: 403 = quiz desligado pra essa criança; 404 = sem pergunta agora.
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] quiz/proxima: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    out.id                 = doc["id"] | 0L;
    out.enunciado          = lerString(doc["enunciado"]);
    out.recompensaCentavos = doc["recompensaCentavos"] | 0L;
    out.respondidas        = doc["respondidas"] | 0;
    out.total              = doc["total"] | 0;
    // A alternativa correta NUNCA vem — só o texto das opções.
    out.numAlternativas = 0;
    for (JsonVariant alt : doc["alternativas"].as<JsonArray>()) {
      int cap = sizeof(out.alternativas) / sizeof(out.alternativas[0]);
      if (out.numAlternativas >= cap) break;   // não estoura o array fixo
      out.alternativas[out.numAlternativas++] = lerString(alt);
    }

    // Ensinamento: objeto opcional. `null` é o caso comum e NÃO é erro.
    out.numPaginas = 0;
    out.ensinamentoTitulo = "";
    JsonVariant ens = doc["ensinamento"];
    if (!ens.isNull()) {
      out.ensinamentoTitulo = lerString(ens["titulo"]);
      int cap = sizeof(out.ensinamentoPaginas) / sizeof(out.ensinamentoPaginas[0]);
      for (JsonVariant pag : ens["paginas"].as<JsonArray>()) {
        if (out.numPaginas >= cap) break;
        out.ensinamentoPaginas[out.numPaginas++] = lerString(pag);
      }
    }
    return st;
  }

  ApiStatus responderQuiz(long perguntaId, int alternativaEscolhida,
                          const String& idempotencyKey, QuizResultado& out) {
    JsonDocument body;
    body["perguntaId"]           = perguntaId;
    body["alternativaEscolhida"] = alternativaEscolhida;
    body["idempotencyKey"]       = idempotencyKey;
    String json;
    serializeJson(body, json);

    HttpResposta r = ApiClient::post("/device/quiz/responder", json);
    ApiStatus st = classificar(r);
    if (st != ApiStatus::Ok) return st;

    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, r.corpo);
    if (err) {
      Serial.printf("[api] quiz/responder: JSON invalido: %s\n", err.c_str());
      return ApiStatus::ErroRede;
    }
    out.acertou      = doc["acertou"]      | false;
    out.recompensada = doc["recompensada"] | false;
    out.explicacao   = lerString(doc["explicacao"]);
    // (doc["transacao"] só vem quando recompensada==true; ignorada por ora.)
    return st;
  }
}
