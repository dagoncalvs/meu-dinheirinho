#pragma once
#include <Arduino.h>   // String: praticamente toda tela monta texto
#include <lvgl.h>
#include "ui/Tema.h"
// =============================================================================
// Tela — contrato de uma tela do cofrinho. As 11 telas do design implementam
// isto; o Navegador não sabe nada além disso sobre elas.
//
// Ciclo de vida: o Navegador cria um objeto-raiz LVGL, pinta o fundo que a
// tela pede, chama construir(raiz), e destrói a raiz inteira quando a tela
// sai. Por isso NENHUMA tela precisa (nem deve) apagar os próprios widgets.
// =============================================================================
class Tela {
public:
  virtual ~Tela() {}

  // Fundo da tela. O design tem três famílias: conteúdo (claro), repouso
  // (gradiente do tema) e comemoração (verde/âmbar/azul de ponta a ponta).
  virtual Fundo fundo() const { return Tema::fundoClaro(); }

  // Monta os widgets dentro de `raiz`. Chamado toda vez que a tela entra.
  virtual void construir(lv_obj_t* raiz) = 0;

  // Chamado a cada volta do loop enquanto esta tela está visível. Cada tela
  // controla a própria cadência — o Navegador não impõe nenhuma.
  virtual void atualizar() {}

  // Tela fixa: o relógio de inatividade não a tira dali. Existe por causa do
  // pareamento, que fica minutos parado esperando um adulto digitar o código —
  // cair no repouso no meio disso esconderia justamente o que precisa ser lido.
  virtual bool fixa() const { return false; }

  virtual const char* nome() const = 0;
};
