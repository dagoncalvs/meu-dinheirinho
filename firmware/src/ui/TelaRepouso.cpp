#include "ui/TelaRepouso.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"
#include "config.h"
#include <Arduino.h>
#include <time.h>

static const char* DIAS[]  = {"domingo", "segunda", "terça", "quarta",
                              "quinta", "sexta", "sábado"};
static const char* MESES[] = {"janeiro", "fevereiro", "março", "abril",
                              "maio", "junho", "julho", "agosto",
                              "setembro", "outubro", "novembro", "dezembro"};

// Qualquer toque abre o menu — é o gesto mais provável de uma criança, e o
// design não prevê nenhum outro aqui.
static void aoTocar(lv_event_t* e) {
  TelaRepouso* self = (TelaRepouso*)lv_event_get_user_data(e);
  Navegador::ir(self->menu());
}

void TelaRepouso::construir(lv_obj_t* raiz) {
  lbl_saudacao_ = Widgets::texto(raiz, "Olá!", Tema::fCorpo(), Tema::branco());
  lv_obj_align(lbl_saudacao_, LV_ALIGN_TOP_LEFT, 16, 14);

  lbl_relogio_ = Widgets::texto(raiz, "--:--", Tema::fRelogio(), Tema::branco());
  lv_obj_align(lbl_relogio_, LV_ALIGN_TOP_LEFT, 14, 32);

  lbl_data_ = Widgets::texto(raiz, "", Tema::fSecundario(), Tema::branco());
  lv_obj_set_style_text_opa(lbl_data_, LV_OPA_80, 0);
  lv_obj_align(lbl_data_, LV_ALIGN_TOP_LEFT, 16, 88);

  img_mascote_ = lv_img_create(raiz);
  lv_img_set_src(img_mascote_, Tema::mascoteRepouso(Sessao::config().porquinhoId));
  lv_obj_align(img_mascote_, LV_ALIGN_TOP_RIGHT, -12, 14);

  // Cartão de saldo translúcido (no design, branco a 26% sobre o gradiente).
  lv_obj_t* card = lv_obj_create(raiz);
  lv_obj_set_size(card, 292, 88);
  lv_obj_align(card, LV_ALIGN_TOP_LEFT, 14, 136);
  lv_obj_set_style_bg_color(card, Tema::branco(), 0);
  lv_obj_set_style_bg_opa(card, LV_OPA_20, 0);
  lv_obj_set_style_radius(card, 16, 0);
  lv_obj_set_style_border_width(card, 1, 0);
  lv_obj_set_style_border_color(card, Tema::branco(), 0);
  lv_obj_set_style_border_opa(card, LV_OPA_30, 0);
  lv_obj_set_style_pad_all(card, 12, 0);
  lv_obj_clear_flag(card, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(card, LV_OBJ_FLAG_CLICKABLE);   // a raiz é que responde

  lv_obj_t* moeda = lv_obj_create(card);
  lv_obj_set_size(moeda, 18, 18);
  lv_obj_align(moeda, LV_ALIGN_TOP_LEFT, 0, 0);
  lv_obj_set_style_bg_color(moeda, Tema::ambar(), 0);
  lv_obj_set_style_radius(moeda, LV_RADIUS_CIRCLE, 0);
  lv_obj_set_style_border_width(moeda, 0, 0);
  lv_obj_set_style_pad_all(moeda, 0, 0);
  lv_obj_clear_flag(moeda, LV_OBJ_FLAG_CLICKABLE);
  lv_obj_t* cifrao = Widgets::texto(moeda, "R$", Tema::fRotulo(), Tema::branco());
  lv_obj_center(cifrao);

  lv_obj_t* rot = Widgets::rotulo(card, "MEU SALDO", Tema::branco());
  lv_obj_align(rot, LV_ALIGN_TOP_LEFT, 24, 4);

  lv_obj_t* pre = Widgets::texto(card, "R$", Tema::fCorpo(), Tema::branco());
  lv_obj_align(pre, LV_ALIGN_TOP_LEFT, 0, 40);

  lbl_inteiros_ = Widgets::texto(card, "--", Tema::fSaldo(), Tema::branco());
  lv_obj_align(lbl_inteiros_, LV_ALIGN_TOP_LEFT, 24, 22);

  lbl_centavos_ = Widgets::texto(card, ",--", Tema::fCorpo(), Tema::branco());
  lv_obj_align_to(lbl_centavos_, lbl_inteiros_, LV_ALIGN_OUT_RIGHT_BOTTOM, 2, -6);

  lbl_badge_ = Widgets::pilula(card, "", Tema::branco(), Tema::branco(),
                               Tema::fSecundario());
  lv_obj_set_style_bg_opa(lbl_badge_, LV_OPA_30, 0);
  lv_obj_align(lbl_badge_, LV_ALIGN_RIGHT_MID, 0, 6);

  lbl_status_ = Widgets::texto(raiz, "Conectando ao Wi-Fi...",
                               Tema::fRotulo(), Tema::branco());
  lv_obj_set_style_text_opa(lbl_status_, LV_OPA_70, 0);
  lv_obj_align(lbl_status_, LV_ALIGN_BOTTOM_MID, 0, -2);

  lv_obj_add_flag(raiz, LV_OBJ_FLAG_CLICKABLE);
  lv_obj_add_event_cb(raiz, aoTocar, LV_EVENT_CLICKED, this);

  proximoResumo_ = 0;
  aplicarSaudacao();
  if (temResumo_) {
    pintarResumo(ultimoResumo_);
    lv_label_set_text(lbl_status_, "toque para abrir o menu");
  }
}

void TelaRepouso::aplicarSaudacao() {
  const String& nome = Sessao::config().nome;
  if (nome.length()) {
    lv_label_set_text(lbl_saudacao_, (String("Olá, ") + nome + "!").c_str());
  }
  lv_img_set_src(img_mascote_, Tema::mascoteRepouso(Sessao::config().porquinhoId));
}

void TelaRepouso::atualizar() {
  if (Sessao::precisaReparear()) {
    lv_label_set_text(lbl_status_, "peça um adulto para parear de novo");
    return;
  }
  uint32_t agora = millis();
  if (agora >= proximoRelogio_) {
    proximoRelogio_ = agora + 1000;
    atualizarRelogio();
  }
  if (agora >= proximoResumo_) {
    proximoResumo_ = agora + POLL_SALDO_MS;
    atualizarResumo();
  }
}

void TelaRepouso::atualizarRelogio() {
  struct tm t;
  if (!getLocalTime(&t, 0)) return;
  char hhmm[6];
  snprintf(hhmm, sizeof(hhmm), "%02d:%02d", t.tm_hour, t.tm_min);
  lv_label_set_text(lbl_relogio_, hhmm);
  String d = String(DIAS[t.tm_wday]) + " · " + t.tm_mday + " de " + MESES[t.tm_mon];
  lv_label_set_text(lbl_data_, d.c_str());
}

void TelaRepouso::atualizarResumo() {
  Resumo r;
  ApiStatus st = Rede::executar("resumo", [&]{ return DeviceApi::getResumo(r); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) {
    // Falhou: NÃO apaga a tela. O saldo de cinco minutos atrás é muito mais
    // útil pra criança do que um traço — só precisa estar rotulado como velho.
    lv_label_set_text(lbl_status_,
        Sessao::precisaReparear() ? "peça um adulto para parear de novo"
        : temResumo_              ? "sem conexão — último saldo conhecido"
                                  : "sem conexão");
    return;
  }

  ultimoResumo_ = r;
  temResumo_ = true;
  pintarResumo(r);
  lv_label_set_text(lbl_status_, "toque para abrir o menu");
  Serial.printf("[resumo] saldo=%ld delta=%ld\n", r.saldoCentavos, r.deltaSemanaCentavos);

  verificarDeposito(r.saldoCentavos);
}

void TelaRepouso::pintarResumo(const Resumo& r) {
  // O design separa a parte inteira (38px) dos centavos (menores), como o
  // app dos pais faz — o número grande é o que a criança lê de longe.
  String brl = Formato::reais(r.saldoCentavos);   // "R$ 1.234,50"
  int virg = brl.lastIndexOf(',');
  String inteiros = brl.substring(3, virg);       // sem o "R$ "
  String centavos = brl.substring(virg);
  lv_label_set_text(lbl_inteiros_, inteiros.c_str());
  lv_label_set_text(lbl_centavos_, centavos.c_str());
  lv_obj_align_to(lbl_centavos_, lbl_inteiros_, LV_ALIGN_OUT_RIGHT_BOTTOM, 2, -6);

  String b = (r.deltaSemanaCentavos >= 0 ? "+" : "") +
             Formato::reais(r.deltaSemanaCentavos) + " na semana";
  lv_label_set_text(lbl_badge_, b.c_str());
  lv_obj_align(lbl_badge_, LV_ALIGN_RIGHT_MID, 0, 6);
}

void TelaRepouso::verificarDeposito(long saldoAtual) {
  if (!mesada_) return;

  const size_t OLHAR = 5;   // o extrato vem do mais recente pro mais antigo
  TransacaoDispositivo itens[OLHAR];
  size_t qtd = 0;
  ApiStatus st = Rede::executar("extrato",
      [&]{ return DeviceApi::getExtrato(itens, OLHAR, qtd, OLHAR); });
  Sessao::tratarStatus(st);
  if (st != ApiStatus::Ok) return;

  for (size_t i = 0; i < qtd; i++) {
    if (itens[i].tipo != TransacaoTipo::Deposito) continue;

    if (!depositosIniciados_) {
      depositosIniciados_ = true;
      ultimoDeposito_ = itens[i].criadoEm;   // linha de base, sem comemorar
      return;
    }
    if (itens[i].criadoEm != ultimoDeposito_) {
      ultimoDeposito_ = itens[i].criadoEm;
      mesada_->definirDeposito(itens[i].valorCentavos, saldoAtual, itens[i].descricao);
      Navegador::ir(mesada_);
    }
    return;
  }
  depositosIniciados_ = true;
}
