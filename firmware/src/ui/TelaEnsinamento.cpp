#include "ui/TelaEnsinamento.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"

// -----------------------------------------------------------------------------
// Geometria. Estes números espelham prisma/dados/tela.ts no back-end: é lá que
// o texto é medido em PIXEL contra esta mesma fonte antes de entrar no banco.
// Mudar um lado sem o outro faz o validador aprovar o que a tela corta.
// -----------------------------------------------------------------------------
static const int MARGEM        = 14;
static const int LARGURA_TEXTO = 292;
static const int Y_TITULO      = 48;
static const int Y_TEXTO       = 78;
static const int ALTURA_BOTAO  = 46;
static const int Y_BOTOES      = 240 - ALTURA_BOTAO - 8;

static void aoAvancar(lv_event_t* e) {
  static_cast<TelaEnsinamento*>(lv_event_get_user_data(e))->avancar();
}
static void aoVoltar(lv_event_t* e) {
  static_cast<TelaEnsinamento*>(lv_event_get_user_data(e))->voltarPagina();
}

void TelaEnsinamento::definirConteudo(const QuizPergunta& p) {
  titulo_ = p.ensinamentoTitulo;
  numPaginas_ = p.numPaginas;
  for (int i = 0; i < numPaginas_; i++) paginas_[i] = p.ensinamentoPaginas[i];
  pagina_ = 0;   // sempre recomeça: cada pergunta traz seu próprio ensinamento
}

void TelaEnsinamento::construir(lv_obj_t* raiz) {
  raiz_ = raiz;
  // corpo_ APONTA PARA LIXO neste ponto, e zerar não é zelo: é obrigatório.
  // O Navegador monta cada tela numa raiz nova e deixa o auto_del do
  // lv_scr_load_anim destruir a anterior INTEIRA - inclusive este corpo_, que
  // era filho dela. O ponteiro, porém, é membro da classe e sobrevive. Sem
  // este nullptr, o montar() abaixo faz lv_obj_del em memória já liberada e o
  // cofrinho reinicia na segunda pergunta do quiz.
  corpo_ = nullptr;
  Widgets::cabecalho(raiz, "Aprender");
  montar();
}

void TelaEnsinamento::montar() {
  // O corpo inteiro é refeito a cada página. Trocar o texto de um rótulo seria
  // mais barato, mas os botões mudam de papel ("Avançar" vira "Entendi!") e o
  // "Voltar" aparece e some — refazer evita um estado inconsistente na tela.
  if (corpo_) lv_obj_del(corpo_);
  corpo_ = lv_obj_create(raiz_);
  lv_obj_set_size(corpo_, 320, 240);
  lv_obj_align(corpo_, LV_ALIGN_TOP_LEFT, 0, 0);
  lv_obj_set_style_bg_opa(corpo_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(corpo_, 0, 0);
  lv_obj_set_style_pad_all(corpo_, 0, 0);
  // NAO CLICAVEL: este container cobre a tela inteira (320x240, em 0,0) e é
  // criado DEPOIS do cabeçalho, então fica por cima do botão voltar. No LVGL 8
  // o lv_obj_create já nasce com LV_OBJ_FLAG_CLICKABLE, e o container engolia
  // o toque - o botão de voltar simplesmente não respondia. Sem a marca de
  // clicável, o teste de acerto do LVGL atravessa e encontra o botão embaixo.
  lv_obj_clear_flag(corpo_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(corpo_, LV_OBJ_FLAG_CLICKABLE);

  // Contador no alto à direita: ocupa espaço que sobraria no cabeçalho e
  // libera a faixa de baixo inteira para o texto.
  if (numPaginas_ > 1) {
    String passo = String(pagina_ + 1) + " de " + String(numPaginas_);
    lv_obj_t* p = Widgets::pilula(corpo_, passo.c_str(), Tema::tileIcone(),
                                  Tema::azul(), Tema::fSecundario());
    lv_obj_align(p, LV_ALIGN_TOP_RIGHT, -MARGEM, 14);
  }

  if (titulo_.length()) {
    lv_obj_t* t = Widgets::texto(corpo_, titulo_.c_str(), Tema::fEnunciado(),
                                 Tema::tinta());
    lv_obj_set_width(t, LARGURA_TEXTO);
    lv_label_set_long_mode(t, LV_LABEL_LONG_WRAP);
    lv_obj_align(t, LV_ALIGN_TOP_LEFT, MARGEM, Y_TITULO);
  }

  lv_obj_t* txt = Widgets::texto(corpo_, paginas_[pagina_].c_str(),
                                 Tema::fCorpo(), Tema::tintaSuave());
  lv_obj_set_width(txt, LARGURA_TEXTO);
  lv_label_set_long_mode(txt, LV_LABEL_LONG_WRAP);
  lv_obj_align(txt, LV_ALIGN_TOP_LEFT, MARGEM, Y_TEXTO);

  const bool ultima = (pagina_ >= numPaginas_ - 1);
  const bool temVoltar = (pagina_ > 0);

  // Na primeira página não há para onde voltar dentro do ensinamento, então o
  // botão de avançar toma a largura toda. Botão desabilitado confunde criança;
  // botão que não existe, não.
  if (temVoltar) {
    lv_obj_t* b = Widgets::botaoNeutro(corpo_, "Voltar", 96, ALTURA_BOTAO,
                                       aoVoltar, this);
    lv_obj_align(b, LV_ALIGN_TOP_LEFT, MARGEM, Y_BOTOES);
  }

  lv_obj_t* a = Widgets::botaoNeutro(corpo_, ultima ? "Entendi!" : "Avançar",
                                     temVoltar ? 186 : LARGURA_TEXTO,
                                     ALTURA_BOTAO, aoAvancar, this);
  lv_obj_set_style_bg_color(a, Tema::verde(), 0);
  lv_obj_t* rot = lv_obj_get_child(a, 0);
  if (rot) lv_obj_set_style_text_color(rot, Tema::branco(), 0);
  lv_obj_align(a, LV_ALIGN_TOP_RIGHT, -MARGEM, Y_BOTOES);
}

void TelaEnsinamento::avancar() {
  if (pagina_ < numPaginas_ - 1) {
    pagina_++;
    montar();
    return;
  }
  // Acabou o ensinamento: volta para o quiz, que já tem a pergunta carregada
  // e vai montá-la. Nenhuma chamada de rede acontece nessa volta.
  Navegador::voltar();
}

void TelaEnsinamento::voltarPagina() {
  if (pagina_ > 0) {
    pagina_--;
    montar();
  }
}
