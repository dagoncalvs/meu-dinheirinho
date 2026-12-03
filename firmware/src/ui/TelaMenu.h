#pragma once
#include "ui/Tela.h"
// =============================================================================
// TelaMenu — tela 02 do design, adaptada de 480×272 pra 320×240.
// Ajustes (ver ROADMAP_FIRMWARE.md §2): header numa linha só, card de saldo
// compacto e os três atalhos lado a lado com 92px cada.
// Dados: GET /device/saldo + /device/tarefas + /device/metas, buscados na
// entrada da tela (não há polling aqui — ninguém fica parado neste menu).
// =============================================================================
class TelaMenu : public Tela {
public:
  // Destinos injetados: o menu não conhece as classes das telas de feature,
  // só sabe que são telas. Facilita trocá-las na Fase 4.
  void definirDestinos(Tela* tarefas, Tela* metas, Tela* quiz, Tela* config);

  // Botão de QR ao lado da engrenagem — leva à tela de recebimento por PIX.
  void definirPix(Tela* pix) { destPix_ = pix; }

  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "menu"; }

private:
  lv_obj_t* criarTile(lv_obj_t* pai, int x, const char* titulo,
                      const char* simbolo, lv_color_t corSimbolo,
                      lv_color_t bgPilula, lv_color_t fgPilula,
                      const char* badge, Tela* destino);
  void carregarDados();

  Tela* destTarefas_ = nullptr;
  Tela* destMetas_   = nullptr;
  Tela* destQuiz_    = nullptr;
  Tela* destConfig_  = nullptr;
  Tela* destPix_     = nullptr;

  lv_obj_t* lbl_saldo_       = nullptr;
  lv_obj_t* lbl_delta_       = nullptr;
  lv_obj_t* lbl_selos_       = nullptr;
  lv_obj_t* lbl_badgeTarefas_ = nullptr;
  lv_obj_t* lbl_badgeMetas_   = nullptr;

  // As buscas são bloqueantes. Se rodassem no construir(), o toque ficaria
  // ~2s sem resposta na tela ANTERIOR, antes do menu sequer aparecer.
  bool carregado_ = false;
};
