#pragma once
#include <lvgl.h>
#include <Arduino.h>
#include "ui/Tema.h"
// =============================================================================
// Widgets — as peças que se repetem no design 320x240. Medidas tiradas do
// arquivo do designer, não estimadas: cartão r15, tile de ícone r20-22,
// pílula r999, botão principal 292x56 r17.
// =============================================================================
namespace Widgets {

  // Cabeçalho das telas de conteúdo: chevron de voltar + título.
  // O chevron já navega de volta sozinho.
  void cabecalho(lv_obj_t* raiz, const char* titulo);

  // Pílula arredondada com texto — o jeito do design de mostrar valores e
  // estados ("Vale +R$ 2,00", "2 novas", "64%").
  lv_obj_t* pilula(lv_obj_t* pai, const char* texto, lv_color_t bg,
                   lv_color_t fg, const lv_font_t* fonte);

  // Desenha um glifo de QR com retângulos. Nasce de primitivas em vez de
  // imagem embarcada porque assim segue a cor do tema e não custa flash.
  void iconeQr(lv_obj_t* pai, int lado, lv_color_t cor);

  // Quadrado claro que segura um ícone (o "bed", o "gamepad" do design).
  lv_obj_t* tileIcone(lv_obj_t* pai, int lado, const char* simbolo,
                      lv_color_t corSimbolo);

  // Cartão branco sobre o fundo claro.
  lv_obj_t* cartao(lv_obj_t* pai, int w, int h);

  // Botão principal, largura total: 292x56, verde, texto branco 22px.
  lv_obj_t* botaoPrimario(lv_obj_t* pai, const char* texto,
                          lv_event_cb_t cb, void* userData);

  // Botão neutro (branco com texto tinta).
  // Botão de fechar redondo com um X.
  //
  // Existe separado do botaoNeutro por causa da FONTE: o botaoNeutro força
  // Tema::fCorpo() no rótulo, e as fontes Nunito embarcadas têm só ASCII,
  // Latin-1 e o travessão - nenhum símbolo do LVGL. Passar LV_SYMBOL_CLOSE
  // para ele desenha NADA, e o botão vira uma caixa vazia. Aqui o rótulo fica
  // com a fonte padrão do LVGL (Montserrat), que traz os símbolos. É o mesmo
  // motivo de o tileIcone não definir fonte.
  lv_obj_t* botaoFechar(lv_obj_t* pai, int lado, lv_event_cb_t cb,
                        void* userData);

  lv_obj_t* botaoNeutro(lv_obj_t* pai, const char* texto, int w, int h,
                        lv_event_cb_t cb, void* userData);

  // Rótulo em caixa alta com espaçamento — o "MEU SALDO", "APELIDO" do design.
  lv_obj_t* rotulo(lv_obj_t* pai, const char* texto, lv_color_t cor);

  lv_obj_t* texto(lv_obj_t* pai, const char* txt, const lv_font_t* fonte,
                  lv_color_t cor);

  // Texto que CABE na caixa que lhe foi dada.
  //
  // Nome de tarefa e de meta são escritos pelo responsável no app: "PS5" e
  // "Ajudar a lavar o banheiro" chegam na mesma caixa. Com fonte fixa, o
  // segundo quebra em duas linhas, cresce para baixo e passa POR CIMA do que
  // vem abaixo - a pílula de valor, o valor da meta. Foi o que apareceu no
  // teste de campo.
  //
  // Aqui a fonte é escolhida medindo o texto com a própria engine do LVGL
  // (lv_txt_get_size), da maior para a menor, até caber em `alturaMaxPx`. Se
  // nem a menor couber, o texto é cortado com reticências em vez de invadir o
  // vizinho: perder o fim da frase é ruim, esconder o botão é pior.
  lv_obj_t* textoAjustado(lv_obj_t* pai, const char* txt, int larguraPx,
                          int alturaMaxPx, lv_color_t cor);

  // ---- telas de comemoração (04, 06, 08, 09) ----
  // Todas têm a mesma anatomia: emblema num círculo, título grande, uma linha
  // de apoio e uma pílula. Só mudam cores e conteúdo.
  struct Comemoracao {
    const char* emblema     = "";          // texto dentro do círculo
    const lv_font_t* fEmblema = nullptr;   // nullptr = fonte padrão (símbolos)
    lv_color_t corEmblemaBg;
    lv_color_t corEmblemaFg;
    String titulo;
    String apoio;
    String pilula;                          // vazia = sem pílula
    bool   pilulaBranca = false;            // branca c/ texto colorido
    lv_color_t corPilulaTexto;
  };
  void comemoracao(lv_obj_t* raiz, const Comemoracao& c);
}
