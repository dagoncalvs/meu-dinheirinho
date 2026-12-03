#include "ui/SerialDiag.h"
#include "ui/SerialUi.h"
#include "services/DeviceApi.h"
#include "input/Touch.h"
#include "net/WifiManager.h"
#include <Arduino.h>
#include <esp_random.h>

static const size_t MAX_TAREFAS = 8;
static const size_t MAX_EXTRATO = 8;

// Última listagem de tarefas: o comando 'f' age sobre ela, pra não precisar
// digitar id nenhum no monitor.
static Tarefa   s_tarefas[MAX_TAREFAS];
static size_t   s_qtdTarefas = 0;

static QuizPergunta s_pergunta;
static bool         s_quizAtivo = false;

static const char* nomeStatus(TarefaStatus s) {
  switch (s) {
    case TarefaStatus::Pendente:     return "PENDENTE";
    case TarefaStatus::Concluida:    return "CONCLUIDA (aguardando aprovacao)";
    case TarefaStatus::Recompensada: return "RECOMPENSADA";
    default:                         return "?";
  }
}

static const char* nomeTipo(TransacaoTipo t) {
  switch (t) {
    case TransacaoTipo::Deposito:         return "DEPOSITO";
    case TransacaoTipo::Gasto:            return "GASTO";
    case TransacaoTipo::RecompensaTarefa: return "RECOMPENSA_TAREFA";
    case TransacaoTipo::RecompensaQuiz:   return "RECOMPENSA_QUIZ";
    case TransacaoTipo::Ajuste:           return "AJUSTE";
    default:                              return "OUTRO";
  }
}

static void relatarErro(ApiStatus st, const char* ctx) {
  const char* txt = "?";
  switch (st) {
    case ApiStatus::NaoAutorizado: txt = "401 token invalido/revogado";      break;
    case ApiStatus::Bloqueado:     txt = "403 bloqueado (ex.: quiz off)";    break;
    case ApiStatus::SemConteudo:   txt = "404 sem conteudo agora";           break;
    case ApiStatus::ErroRede:      txt = "erro de rede/timeout";             break;
    default:                       txt = "ok";                               break;
  }
  Serial.printf("[diag/%s] %s\n", ctx, txt);
}

// ---- comandos ---------------------------------------------------------------

static void cmdConfig() {
  DeviceConfig c;
  ApiStatus st = DeviceApi::getConfig(c);
  if (st != ApiStatus::Ok) { relatarErro(st, "config"); return; }
  Serial.println("┌─ CONFIG ──────────────");
  Serial.printf("│ nome=%s apelido=%s\n", c.nome.c_str(), c.apelido.c_str());
  Serial.printf("│ porquinho=%d cor=%s\n", c.porquinhoId, c.corTema.c_str());
  Serial.printf("│ volume=%d brilho=%d (so leitura)\n", c.volume, c.brilho);
  Serial.println("└───────────────────────");
}

// Cicla o mascote 1->2->...->5->1. Prova o caminho de ESCRITA (PUT).
static void cmdTrocarPorquinho() {
  DeviceConfig atual;
  if (DeviceApi::getConfig(atual) != ApiStatus::Ok) {
    Serial.println("[diag/put] nao consegui ler a config atual");
    return;
  }

  DeviceConfigUpdate upd;
  upd.temPorquinhoId = true;
  upd.porquinhoId = (atual.porquinhoId % 5) + 1;

  DeviceConfig nova;
  ApiStatus st = DeviceApi::putConfig(upd, nova);
  if (st != ApiStatus::Ok) { relatarErro(st, "put-config"); return; }
  Serial.printf("[diag/put] porquinho %d -> %d (a API confirmou %d)\n",
                atual.porquinhoId, upd.porquinhoId, nova.porquinhoId);
}

static void cmdTarefas() {
  ApiStatus st = DeviceApi::getTarefas(s_tarefas, MAX_TAREFAS, s_qtdTarefas);
  if (st != ApiStatus::Ok) { relatarErro(st, "tarefas"); return; }
  Serial.println("┌─ TAREFAS ─────────────");
  if (s_qtdTarefas == 0) Serial.println("│ (nenhuma pendente)");
  for (size_t i = 0; i < s_qtdTarefas; i++) {
    const Tarefa& t = s_tarefas[i];
    Serial.printf("│ #%ld %s — %s [%s]\n", t.id, t.descricao.c_str(),
                  SerialUi::formatarReais(t.valorCentavos).c_str(),
                  nomeStatus(t.status));
  }
  Serial.println("└───────────────────────");
}

// "Já fiz!" na primeira PENDENTE da última listagem.
static void cmdConcluirPrimeira() {
  if (s_qtdTarefas == 0) { Serial.println("[diag] liste as tarefas antes (t)"); return; }

  for (size_t i = 0; i < s_qtdTarefas; i++) {
    if (s_tarefas[i].status != TarefaStatus::Pendente) continue;

    Tarefa atualizada;
    ApiStatus st = DeviceApi::concluirTarefa(s_tarefas[i].id, atualizada);
    if (st != ApiStatus::Ok) { relatarErro(st, "concluir"); return; }
    Serial.printf("[diag] tarefa #%ld agora e %s\n",
                  atualizada.id, nomeStatus(atualizada.status));
    Serial.println("[diag] lembre: NADA foi creditado — quem paga e o "
                   "responsavel, aprovando no app");
    s_tarefas[i] = atualizada;
    return;
  }
  Serial.println("[diag] nenhuma tarefa PENDENTE na lista");
}

