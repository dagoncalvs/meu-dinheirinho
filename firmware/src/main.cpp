// =============================================================================
// Cofrinho — Meu Dinheirinho (CYD ESP32-2432S028, paisagem 320x240).
//
// Este arquivo é só o ORQUESTRADOR: liga os módulos e agenda o loop. Toda a
// lógica mora em net/ storage/ services/ input/ ui/ app/. Se algo aqui começar
// a "saber" regra de tela ou de API, está no lugar errado.
//
// Estado das fases em ROADMAP_FIRMWARE.md.
// =============================================================================
#include <Arduino.h>
#include <time.h>

#include "config.h"
#include "secrets.h"

#include "net/WifiManager.h"
#include "services/DeviceApi.h"
#include "input/Touch.h"
#include "storage/DeviceStore.h"
#include "app/Sessao.h"
#include "ui/Display.h"
#include "ui/Calibracao.h"
#include "ui/Navegador.h"
#include "ui/TelaRepouso.h"
#include "ui/TelaMenu.h"
#include "ui/TelaTarefas.h"
#include "ui/TelaTarefaFeita.h"
#include "ui/TelaMetas.h"
#include "ui/TelaMetaAtingida.h"
#include "ui/TelaQuiz.h"
#include "ui/TelaQuizResultado.h"
#include "ui/TelaEnsinamento.h"
#include "ui/TelaMesada.h"
#include "ui/TelaConfig.h"
#include "ui/TelaPareamento.h"
#include "ui/TelaWifi.h"
#include "ui/TelaPix.h"
#include "ui/SerialDiag.h"
#include "net/Rede.h"
#include "ui/Som.h"

// As telas vivem pelo tempo todo do firmware — o que o Navegador cria e
// destrói são os widgets, não estes objetos. Estáticas, sem heap.
static TelaRepouso       telaRepouso;
static TelaMenu          telaMenu;
static TelaTarefas       telaTarefas;
static TelaTarefaFeita   telaTarefaFeita;
static TelaMetas         telaMetas;
static TelaMetaAtingida  telaMetaAtingida;
static TelaQuiz          telaQuiz;
static TelaQuizResultado telaQuizResultado;
static TelaEnsinamento   telaEnsinamento;
static TelaMesada        telaMesada;
static TelaConfig        telaConfig;
static TelaPareamento    telaPareamento;
static TelaWifi          telaWifi;
static TelaPix           telaPix;

static bool     configCarregada = false;
static uint32_t proximaTentativaConfig = 0;

void setup() {
  Serial.begin(115200);
  delay(300);
  Serial.println("\n[cofrinho] iniciando");

  Display::begin();

  DeviceStore::begin();
  Touch::begin();
  Touch::registrarLvgl();
  Calibracao::executarSePreciso();

  Sessao::begin();

  // O grafo de telas é montado aqui, num lugar só: nenhuma tela precisa
  // conhecer a classe das outras, só receber pra onde levar.
  telaMenu.definirDestinos(&telaTarefas, &telaMetas, &telaQuiz, &telaConfig);
  telaMenu.definirPix(&telaPix);
  telaTarefas.definirDestino(&telaTarefaFeita);
  telaMetas.definirDestino(&telaMetaAtingida);
  telaQuiz.definirDestino(&telaQuizResultado);
  telaQuiz.definirEnsinamento(&telaEnsinamento);
  telaRepouso.definirMenu(&telaMenu);
  telaRepouso.definirMesada(&telaMesada);   // aparece sozinha, não pelo menu
  Navegador::begin(&telaRepouso);

  Som::begin();
  Rede::begin(Display::bombear, Navegador::temPedidoPendente);
  WifiManager::begin();
  configTime(-3 * 3600, 0, "pool.ntp.org", "time.google.com");  // Brasília (UTC-3)
  SerialDiag::ajuda();
}

void loop() {
  Display::bombear();
  WifiManager::tick();

  if (WifiManager::conectouAgora()) {
    // Health check: separa "API fora do ar" de "token rejeitado" antes que o
    // primeiro 401 apareça e confunda o diagnóstico.
    bool apiViva = Rede::executar("health", []{ return DeviceApi::checkHealth(); }) == ApiStatus::Ok;
    Serial.printf("[health] %s\n", apiViva ? "ok" : "sem resposta");
    configCarregada = false;        // reconectou: vale reler nome, cor e brilho
    proximaTentativaConfig = 0;     // e reler já, sem esperar a cadência
  }

  // A configuração tem uma ordem obrigatória: rede, depois criança. O código
  // de pareamento só existe se o cofrinho conseguir falar com o back-end, e
  // falar com o back-end depende do Wi-Fi. Por isso o portal vem primeiro.
  //
  // As duas condições são ESTADO, não evento: quando cada etapa conclui, ela
  // deixa de valer sozinha — sem flag pra zerar e sem reiniciar.
  const WifiManager::Estado estadoWifi = WifiManager::estado();
  const bool precisaConfigurarWifi =
      estadoWifi == WifiManager::Estado::SemCredencial ||
      estadoWifi == WifiManager::Estado::Falhou;

  if (precisaConfigurarWifi) {
    if (!WifiManager::portalAtivo()) WifiManager::iniciarPortal();
    if (Navegador::atual() != &telaWifi) Navegador::irDoZero(&telaWifi);
  } else if (WifiManager::isConnected()) {
    if (!Sessao::autenticada()) {
      if (Navegador::atual() != &telaPareamento) Navegador::irDoZero(&telaPareamento);
      configCarregada = false;   // a criança pode ser outra quando voltar
    } else if (Navegador::atual() == &telaWifi) {
      // Rede resolvida e token válido: não há mais nada a configurar. Sair
      // daqui só depois de CONECTADO deixa o adulto ver que deu certo.
      Navegador::voltarAoInicio();
    }
  }
  // Entre salvar a senha e a conexão subir, o estado é Conectando: nenhuma das
  // condições acima vale, a tela de Wi-Fi fica no ar e mostra o progresso.

  if (Sessao::autenticada() && WifiManager::isConnected()) {
    // A releitura tem cadência própria: sem ela, uma config que falha vira
    // uma chamada bloqueante a cada volta do loop.
    if (!configCarregada && millis() >= proximaTentativaConfig) {
      proximaTentativaConfig = millis() + POLL_SALDO_MS;
      if (Sessao::carregarConfig()) {
        configCarregada = true;
        // Só repinta se a tela de repouso for a que está no ar: em qualquer
        // outra, os widgets dela já foram destruídos pelo Navegador.
        if (Navegador::atual() == &telaRepouso) telaRepouso.aplicarSaudacao();
      }
    }
  }

  // FORA da condição acima de propósito. Estava dentro, e isso tornava o
  // comando 'w' (esquecer o Wi-Fi) inalcançável exatamente quando era
  // necessário: sem Wi-Fi, o diagnóstico não era lido, e a única ferramenta
  // para consertar o Wi-Fi exigia ter Wi-Fi.
  SerialDiag::tick();

  Navegador::tick();
  Som::tick();
  delay(5);
}
