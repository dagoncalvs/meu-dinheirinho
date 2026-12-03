#pragma once
#include "ui/Tela.h"
#include "ui/TelaMetaAtingida.h"
#include "domain/Models.h"
// =============================================================================
// TelaMetas — tela 05 do design: UMA meta por vez, com pontinhos e arrasto,
// igual às tarefas. `percentualAtingido` vem pronto da API e não é recalculado.
// Meta já atingida abre a comemoração (tela 06) ao toque.
//
// PONTOS TOCÁVEIS COM MENSAGEM
// Os testes de usabilidade mostraram que esta tela atrai muito mais toques que
// as outras: é o sonho da criança desenhado, e ela encosta nele. Antes esses
// toques caíam no vazio. Agora o nome da meta e a caixa "Faltam X" respondem
// com uma frase curta, e a frase RODA a cada toque - uma frase fixa ficaria
// velha no segundo toque, que é justamente quando a criança mais toca.
// =============================================================================
class TelaMetas : public Tela {
public:
  static const size_t MAX = 8;

  void definirDestino(TelaMetaAtingida* d) { atingida_ = d; }

  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  const char* nome() const override { return "metas"; }

  void irPara(int indice);
  void abrirConquista();

  void tocarFalta();   // caixa "Faltam X": frase sobre persistência
  void tocarSonho();   // nome e ícone da meta: frase sobre não desistir
  void fecharMensagem();

private:
  void carregar();
  void montarConteudo();
  void montarPontos();

  void abrirMensagem(const char* frase);

  TelaMetaAtingida* atingida_ = nullptr;

  lv_obj_t* raiz_     = nullptr;
  lv_obj_t* conteudo_ = nullptr;
  lv_obj_t* pontos_   = nullptr;

  // O modal vive na RAIZ, não em `conteudo_`: remontar o conteúdo (trocar de
  // meta) não pode apagá-lo por baixo do dedo da criança. Em troca, ele é
  // destruído junto com a raiz quando o Navegador troca de tela, e por isso
  // este ponteiro É ZERADO em construir() - sem isso ele aponta para memória
  // liberada, que foi exatamente o bug que reiniciava o cofrinho na
  // TelaEnsinamento.
  lv_obj_t* modal_ = nullptr;

  // Qual frase de cada conjunto vem no próximo toque.
  uint8_t giroFalta_ = 0;
  uint8_t giroSonho_ = 0;

  Meta   metas_[MAX];
  size_t qtd_ = 0;
  long   saldo_ = 0;
  int    atual_ = 0;
  bool   carregado_ = false;
  bool   remontar_  = false;
};