static void cmdExtrato() {
  TransacaoDispositivo itens[MAX_EXTRATO];
  size_t qtd = 0;
  ApiStatus st = DeviceApi::getExtrato(itens, MAX_EXTRATO, qtd, MAX_EXTRATO);
  if (st != ApiStatus::Ok) { relatarErro(st, "extrato"); return; }
  Serial.println("┌─ EXTRATO (recentes) ──");
  if (qtd == 0) Serial.println("│ (sem movimentacoes)");
  for (size_t i = 0; i < qtd; i++) {
    Serial.printf("│ %s %s — %s\n",
                  SerialUi::formatarReais(itens[i].valorCentavos).c_str(),
                  nomeTipo(itens[i].tipo),
                  itens[i].descricao.length() ? itens[i].descricao.c_str() : "(sem descricao)");
  }
  Serial.println("└───────────────────────");
}

static void cmdProximaPergunta() {
  ApiStatus st = DeviceApi::getQuizProxima(s_pergunta);
  if (st != ApiStatus::Ok) {
    s_quizAtivo = false;
    relatarErro(st, "quiz");   // 403 = quiz desligado; 404 = sem pergunta
    return;
  }
  s_quizAtivo = true;
  Serial.println("┌─ QUIZ ────────────────");
  Serial.printf("│ %d de %d · vale %s\n", s_pergunta.respondidas + 1,
                s_pergunta.total,
                SerialUi::formatarReais(s_pergunta.recompensaCentavos).c_str());
  // O ensinamento aparece aqui porque é por ele que se confirma, sem tocar na
  // tela, se o back-end está mandando o texto daquela habilidade. Vazio é
  // legítimo: ou a habilidade ainda não tem texto, ou já foi lido hoje.
  if (s_pergunta.temEnsinamento()) {
    Serial.printf("│ ENSINAMENTO: \"%s\" (%d pagina(s))\n",
                  s_pergunta.ensinamentoTitulo.c_str(), s_pergunta.numPaginas);
    for (int i = 0; i < s_pergunta.numPaginas; i++) {
      Serial.printf("│   %d) %s\n", i + 1, s_pergunta.ensinamentoPaginas[i].c_str());
    }
    Serial.println("│");
  } else {
    Serial.println("│ ENSINAMENTO: nenhum (vai direto a pergunta)");
  }
  Serial.printf("│ %s\n", s_pergunta.enunciado.c_str());
  for (int i = 0; i < s_pergunta.numAlternativas; i++) {
    Serial.printf("│  [%d] %s\n", i, s_pergunta.alternativas[i].c_str());
  }
  Serial.println("└─ digite o numero da alternativa");
}

static void cmdResponder(int indice) {
  if (!s_quizAtivo) { Serial.println("[diag] nenhuma pergunta ativa (tecle q)"); return; }
  if (indice < 0 || indice >= s_pergunta.numAlternativas) {
    Serial.printf("[diag] indice %d fora de 0..%d\n", indice, s_pergunta.numAlternativas - 1);
    return;
  }

  // REGRA DE OURO (Seção 4 do guia): a chave nasce UMA vez por tentativa. Um
  // reenvio por timeout tem que REUSAR exatamente esta string — gerar outra
  // anularia a proteção anti-farm. Por isso ela é criada aqui, e não dentro
  // de quem faz a chamada.
  String idem = "esp32-" + String(s_pergunta.id) + "-" + String(esp_random(), HEX);

  QuizResultado res;
  ApiStatus st = DeviceApi::responderQuiz(s_pergunta.id, indice, idem, res);
  if (st != ApiStatus::Ok) { relatarErro(st, "responder"); return; }

  Serial.printf("[quiz] %s · %s\n",
                res.acertou ? "ACERTOU" : "errou",
                res.recompensada ? "recompensa creditada" : "sem recompensa");
  if (res.explicacao.length()) Serial.printf("[quiz] %s\n", res.explicacao.c_str());
  s_quizAtivo = false;
}

namespace SerialDiag {

  void ajuda() {
    Serial.println("\n=== diagnostico (Fase 2) ===");
    Serial.println("  c = config   p = trocar porquinho (PUT)");
    Serial.println("  t = tarefas  f = 'ja fiz' na 1a pendente");
    Serial.println("  x = extrato  q = proxima pergunta  0-9 = responder");
    Serial.println("  d = liga/desliga o log de toques   h = esta ajuda");
    Serial.println("  w = esquecer o Wi-Fi e abrir o portal de configuracao");
  }

  void tick() {
    if (!Serial.available()) return;
    char c = Serial.read();
    if (c >= '0' && c <= '9') { cmdResponder(c - '0'); return; }
    switch (c) {
      case 'c': cmdConfig();           break;
      case 'p': cmdTrocarPorquinho();  break;
      case 't': cmdTarefas();          break;
      case 'f': cmdConcluirPrimeira(); break;
      case 'x': cmdExtrato();          break;
      case 'q': cmdProximaPergunta();  break;
      case 'd': Touch::definirDepuracao(!Touch::depuracaoLigada()); break;
      case 'w':
        // Único jeito de ver o portal numa bancada onde o secrets.h já tem a
        // rede de casa: apagar o que está gravado. O loop() percebe o estado
        // SemCredencial e abre o portal sozinho.
        Serial.println("[diag] esquecendo o Wi-Fi; o portal abre em instantes");
        WifiManager::esquecerCredenciais();
        break;
      case 'h': ajuda();               break;
      default:  break;   // \r, \n e tecla desconhecida: ignora em silêncio
    }
  }
}
