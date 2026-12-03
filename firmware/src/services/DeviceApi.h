#pragma once
#include "domain/Models.h"
// =============================================================================
// DeviceApi — API de ALTO nível dos endpoints /device/*.
// Usa o ApiClient (transporte) + ArduinoJson (parse) e devolve os structs de
// domínio já prontos pra UI. Aqui é onde os status HTTP viram ApiStatus
// (ver a tabela da Seção 5 do guia).
//
// Cada função devolve um ApiStatus e preenche o "out" por referência quando Ok.
// =============================================================================
namespace DeviceApi {

  // GET /health — NÃO é /device/*: é público, sem token (Seção 2 do guia).
  // Serve pra separar "a rede/API está fora do ar" de "o token foi rejeitado":
  // se o health passa e o /device/* dá 401, o problema é o pareamento.
  ApiStatus checkHealth();

  // --- pareamento (públicos, SEM token: é o que o cofrinho vem buscar) -----

  // POST /device/pareamento — pede um código novo. Devolve os dois códigos:
  // o de 6 dígitos (pra exibir) e o segredo (pra consultar). O segredo só
  // existe nesta resposta; se perder, é pedir outro código.
  ApiStatus iniciarPareamento(Pareamento& out);

  // GET /device/pareamento?codigoDispositivo=... — enquanto o responsável não
  // digitou, devolve Aguardando. Quando digitou, devolve o token UMA vez.
  // 404 (SemConteudo) = código já resgatado ou inexistente: peça outro.
  ApiStatus consultarPareamento(const String& codigoDispositivo, Pareamento& out);

  // GET /device/saldo
  ApiStatus getSaldo(Saldo& out);

  // GET /device/config  (nome + preferências; nome é só leitura)
  ApiStatus getConfig(DeviceConfig& out);

  // GET /device/resumo  (saldo + delta semanal + série de 7 dias p/ sparkline)
  ApiStatus getResumo(Resumo& out);

  // GET /device/metas  (out.length() pode ser 0 — array vazio é normal)
  ApiStatus getMetas(Meta* out, size_t maxMetas, size_t& qtdPreenchida);

  // PUT /device/config — envia só os campos marcados no update (ver o struct).
  // `out` volta com a config completa que a API devolveu.
  ApiStatus putConfig(const DeviceConfigUpdate& upd, DeviceConfig& out);

  // GET /device/tarefas  (PENDENTE + CONCLUIDA; array vazio é normal)
  ApiStatus getTarefas(Tarefa* out, size_t maxTarefas, size_t& qtdPreenchida);

  // POST /device/tarefas/{id}/concluir — a criança AVISA que fez.
  // Não credita nada e não mexe no ledger, então é idempotente por natureza:
  // pode reenviar à vontade num timeout, sem idempotencyKey (Seção 4 do guia).
  ApiStatus concluirTarefa(long tarefaId, Tarefa& out);

  // GET /device/extrato?limite=N  (mais recentes primeiro)
  ApiStatus getExtrato(TransacaoDispositivo* out, size_t maxItens,
                       size_t& qtdPreenchida, int limite = 20);

  // GET /device/pix — 404 quando o responsável ainda não cadastrou chave.
  ApiStatus getPix(PixBrCode& out);

  // GET /device/quiz/proxima
  ApiStatus getQuizProxima(QuizPergunta& out);

  // POST /device/quiz/responder
  // idempotencyKey: gere UMA vez por tentativa e REUSE em reenvios (Seção 4).
  ApiStatus responderQuiz(long perguntaId, int alternativaEscolhida,
                          const String& idempotencyKey, QuizResultado& out);
}
