#pragma once
#include <Arduino.h>
// =============================================================================
// WifiManager — conectar, manter de pé e, quando não há rede configurada,
// abrir o portal onde o responsável escolhe a rede de casa.
//
// NÃO BLOQUEIA em nada: o LVGL precisa seguir desenhando. Um boot com Wi-Fi
// ruim não pode congelar a tela, e o portal também é servido de dentro do
// tick(), chamado a cada volta do loop().
//
// Por que portal e não enviar a senha pelo app: o cofrinho não tem rede ANTES
// de ter Wi-Fi, então as credenciais não podem passar pelo back-end — seria
// circular. Elas têm que viajar por um enlace local direto, e o celular
// entrando numa rede que o próprio cofrinho cria é o jeito que funciona em
// qualquer telefone, sem app e sem Bluetooth.
// =============================================================================
namespace WifiManager {

  enum class Estado {
    SemCredencial,  // nunca foi configurado: o portal é o único caminho
    Conectando,     // tem credencial e está tentando
    Conectado,
    Falhou,         // tentou e não entrou (senha errada, rede sumiu)
  };

  // Lê credenciais do NVS (ou semeia do secrets.h uma única vez) e dispara a
  // conexão. Chame no setup().
  void begin();

  Estado estado();
  bool isConnected();
  bool temCredenciais();

  /** SSID gravado, para a tela dizer em qual rede está tentando entrar. */
  String redeConfigurada();

  // Chame no loop(): acompanha a conexão, reconecta com espaçamento e, quando
  // o portal está no ar, atende DNS e HTTP.
  void tick();

  // true UMA única vez a cada transição desconectado -> conectado.
  bool conectouAgora();
  // true UMA única vez a cada transição conectado -> desconectado.
  bool caiuAgora();

  // ---- portal de configuração -------------------------------------------
  void iniciarPortal();
  void pararPortal();
  bool portalAtivo();

  /** Nome da rede que o cofrinho cria, ex.: "Cofrinho-A1B2". */
  String nomeDoPortal();
  /** Senha WPA2 do portal, exibida na tela do cofrinho. */
  String senhaDoPortal();

  /** Borda: o responsável salvou credenciais novas no formulário. */
  bool recebeuCredenciais();

  // Apaga o que estiver gravado e volta para SemCredencial. É o "trocar de
  // rede" — usado ao mudar de casa ou quando a senha do Wi-Fi muda.
  void esquecerCredenciais();
}
