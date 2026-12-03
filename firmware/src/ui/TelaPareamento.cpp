#include "ui/TelaPareamento.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "net/WifiManager.h"
#include "services/DeviceApi.h"
#include <Arduino.h>

// Medidas do design (320x240, respiro de 13x14): cartão 118, coluna de texto
// a partir de 144, e seis caixas de 43x38 com 6 de intervalo — 16 + 5*49 + 43
// fecha em 304, sobrando a mesma margem dos dois lados.
static const int CARTAO     = 118;
static const int COL_X      = 144;
static const int COL_W      = 162;
static const int CX_DIGITO  = 43;
static const int CY_DIGITO  = 38;
static const int X_DIGITO   = 16;
static const int PASSO      = 49;
static const int Y_DIGITO   = 189;

// O --blue-d do design. Sobre o #EAF1FF das caixas dá 7,2:1 — os dígitos
// precisam ser lidos de longe, por um adulto que está segurando o celular.
static const uint32_t AZUL_ESCURO = 0x1D4ED8;


void TelaPareamento::construir(lv_obj_t* raiz) {
  lv_obj_t* card = Widgets::cartao(raiz, CARTAO, CARTAO);
  lv_obj_align(card, LV_ALIGN_TOP_LEFT, 14, 33);

  lv_obj_t* mascote = lv_img_create(card);
  lv_img_set_src(mascote, Tema::mascoteConfig(Sessao::config().porquinhoId));
  lv_img_set_zoom(mascote, 290);   // 84x70 -> ~95x79, preenche o cartão
  lv_obj_center(mascote);
  lv_obj_clear_flag(mascote, LV_OBJ_FLAG_CLICKABLE);

  lblTitulo_ = Widgets::texto(raiz, "Peça um adulto", Tema::fEnunciado(), Tema::tinta());
  lv_obj_set_width(lblTitulo_, COL_W);
  lv_label_set_long_mode(lblTitulo_, LV_LABEL_LONG_WRAP);
  lv_obj_align(lblTitulo_, LV_ALIGN_TOP_LEFT, COL_X, 42);

  lblApoio_ = Widgets::texto(raiz,
      "No app Meu Dinheirinho, toque em \"Parear cofrinho\" e digite:",
      Tema::fSecundario(), Tema::tintaSuave());
  lv_obj_set_width(lblApoio_, COL_W);
  lv_label_set_long_mode(lblApoio_, LV_LABEL_LONG_WRAP);
  lv_obj_align(lblApoio_, LV_ALIGN_TOP_LEFT, COL_X, 86);

  // O rótulo é também a linha de status: é o único lugar onde cabe dizer
  // "procurando o Wi-Fi" sem inventar espaço que o design não tem.
  lblRotulo_ = Widgets::rotulo(raiz, "", Tema::tintaSuave());
  lv_obj_align(lblRotulo_, LV_ALIGN_TOP_LEFT, X_DIGITO, 171);

  for (int i = 0; i < 6; i++) {
    lv_obj_t* caixa = lv_obj_create(raiz);
    lv_obj_set_size(caixa, CX_DIGITO, CY_DIGITO);
    lv_obj_align(caixa, LV_ALIGN_TOP_LEFT, X_DIGITO + i * PASSO, Y_DIGITO);
    lv_obj_set_style_bg_color(caixa, Tema::tileIcone(), 0);   // #EAF1FF
    lv_obj_set_style_radius(caixa, 10, 0);
    lv_obj_set_style_border_width(caixa, 0, 0);
    lv_obj_set_style_pad_all(caixa, 0, 0);
    lv_obj_clear_flag(caixa, LV_OBJ_FLAG_SCROLLABLE);
    lv_obj_clear_flag(caixa, LV_OBJ_FLAG_CLICKABLE);   // nada aqui é botão

    lblDigito_[i] = Widgets::texto(caixa, "", Tema::fTitulo(),
                                   lv_color_hex(AZUL_ESCURO));
    lv_obj_center(lblDigito_[i]);
  }

  pintar();
}

void TelaPareamento::atualizar() {
  // Pareou: a tela fica alguns segundos no nome da criança pra que a troca não
  // pareça um susto, e só então devolve ao repouso.
  if (fase_ == Fase::Pareado) {
    if (millis() - momentoOk_ > 2500) Navegador::voltarAoInicio();
    return;
  }

  if (!WifiManager::isConnected()) {
    if (fase_ != Fase::SemRede) { fase_ = Fase::SemRede; pintar(); }
    return;
  }
  if (fase_ == Fase::SemRede) {        // a rede voltou: recomeça do zero
    fase_ = Fase::Pedindo;
    proximaAcao_ = 0;
    pintar();
  }

  if (millis() < proximaAcao_) return;

  if (dados_.codigoDispositivo.length() == 0) pedirCodigo();
  else                                        consultar();
}

