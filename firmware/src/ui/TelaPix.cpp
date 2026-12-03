#include "ui/TelaPix.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"
#include <Arduino.h>

void TelaPix::construir(lv_obj_t* raiz) {
  Widgets::cabecalho(raiz, "Receber");

  conteudo_ = lv_obj_create(raiz);
  lv_obj_set_size(conteudo_, 320, 192);
  lv_obj_align(conteudo_, LV_ALIGN_TOP_LEFT, 0, 48);
  lv_obj_set_style_bg_opa(conteudo_, LV_OPA_TRANSP, 0);
  lv_obj_set_style_border_width(conteudo_, 0, 0);
  lv_obj_set_style_pad_all(conteudo_, 0, 0);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(conteudo_, LV_OBJ_FLAG_CLICKABLE);

  carregado_ = false;
}

void TelaPix::atualizar() {
  if (carregado_) return;
  carregado_ = true;
  carregar();
  montar();
}

void TelaPix::carregar() {
  ApiStatus st = Rede::executar("pix", [&]{ return DeviceApi::getPix(dados_); });
  Sessao::tratarStatus(st);
  temChave_ = (st == ApiStatus::Ok);
  if (temChave_) return;

  // 404 aqui não é defeito: é o responsável que ainda não cadastrou a chave.
  // Merece texto próprio, senão vira "deu erro" e ninguém sabe o que fazer.
  motivo_ = (st == ApiStatus::SemConteudo)
                ? "Peça para um adulto cadastrar a chave PIX no aplicativo."
                : "Não consegui buscar os dados agora.";
}

void TelaPix::montar() {
  lv_obj_clean(conteudo_);

  if (!temChave_) {
    lv_obj_t* msg = Widgets::texto(conteudo_, motivo_.c_str(),
                                   Tema::fCorpo(), Tema::tintaSuave());
    lv_obj_set_width(msg, 272);
    lv_label_set_long_mode(msg, LV_LABEL_LONG_WRAP);
    lv_obj_set_style_text_align(msg, LV_TEXT_ALIGN_CENTER, 0);
    lv_obj_align(msg, LV_ALIGN_TOP_MID, 0, 50);
    return;
  }

  // O QR precisa de fundo claro e de uma margem de silêncio ao redor, senão
  // boa parte dos leitores não engata. Daí o cartão branco com folga.
  lv_obj_t* moldura = lv_obj_create(conteudo_);
  lv_obj_set_size(moldura, 182, 182);
  lv_obj_align(moldura, LV_ALIGN_TOP_LEFT, 12, 2);
  lv_obj_set_style_bg_color(moldura, lv_color_white(), 0);
  lv_obj_set_style_radius(moldura, 12, 0);
  lv_obj_set_style_border_width(moldura, 0, 0);
  lv_obj_set_style_pad_all(moldura, 0, 0);
  lv_obj_clear_flag(moldura, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(moldura, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_t* qr = lv_qrcode_create(moldura, 166, lv_color_black(), lv_color_white());
  lv_qrcode_update(qr, dados_.payload.c_str(), dados_.payload.length());
  lv_obj_center(qr);
  lv_obj_clear_flag(qr, LV_OBJ_FLAG_CLICKABLE);

  const int X = 206;        // à direita da moldura do QR
  const int COL = 100;      // largura da coluna de texto

  lv_obj_t* rot = Widgets::rotulo(conteudo_, "PAGAR PARA", Tema::tintaSuave());
  lv_obj_align(rot, LV_ALIGN_TOP_LEFT, X, 8);

  // Altura FIXA de 76 px (cabem quatro linhas): o nome do responsável vem do
  // cadastro e pode ser longo. Sem reserva de espaço, ele empurrava a chave e
  // a dica para baixo e escrevia por cima delas. Nome maior que isso é cortado
  // com reticências — perder o fim do nome é menos ruim que sobrepor.
  lv_obj_t* nome = Widgets::texto(conteudo_, dados_.nomeRecebedor.c_str(),
                                  Tema::fCorpo(), Tema::tinta());
  lv_obj_set_size(nome, COL, 76);
  lv_label_set_long_mode(nome, LV_LABEL_LONG_DOT);
  lv_obj_align(nome, LV_ALIGN_TOP_LEFT, X, 24);

  lv_obj_t* chave = Widgets::texto(conteudo_, dados_.chaveMascarada.c_str(),
                                   Tema::fRotulo(), Tema::tintaSuave());
  lv_obj_set_size(chave, COL, 28);
  lv_label_set_long_mode(chave, LV_LABEL_LONG_DOT);
  lv_obj_align(chave, LV_ALIGN_TOP_LEFT, X, 106);

  lv_obj_t* dica = Widgets::texto(conteudo_, "Aponte a câmera para o código",
                                  Tema::fRotulo(), Tema::tintaSuave());
  lv_obj_set_width(dica, COL);
  lv_label_set_long_mode(dica, LV_LABEL_LONG_WRAP);
  lv_obj_align(dica, LV_ALIGN_TOP_LEFT, X, 140);

  Serial.printf("[pix] payload com %u caracteres\n", (unsigned)dados_.payload.length());
}
