#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaPix — recebimento por QR. Alguém aponta o celular, paga, e o dinheiro cai
// DIRETO na conta do responsável: o cofrinho e a API nunca tocam no valor.
//
// Consequência importante, e que a tela deixa explícita: como o BR Code é
// estático, não existe confirmação automática de pagamento. O saldo da criança
// só muda quando o responsável registrar o depósito no app — e aí a tela de
// mesada aparece sozinha, pelo caminho que já existe.
// =============================================================================
class TelaPix : public Tela {
public:
  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "pix"; }

private:
  void carregar();
  void montar();

  lv_obj_t* conteudo_ = nullptr;

  PixBrCode dados_;
  bool   temChave_ = false;
  bool   carregado_ = false;
  String motivo_;
};
