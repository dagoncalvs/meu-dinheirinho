#pragma once
// =============================================================================
// config.h — parâmetros NÃO secretos do firmware.
// Pode ir pro Git à vontade. Segredos (Wi-Fi, token) ficam em secrets.h.
// =============================================================================

// URL base da API. Em dev, o IP da máquina que roda o backend na sua rede.
// Descubra no Mac com:  ipconfig getifaddr en0  (NUNCA "localhost" — o ESP32
// não alcança o próprio Mac; precisa do IP da LAN).
// Producao, atras da Cloudflare. O cofrinho valida o certificado contra as
// raizes de include/ca_raizes.h. Para voltar ao backend local, troque por
// "http://<ip-da-maquina>:3000" — o ApiClient escolhe o transporte pela URL.
static const char* BASE_URL = "https://api.goncalvescode.com.br";

// -----------------------------------------------------------------------------
// Display (CYD ESP32-2432S028) em PAISAGEM — tft.setRotation(1).
// Fica aqui porque o desenho (main) e a conversão do touch precisam do MESMO
// valor; duplicar era pedir pra um mudar e o outro não.
// -----------------------------------------------------------------------------
static const uint16_t SCR_W = 320;
static const uint16_t SCR_H = 240;

// -----------------------------------------------------------------------------
// Cadência de polling (ver Seção 6 do ESP32_FIRMWARE_GUIA.md).
// Valores em milissegundos.
// -----------------------------------------------------------------------------
// MANTIDO em 15s de propósito, e agora por um motivo novo: a conexão TLS é
// reaproveitada entre chamadas, e consultar com frequência é o que a mantém
// viva. Espaçar para 2-5 min deixaria a borda derrubar a conexão ociosa, e aí
// cada consulta voltaria a pagar os ~5s de handshake. Com reaproveitamento a
// consulta custa ~290ms, então 15s de cadência ocupa 2% do tempo.
static const unsigned long POLL_SALDO_MS = 15UL * 1000UL;
static const unsigned long POLL_METAS_MS = 15UL * 1000UL;  // DEV: 15s

// -----------------------------------------------------------------------------
// Timeouts e retry/backoff das requisições (ver Seção 5 do guia).
// -----------------------------------------------------------------------------
// 15s: o handshake TLS acrescenta 1 a 3 segundos a primeira conexao, e 8s
// ficava apertado numa rede lenta.
static const uint16_t HTTP_TIMEOUT_MS = 15000;

// Backoff progressivo pra falhas de rede/5xx: 2s, 5s, 15s. NÃO martelar a API.
static const unsigned long BACKOFF_MS[] = { 2000, 5000, 15000 };
static const size_t BACKOFF_LEN = sizeof(BACKOFF_MS) / sizeof(BACKOFF_MS[0]);

// -----------------------------------------------------------------------------
// Wi-Fi (ver WifiManager). A conexão NUNCA bloqueia o loop: o LVGL precisa
// continuar desenhando enquanto o rádio tenta se associar.
// -----------------------------------------------------------------------------
// Intervalo mínimo entre tentativas de reconexão. Sem isso, o tick() chamaria
// WiFi.reconnect() a cada volta do loop (~centenas por segundo com LVGL).
static const unsigned long WIFI_RETRY_MS = 5000;

// -----------------------------------------------------------------------------
// Touch XPT2046 (CYD ESP32-2432S028) — Fase 1.
// O painel resistivo fica num barramento SPI SEPARADO do display: o TFT_eSPI
// usa o VSPI (é o default da lib quando USE_HSPI_PORT não é definido, e as
// build_flags acima não definem), então o touch fica no HSPI.
// -----------------------------------------------------------------------------
static const int8_t TOUCH_CLK  = 25;
static const int8_t TOUCH_MISO = 39;  // só entrada — é o T_OUT do XPT2046
static const int8_t TOUCH_MOSI = 32;
static const int8_t TOUCH_CS   = 33;
static const int8_t TOUCH_IRQ  = 36;  // LOW enquanto há contato; a placa já tem pull-up

// O XPT2046 não acompanha os 40 MHz do display. 2 MHz é o ponto seguro.
static const uint32_t TOUCH_SPI_HZ = 2000000;

// Nº de leituras por amostragem. Pega-se a MEDIANA: painel resistivo produz
// picos isolados, e a mediana os descarta sem borrar o valor como a média faria.
static const int TOUCH_AMOSTRAS = 7;

// -----------------------------------------------------------------------------
// Aparência e navegação (Fase 3).
// -----------------------------------------------------------------------------
// Backlight do CYD. Mesmo pino do TFT_BL das build_flags, repetido aqui porque
// quem controla o brilho (Tema) não deve depender de um define do TFT_eSPI.
static const int PIN_BACKLIGHT = 21;

// corTema é anulável no banco (a criança pode nunca ter escolhido). Sem um
// padrão, a tela tentaria pintar com string vazia.
static const uint32_t COR_TEMA_PADRAO = 0x1D4ED8;

// Brilho nunca chega a zero: 0 apagaria a tela e pareceria defeito.
static const int BRILHO_MINIMO_PCT = 15;

// Inatividade que devolve o cofrinho à tela de repouso. O display fica ligado —
// é só navegação, não economia de energia (isso é assunto de outra fase).
//
// Eram 30s, medidos no ritmo de um adulto. No primeiro teste de campo a criança
// foi mandada de volta ao repouso NO MEIO DA LEITURA: quem está aprendendo a ler
// gasta muito mais tempo por linha, e o cofrinho interpretava leitura como
// abandono. Três minutos é o piso para um texto ser lido sem pressa.
static const unsigned long TIMEOUT_TELA_MS = 180UL * 1000UL;

// -----------------------------------------------------------------------------
// Som (Fase 5). O CYD traz um pequeno amplificador no GPIO26; o alto-falante
// é um conector JST e MUITAS placas vêm sem ele soldado. Sem alto-falante o
// código roda normalmente e não faz barulho nenhum.
// -----------------------------------------------------------------------------
static const int PIN_BUZZER = 26;