void TelaPareamento::pedirCodigo() {
  Pareamento novo;
  ApiStatus st = Rede::executar("pareamento-iniciar",
      [&] { return DeviceApi::iniciarPareamento(novo); });
  // De propósito SEM Sessao::tratarStatus: este endpoint é público e um 401
  // aqui não diria nada sobre o token — levantar a flag de "reparear" no meio
  // do pareamento seria ruído.

  if (st != ApiStatus::Ok) {
    fase_ = Fase::Falhou;
    proximaAcao_ = millis() + 5000;
    pintar();
    return;
  }

  dados_ = novo;
  fase_ = Fase::Mostrando;
  proximaAcao_ = millis() + (uint32_t)dados_.intervaloSegundos * 1000;
  pintar();
}

void TelaPareamento::consultar() {
  Pareamento r = dados_;
  ApiStatus st = Rede::executar("pareamento-consultar",
      [&] { return DeviceApi::consultarPareamento(dados_.codigoDispositivo, r); });

  if (st == ApiStatus::SemConteudo) {
    // 404: o código foi resgatado por outra consulta ou já não existe. Não há
    // o que esperar — descarta e pede outro na próxima volta.
    Serial.println("[pareamento] codigo morto, pedindo outro");
    dados_.codigoDispositivo = "";
    dados_.codigoUsuario = "";
    fase_ = Fase::Pedindo;
    proximaAcao_ = 0;
    pintar();
    return;
  }

  if (st != ApiStatus::Ok) {
    fase_ = Fase::Falhou;
    proximaAcao_ = millis() + 5000;
    pintar();
    return;
  }

  if (r.estado == PareamentoEstado::Expirado) {
    dados_.codigoDispositivo = "";
    dados_.codigoUsuario = "";
    fase_ = Fase::Pedindo;
    proximaAcao_ = 0;
    pintar();
    return;
  }

  if (r.estado == PareamentoEstado::Pareado) {
    // Este token só é entregue UMA vez. Gravar antes de qualquer outra coisa:
    // um reset aqui no meio perderia o pareamento e exigiria refazer tudo.
    Sessao::definirToken(r.token);
    dados_.codigoDispositivo = "";   // o segredo já cumpriu o papel
    dados_.nomeCrianca = r.nomeCrianca;
    fase_ = Fase::Pareado;
    momentoOk_ = millis();
    Sessao::carregarConfig();        // nome, cor e brilho da criança nova
    pintar();
    return;
  }

  dados_.codigoUsuario = r.codigoUsuario;
  proximaAcao_ = millis() + (uint32_t)dados_.intervaloSegundos * 1000;
  pintar();
}

void TelaPareamento::pintar() {
  if (!lblRotulo_) return;

  // Sem código, as caixas ficam vazias em vez de ganharem um símbolo de
  // espera: elas já têm fundo próprio, então o lugar dos seis dígitos continua
  // desenhado e a tela não encolhe e cresce a cada troca de estado.
  bool temCodigo = (fase_ == Fase::Mostrando && dados_.codigoUsuario.length() == 6);
  for (int i = 0; i < 6; i++) {
    if (!lblDigito_[i]) continue;
    char c[2] = {'\0', '\0'};
    if (temCodigo) c[0] = dados_.codigoUsuario[i];
    lv_label_set_text(lblDigito_[i], c);
  }

  switch (fase_) {
    case Fase::SemRede:
      lv_label_set_text(lblRotulo_, "PROCURANDO O WI-FI");
      break;
    case Fase::Pedindo:
      lv_label_set_text(lblRotulo_, "PEDINDO UM CÓDIGO");
      break;
    case Fase::Mostrando:
      lv_label_set_text(lblRotulo_, "CÓDIGO DO COFRINHO");
      break;
    case Fase::Falhou:
      lv_label_set_text(lblRotulo_, "SEM RESPOSTA — TENTANDO DE NOVO");
      break;
    case Fase::Pareado: {
      lv_label_set_text(lblRotulo_, "PRONTO!");
      String oi = "Oi, " + dados_.nomeCrianca + "!";
      lv_label_set_text(lblTitulo_, oi.c_str());
      lv_label_set_text(lblApoio_, "Agora este cofrinho é seu.");
      break;
    }
  }
}
