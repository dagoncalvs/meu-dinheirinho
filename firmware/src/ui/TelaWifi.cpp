#include "ui/TelaWifi.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "net/WifiManager.h"
#include <Arduino.h>

static const int MARGEM = 14;
static const int QR_MOLDURA = 148;   // cartão branco em volta do QR
static const int QR_LADO = 132;
static const int COL_X = 174;        // coluna de texto, à direita do QR
static const int COL_W = 132;
static const uint32_t AZUL_ESCURO = 0x1D4ED8;

/**
 * QR no formato que o iOS e o Android reconhecem como "entrar nesta rede":
 *   WIFI:T:WPA;S:<nome>;P:<senha>;;
 * O responsável aponta a câmera para a telinha e toca em "Conectar-se à rede"
 * — sem procurar a rede numa lista nem digitar senha de oito dígitos. É o
 * mesmo QR dos cartazes de Wi-Fi de restaurante.
 *
 * Ponto-e-vírgula e barra invertida são separadores no formato e precisam de
 * escape. O nome que o cofrinho cria não tem nenhum dos dois, mas a função não
 * pode depender disso.
 */
static String payloadWifi(const String& nome, const String& senha) {
  auto escapar = [](const String& v) {
    String r;
    for (size_t i = 0; i < v.length(); i++) {
      char c = v[i];
      if (c == ';' || c == ',' || c == ':' || c == '\\' || c == '"') r += '\\';
      r += c;
    }
    return r;
  };
  return "WIFI:T:WPA;S:" + escapar(nome) + ";P:" + escapar(senha) + ";;";
}

/** Rótulo pequeno + valor, empilhados na coluna da direita. */
static lv_obj_t* campo(lv_obj_t* raiz, const char* rotulo, int y) {
  lv_obj_t* r = Widgets::rotulo(raiz, rotulo, Tema::tintaSuave());
  lv_obj_align(r, LV_ALIGN_TOP_LEFT, COL_X, y);

  lv_obj_t* valor = Widgets::texto(raiz, "", Tema::fCorpo(),
                                   lv_color_hex(AZUL_ESCURO));
  lv_obj_set_width(valor, COL_W);
  lv_label_set_long_mode(valor, LV_LABEL_LONG_DOT);
  lv_obj_align(valor, LV_ALIGN_TOP_LEFT, COL_X, y + 14);
  return valor;
}

void TelaWifi::construir(lv_obj_t* raiz) {
  lv_obj_t* titulo = Widgets::texto(raiz, "Conectar à internet",
                                    Tema::fEnunciado(), Tema::tinta());
  lv_obj_align(titulo, LV_ALIGN_TOP_LEFT, MARGEM, 8);

  // O QR precisa de fundo claro e margem de silêncio em volta, senão boa parte
  // dos leitores não engata. Daí o cartão branco com folga.
  moldura_ = lv_obj_create(raiz);
  lv_obj_set_size(moldura_, QR_MOLDURA, QR_MOLDURA);
  lv_obj_align(moldura_, LV_ALIGN_TOP_LEFT, MARGEM, 38);
  lv_obj_set_style_bg_color(moldura_, lv_color_white(), 0);
  lv_obj_set_style_radius(moldura_, 12, 0);
  lv_obj_set_style_border_width(moldura_, 0, 0);
  lv_obj_set_style_pad_all(moldura_, 0, 0);
  lv_obj_clear_flag(moldura_, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(moldura_, LV_OBJ_FLAG_CLICKABLE);

  qr_ = lv_qrcode_create(moldura_, QR_LADO, lv_color_black(), lv_color_white());
  lv_obj_center(qr_);
  lv_obj_clear_flag(qr_, LV_OBJ_FLAG_CLICKABLE);

  lblApoio_ = Widgets::texto(raiz, "", Tema::fSecundario(), Tema::tintaSuave());
  lv_obj_set_width(lblApoio_, COL_W);
  lv_label_set_long_mode(lblApoio_, LV_LABEL_LONG_WRAP);
  lv_obj_align(lblApoio_, LV_ALIGN_TOP_LEFT, COL_X, 38);

  // Os valores escritos continuam aí: o QR resolve o caso comum, e quem não
  // conseguir usar a câmera ainda consegue entrar na rede digitando.
  lblRede_  = campo(raiz, "OU ENTRE NA REDE", 104);
  lblSenha_ = campo(raiz, "COM A SENHA", 148);

  lblStatus_ = Widgets::rotulo(raiz, "", Tema::tintaSuave());
  lv_obj_set_width(lblStatus_, 292);
  lv_label_set_long_mode(lblStatus_, LV_LABEL_LONG_WRAP);
  lv_obj_align(lblStatus_, LV_ALIGN_TOP_LEFT, MARGEM, 196);

  ultimoEstado_ = -1;   // força a primeira pintura
  pintar();
}

void TelaWifi::atualizar() {
  int estado = (int)WifiManager::estado();
  String rede = WifiManager::nomeDoPortal();
  String senha = WifiManager::senhaDoPortal();
  if (estado == ultimoEstado_ && rede == ultimaRede_ && senha == ultimaSenha_) return;
  ultimoEstado_ = estado;
  ultimaRede_ = rede;
  ultimaSenha_ = senha;
  pintar();
}

void TelaWifi::pintar() {
  if (!lblRede_) return;

  const bool portal = WifiManager::portalAtivo();
  const String rede = WifiManager::nomeDoPortal();
  const String senha = WifiManager::senhaDoPortal();

  lv_label_set_text(lblRede_, portal ? rede.c_str() : "---");
  lv_label_set_text(lblSenha_, portal ? senha.c_str() : "---");

  // Sem portal no ar não há rede para oferecer: esconder o QR evita mostrar um
  // código que levaria a lugar nenhum.
  if (portal) {
    String p = payloadWifi(rede, senha);
    lv_qrcode_update(qr_, p.c_str(), p.length());
    lv_obj_clear_flag(moldura_, LV_OBJ_FLAG_HIDDEN);
  } else {
    lv_obj_add_flag(moldura_, LV_OBJ_FLAG_HIDDEN);
  }

  switch (WifiManager::estado()) {
    case WifiManager::Estado::SemCredencial:
      lv_label_set_text(lblApoio_,
          "Aponte a câmera do celular para o código e toque em conectar.");
      lv_label_set_text(lblStatus_, "ESPERANDO UM ADULTO");
      break;

    case WifiManager::Estado::Falhou: {
      lv_label_set_text(lblApoio_,
          "Não entrei na rede de casa. Aponte a câmera aqui e tente de novo.");
      String s = "NAO ENTREI EM " + WifiManager::redeConfigurada();
      s.toUpperCase();
      lv_label_set_text(lblStatus_, s.c_str());
      break;
    }

    case WifiManager::Estado::Conectando: {
      lv_label_set_text(lblApoio_, "Estou entrando na rede de casa. Já volto.");
      String s = "CONECTANDO EM " + WifiManager::redeConfigurada();
      s.toUpperCase();
      lv_label_set_text(lblStatus_, s.c_str());
      break;
    }

    case WifiManager::Estado::Conectado:
      lv_label_set_text(lblApoio_, "Pronto, estou na internet.");
      lv_label_set_text(lblStatus_, "CONECTADO");
      break;
  }
}
