#include "ui/TelaTarefas.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"
#include <Arduino.h>

struct AlvoPonto { TelaTarefas* tela; int indice; };
static AlvoPonto s_pontos[TelaTarefas::MAX];

static void aoTocarJaFiz(lv_event_t* e) {
  ((TelaTarefas*)lv_event_get_user_data(e))->concluir();
}
static void aoTocarPonto(lv_event_t* e) {
  AlvoPonto* a = (AlvoPonto*)lv_event_get_user_data(e);
  a->tela->irPara(a->indice);
}
static void aoArrastar(lv_event_t* e) {
  TelaTarefas* self = (TelaTarefas*)lv_event_get_user_data(e);
  lv_dir_t d = lv_indev_get_gesture_dir(lv_indev_get_act());
  if (d == LV_DIR_LEFT)  self->irPara(+1000);   // sentinelas: próximo
  if (d == LV_DIR_RIGHT) self->irPara(-1000);   // e anterior
}

void TelaTarefas::construir(lv_obj_t* raiz) {
  Widgets::cabecalho(raiz, "Tarefas de hoje");

  pontos_ = lv_obj_create(raiz);
  lv_obj_set_size(pontos_, 90, 12);
  lv_obj_align(pontos_, LV_ALIGN_TOP_RIGHT, -14, 21);
  lv_obj_set_style_bg_opa(pontos_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(pontos_, 0, 0);
  lv_obj_set_style_pad_all(pontos_, 0, 0);
  lv_obj_clear_flag(pontos_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(pontos_, LV_OBJ_FLAG_CLICKABLE);

  conteudo_ = lv_obj_create(raiz);
  lv_obj_set_size(conteudo_, 320, 186);
  lv_obj_align(conteudo_, LV_ALIGN_TOP_LEFT, 0, 54);
  lv_obj_set_style_bg_opa(conteudo_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(conteudo_, 0, 0);
  lv_obj_set_style_pad_all(conteudo_, 0, 0);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_add_event_cb(raiz, aoArrastar, LV_EVENT_GESTURE, this);

  carregado_ = false;
}

void TelaTarefas::atualizar() {
  if (!carregado_) {
    carregado_ = true;
    carregar();
    remontar_ = true;
  }
  if (remontar_) {
    remontar_ = false;
    montarConteudo();
    montarPontos();
  }
}

void TelaTarefas::carregar() {
  qtd_ = 0;
  ApiStatus st = Rede::executar("tarefas",
      [&]{ return DeviceApi::getTarefas(tarefas_, MAX, qtd_); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) qtd_ = 0;
  if (atual_ >= (int)qtd_) atual_ = 0;
}

// Pontinhos: o ativo vira uma barrinha, como no design.
void TelaTarefas::montarPontos() {
  lv_obj_clean(pontos_);
  if (qtd_ <= 1) return;

  int n = (int)qtd_ > 5 ? 5 : (int)qtd_;   // mais que isso vira poeira em 90px
  int x = 90;
  for (int i = n - 1; i >= 0; i--) {
    bool ativo = (i == atual_);
    int w = ativo ? 18 : 6;
    x -= w;
    lv_obj_t* p = lv_obj_create(pontos_);
    lv_obj_set_size(p, w, 6);
    lv_obj_set_pos(p, x, 3);
    lv_obj_set_style_bg_color(p, ativo ? Tema::azul() : Tema::trilho(), 0);
    lv_obj_set_style_radius(p, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_border_width(p, 0, 0);
    lv_obj_set_style_pad_all(p, 0, 0);
    lv_obj_clear_flag(p, LV_OBJ_FLAG_SCROLLABLE);
    s_pontos[i].tela = this;
    s_pontos[i].indice = i;
    lv_obj_add_event_cb(p, aoTocarPonto, LV_EVENT_CLICKED, &s_pontos[i]);
    x -= 6;
  }
}

void TelaTarefas::montarConteudo() {
  lv_obj_clean(conteudo_);

  if (qtd_ == 0) {
    lv_obj_t* v = Widgets::texto(conteudo_, "Nenhuma tarefa por enquanto",
                                 Tema::fCorpo(), Tema::tintaSuave());
    lv_obj_align(v, LV_ALIGN_TOP_MID, 0, 40);
    return;
  }

  const Tarefa& t = tarefas_[atual_];
  // DIAGNÓSTICO: o que a TELA está prestes a desenhar, já depois do parse.
  Serial.printf("[tela] atual=%d de %u | #%ld \"%s\" enum=%d -> %s\n",
                atual_, (unsigned)qtd_, t.id, t.descricao.c_str(), (int)t.status,
                t.status == TarefaStatus::Pendente ? "BOTAO Ja fiz" : "AGUARDANDO");

  lv_obj_t* ic = Widgets::tileIcone(conteudo_, 74, LV_SYMBOL_OK, Tema::azul());
  lv_obj_align(ic, LV_ALIGN_TOP_LEFT, 22, 6);

  // 56 px = duas linhas da fonte de título. Descrição de tarefa é escrita pelo
  // adulto e varia muito ("Arrumar a cama" x "Ajudar a lavar o banheiro"), por
  // isso a fonte se ajusta em vez de o texto vazar.
  lv_obj_t* titulo = Widgets::textoAjustado(conteudo_, t.descricao.c_str(),
                                            190, 56, Tema::tinta());
  lv_obj_align(titulo, LV_ALIGN_TOP_LEFT, 110, 10);

  lv_obj_t* vale = Widgets::pilula(conteudo_,
      (String("Vale +") + Formato::reais(t.valorCentavos)).c_str(),
      Tema::verdeClaro(), Tema::verde(), Tema::fCorpo());
  // Ancorada no FIM do título, não numa altura fixa: com uma linha ela fica
  // onde o design a desenhou; com duas, desce junto em vez de ser coberta.
  // O update_layout força o LVGL a calcular a altura real do título antes -
  // sem isso o align_to usa a medida velha.
  lv_obj_update_layout(conteudo_);
  lv_obj_align_to(vale, titulo, LV_ALIGN_OUT_BOTTOM_LEFT, 0, 8);

  if (t.status == TarefaStatus::Pendente) {
    lv_obj_t* b = Widgets::botaoPrimario(conteudo_, "Já fiz!", aoTocarJaFiz, this);
    lv_obj_align(b, LV_ALIGN_TOP_LEFT, 14, 114);
  } else {
    // CONCLUIDA: a criança já avisou. Estado, não botão — não há nada a fazer
    // aqui até o responsável aprovar no app.
    lv_obj_t* esp = lv_obj_create(conteudo_);
    lv_obj_set_size(esp, 292, 56);
    lv_obj_align(esp, LV_ALIGN_TOP_LEFT, 14, 114);
    lv_obj_set_style_bg_color(esp, Tema::ambarClaro(), 0);
    lv_obj_set_style_radius(esp, 17, 0);
    lv_obj_set_style_border_width(esp, 0, 0);
    lv_obj_clear_flag(esp, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_clear_flag(esp, LV_OBJ_FLAG_CLICKABLE);
    lv_obj_t* l = Widgets::texto(esp, "Aguardando aprovação",
                                 Tema::fCorpo(), Tema::ambarEscuro());
    lv_obj_center(l);
  }
}

void TelaTarefas::irPara(int indice) {
  if (qtd_ == 0) return;
  if (indice == 1000)       indice = (atual_ + 1) % (int)qtd_;
  else if (indice == -1000) indice = (atual_ + (int)qtd_ - 1) % (int)qtd_;
  if (indice < 0 || indice >= (int)qtd_ || indice == atual_) return;
  atual_ = indice;
  remontar_ = true;   // fora do callback: lv_obj_clean apagaria quem despacha
}

void TelaTarefas::concluir() {
  if (qtd_ == 0) return;
  long id = tarefas_[atual_].id;

  Tarefa atualizada;
  ApiStatus st = Rede::executar("concluir",
      [&]{ return DeviceApi::concluirTarefa(id, atualizada); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) {
    Serial.println("[tarefas] falhou ao avisar; a tela continua como estava");
    return;
  }

  tarefas_[atual_] = atualizada;
  if (feita_) {
    feita_->definirTarefa(atualizada);
    Navegador::ir(feita_);
  } else {
    remontar_ = true;
  }
}
