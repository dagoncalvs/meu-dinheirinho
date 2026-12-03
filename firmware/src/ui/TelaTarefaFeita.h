#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaTarefaFeita — tela 04 do design, com uma correção OBRIGATÓRIA.
//
// O design diz "Você ganhou +R$ 2,00 / Novo saldo: R$ 130,50". Isso seria
// MENTIRA no nosso fluxo: POST /device/tarefas/{id}/concluir não credita nada
// — só avisa o responsável, que credita depois de conferir (Seção 1 da
// arquitetura). Mostrar saldo novo aqui ensinaria a criança que apertar o
// botão cria dinheiro, e o saldo "voltaria atrás" no próximo refresh.
// Por isso a tela comemora o AVISO e deixa claro que a recompensa vem depois.
// =============================================================================
class TelaTarefaFeita : public Tela {
public:
  void definirTarefa(const Tarefa& t) { tarefa_ = t; }

  Fundo fundo() const override { return Tema::fundoSucesso(); }
  void construir(lv_obj_t* raiz) override;
  const char* nome() const override { return "tarefa-feita"; }

private:
  Tarefa tarefa_;
};
