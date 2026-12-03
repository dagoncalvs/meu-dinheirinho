#pragma once
#include "ui/Tela.h"
// =============================================================================
// Navegador — pilha de telas + volta automática ao repouso.
//
// Pilha (e não "trocar de tela") porque o design tem fluxos de ida e volta:
// menu -> tarefa -> tarefa concluída -> voltar pro menu. Quem empurra não
// precisa saber pra onde o "voltar" leva.
// =============================================================================
namespace Navegador {

  // Define a tela-raiz (repouso) e a exibe. A raiz nunca sai da pilha.
  void begin(Tela* raiz);

  void ir(Tela* destino);   // empilha e mostra

  // Esvazia a pilha até a raiz e empilha o destino. Serve pra interrupção —
  // perder o token no meio de "tarefa concluída" cancela o que a criança
  // estava fazendo, e empilhar por cima estouraria a pilha justamente ali.
  void irDoZero(Tela* destino);
  void voltar();            // desempilha (não faz nada se já está na raiz)
  void voltarAoInicio();    // esvazia a pilha até a raiz

  Tela* atual();

  // Há navegação pedida e ainda não executada? A camada de rede consulta isto
  // pra não insistir em retries enquanto o usuário espera trocar de tela.
  bool temPedidoPendente();

  // Chame no loop(): repassa o atualizar() da tela visível e devolve ao
  // repouso depois de TIMEOUT_TELA_MS sem toque.
  void tick();
}
