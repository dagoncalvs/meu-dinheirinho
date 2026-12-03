#pragma once
#include "domain/Models.h"
// =============================================================================
// Sessao — quem é esta criança e se ainda somos confiáveis pra API.
// Junta as três coisas que TODAS as telas precisam e nenhuma quer resolver
// sozinha: o token, a config (nome, mascote, cor) e a reação ao 401.
// =============================================================================
namespace Sessao {

  // Abre o NVS, resolve o token e arma o ApiClient. Chame no setup().
  void begin();

  // GET /device/config. Aplica cor e brilho no Tema. true = deu certo.
  bool carregarConfig();

  // Última config lida. Antes do primeiro carregarConfig(), vem zerada — as
  // telas devem tolerar nome vazio, e não esperar por ele.
  const DeviceConfig& config();

  // 401 em qualquer chamada: o token morreu e só um novo pareamento resolve.
  bool precisaReparear();

  // Há token utilizável agora? Falso no primeiro boot de um cofrinho novo e
  // depois de um 401 — os dois casos que levam à tela de pareamento.
  bool temToken();

  // true quando dá pra falar com /device/*: tem token e ele ainda não foi
  // rejeitado. É a condição que o loop() usa pra decidir o que vale tentar.
  bool autenticada();

  // Adota o token recém-pareado: grava no NVS, arma o ApiClient e derruba a
  // flag de 401. Sem reiniciar — a próxima chamada já sai autenticada.
  void definirToken(const String& token);

  // Passe por aqui o ApiStatus de QUALQUER chamada. Centraliza a reação ao
  // 401 (limpa o NVS, levanta a flag) pra que nenhuma tela tenha que lembrar.
  void tratarStatus(ApiStatus st);
}
