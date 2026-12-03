#pragma once
#include "ui/Tela.h"
// =============================================================================
// TelaMesada — tela 09 do design. Não é alcançada pelo menu: aparece sozinha
// quando um DEPÓSITO novo é detectado no extrato durante o polling da tela de
// repouso. É o mais perto de "push" que esta arquitetura permite — não há
// canal do servidor pro dispositivo (Seção 7 do guia), então quem descobre a
// mesada é o próprio cofrinho, comparando o extrato com o que já tinha visto.
// =============================================================================
class TelaMesada : public Tela {
public:
  void definirDeposito(long valorCentavos, long saldoCentavos, const String& descricao) {
    valor_ = valorCentavos;
    saldo_ = saldoCentavos;
    descricao_ = descricao;
  }

  Fundo fundo() const override { return Tema::fundoSucesso(); }
  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "mesada"; }

private:
  long   valor_ = 0;
  long   saldo_ = 0;
  String descricao_;
};
