#pragma once
#include "ui/Tela.h"
#include "domain/Models.h"
// =============================================================================
// TelaPareamento — tela 10 do design, agora como desenhada.
//
// O cofrinho não tem câmera nem teclado, então ele não consegue RECEBER um
// token de 43 caracteres: ele EXIBE um código de 6 dígitos e o responsável
// digita no app. É o mesmo fluxo de TV e console (RFC 8628, Device
// Authorization Grant) — e por isso os seis quadradinhos do design são
// implementáveis, coisa que a versão anterior desta tela julgou impossível.
//
// O que está na tela é público: qualquer um na sala lê os seis dígitos. Eles
// sozinhos não entregam nada — quem busca o token é o `codigoDispositivo`,
// segredo que fica só na RAM e nunca aparece nem na tela nem no Serial.
//
// É uma tela fixa: fica minutos parada esperando um adulto, e o relógio de
// inatividade não pode levá-la de volta ao repouso no meio disso.
// =============================================================================
class TelaPareamento : public Tela {
public:
  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  bool fixa() const override { return true; }
  const char* nome() const override { return "pareamento"; }

private:
  // Cada estado tem um texto próprio no rótulo de baixo: é a única linha de
  // status que cabe sem brigar com o desenho.
  enum class Fase { SemRede, Pedindo, Mostrando, Pareado, Falhou };

  void pedirCodigo();
  void consultar();
  void pintar();

  Pareamento dados_;
  Fase       fase_ = Fase::SemRede;
  uint32_t   proximaAcao_ = 0;   // millis() da próxima chamada de rede
  uint32_t   momentoOk_   = 0;   // quando pareou, pra dar tempo de ler o nome

  lv_obj_t* lblTitulo_   = nullptr;
  lv_obj_t* lblApoio_    = nullptr;
  lv_obj_t* lblRotulo_   = nullptr;
  lv_obj_t* lblDigito_[6] = {nullptr};
};
