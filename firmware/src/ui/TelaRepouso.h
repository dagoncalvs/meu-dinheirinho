#pragma once
#include "ui/Tela.h"
#include "ui/TelaMesada.h"
#include "domain/Models.h"
// =============================================================================
// TelaRepouso — tela 01 do design 320x240. Raiz da navegação.
// Gradiente do tema, relógio como elemento dominante (46px), mascote CLARO de
// 96x80 no canto e o cartão de saldo translúcido embaixo.
//
// O design 2,8" ELIMINOU o sparkline ("menos elementos decorativos, hierarquia
// mais curta"): a série continua vindo do /device/resumo, mas não é desenhada.
// =============================================================================
class TelaRepouso : public Tela {
public:
  void definirMenu(Tela* m) { menu_ = m; }
  Tela* menu() const { return menu_; }
  void definirMesada(TelaMesada* m) { mesada_ = m; }

  Fundo fundo() const override { return Tema::fundoRepouso(); }
  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "repouso"; }

  void aplicarSaudacao();

private:
  void atualizarRelogio();
  void atualizarResumo();
  void pintarResumo(const Resumo& r);
  void verificarDeposito(long saldoAtual);

  Tela*       menu_   = nullptr;
  TelaMesada* mesada_ = nullptr;

  lv_obj_t* lbl_saudacao_ = nullptr;
  lv_obj_t* lbl_relogio_  = nullptr;
  lv_obj_t* lbl_data_     = nullptr;
  lv_obj_t* lbl_inteiros_ = nullptr;
  lv_obj_t* lbl_centavos_ = nullptr;
  lv_obj_t* lbl_badge_    = nullptr;
  lv_obj_t* lbl_status_   = nullptr;
  lv_obj_t* img_mascote_  = nullptr;

  uint32_t proximoRelogio_ = 0;
  uint32_t proximoResumo_  = 0;

  // Último resumo confirmado. O objeto de tela é estático e sobrevive à
  // remontagem, então voltar do menu mostra o saldo na hora, e queda de rede
  // não apaga o valor conhecido.
  Resumo ultimoResumo_;
  bool   temResumo_ = false;

  String ultimoDeposito_;
  bool   depositosIniciados_ = false;
};
