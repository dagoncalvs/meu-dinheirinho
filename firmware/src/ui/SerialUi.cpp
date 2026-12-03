#include "ui/SerialUi.h"
#include "ui/Formato.h"

// Delega: formatar dinheiro em dois lugares é como a mesma tela acabar
// mostrando "R$ 1234,50" num canto e "R$ 1.234,50" no outro.
String SerialUi::formatarReais(long centavos) {
  return Formato::reais(centavos);
}

void SerialUi::begin() {
  Serial.println("\n===== [SerialUi] tela virtual pronta =====");
}

void SerialUi::mostrarSaldo(const Saldo& s) {
  Serial.println("┌─ SALDO ───────────────");
  Serial.printf("│ %s\n", formatarReais(s.saldoCentavos).c_str());
  Serial.println("└───────────────────────");
}

void SerialUi::mostrarMetas(const Meta* metas, size_t qtd) {
  Serial.println("┌─ METAS ───────────────");
  if (qtd == 0) {
    Serial.println("│ (sem metas)");
  }
  for (size_t i = 0; i < qtd; i++) {
    const Meta& m = metas[i];
    // TODO: desenhar uma barra de progresso a partir de m.percentualAtingido.
    Serial.printf("│ %s %s  %d%%\n",
                  m.emoji.c_str(), m.descricao.c_str(), m.percentualAtingido);
  }
  Serial.println("└───────────────────────");
}

void SerialUi::mostrarQuiz(const QuizPergunta& p) {
  Serial.println("┌─ QUIZ ────────────────");
  Serial.printf("│ %s\n", p.enunciado.c_str());
  for (int i = 0; i < p.numAlternativas; i++) {
    Serial.printf("│  [%d] %s\n", i, p.alternativas[i].c_str());
  }
  Serial.println("└───────────────────────");
}

void SerialUi::mostrarResultadoQuiz(const QuizResultado& r) {
  Serial.printf("[QUIZ] acertou=%s recompensada=%s\n",
                r.acertou ? "sim" : "nao",
                r.recompensada ? "sim" : "nao");
}

void SerialUi::mostrarErro(ApiStatus status, const char* contexto) {
  // TODO(hardware): mapear pra LED/buzzer. Ex.: 401 -> LED vermelho fixo.
  const char* txt = "?";
  switch (status) {
    case ApiStatus::NaoAutorizado: txt = "401 token invalido/revogado — precisa reparear"; break;
    case ApiStatus::Bloqueado:     txt = "403 bloqueado por regra (ex.: quiz off)";        break;
    case ApiStatus::SemConteudo:   txt = "404 sem conteudo agora";                          break;
    case ApiStatus::ErroRede:      txt = "erro de rede — retry com backoff";                break;
    default: break;
  }
  Serial.printf("[ERRO/%s] %s\n", contexto, txt);
}

void SerialUi::mostrarConectando() {
  Serial.println("[UI] conectando...");
}
