#include "ui/TelaMenu.h"
#include "ui/Tema.h"
#include "ui/Widgets.h"
#include "ui/Navegador.h"
#include "ui/Formato.h"
#include "app/Sessao.h"
#include "net/Rede.h"
#include "services/DeviceApi.h"

static const size_t MAX_TAREFAS = 8;
static const size_t MAX_METAS   = 8;

static void aoTocarTile(lv_event_t* e) {
  Tela* destino = (Tela*)lv_event_get_user_data(e);
  if (destino) Navegador::ir(destino);
}

void TelaMenu::definirDestinos(Tela* tarefas, Tela* metas, Tela* quiz, Tela* config) {
  destTarefas_ = tarefas;
  destMetas_   = metas;
  destQuiz_    = quiz;
  destConfig_  = config;
}

// Tile do menu: 92x109, ícone em cima, nome, e uma pílula de estado embaixo.
lv_obj_t* TelaMenu::criarTile(lv_obj_t* pai, int x, const char* titulo,
                              const char* simbolo, lv_color_t corSimbolo,
                              lv_color_t bgPilula, lv_color_t fgPilula,
                              const char* badge, Tela* destino) {
  lv_obj_t* tile = Widgets::cartao(pai, 92, 109);
  lv_obj_align(tile, LV_ALIGN_TOP_LEFT, x, 118);
  lv_obj_add_flag(tile, LV_OBJ_FLAG_CLICKABLE);
  lv_obj_add_event_cb(tile, aoTocarTile, LV_EVENT_CLICKED, destino);

  lv_obj_t* ic = Widgets::tileIcone(tile, 40, simbolo, corSimbolo);
  lv_obj_align(ic, LV_ALIGN_TOP_MID, 0, 0);

  lv_obj_t* nome = Widgets::texto(tile, titulo, Tema::fCorpo(), Tema::tinta());
  lv_obj_align(nome, LV_ALIGN_TOP_MID, 0, 46);

  lv_obj_t* p = Widgets::pilula(tile, badge, bgPilula, fgPilula, Tema::fRotulo());
  lv_obj_align(p, LV_ALIGN_BOTTOM_MID, 0, 0);
  return p;
}

void TelaMenu::construir(lv_obj_t* raiz) {
  const DeviceConfig& cfg = Sessao::config();

  // ---- faixa superior: gradiente do tema, sangrando até as bordas ----
  lv_obj_t* topo = lv_obj_create(raiz);
  lv_obj_set_size(topo, 320, 107);
  lv_obj_align(topo, LV_ALIGN_TOP_LEFT, 0, 0);
  Fundo f = Tema::fundoRepouso();
  lv_obj_set_style_bg_color(topo, f.de, 0);
  lv_obj_set_style_bg_grad_color(topo, f.para, 0);
  lv_obj_set_style_bg_grad_dir(topo, LV_GRAD_DIR_VER, 0);
  lv_obj_set_style_radius(topo, 0, 0);
  lv_obj_set_style_border_width(topo, 0, 0);
  lv_obj_set_style_pad_all(topo, 0, 0);
  lv_obj_clear_flag(topo, LV_OBJ_FLAG_SCROLLABLE);
  lv_obj_clear_flag(topo, LV_OBJ_FLAG_CLICKABLE);

  lv_obj_t* avatar = lv_obj_create(topo);
  lv_obj_set_size(avatar, 32, 32);
  lv_obj_align(avatar, LV_ALIGN_TOP_LEFT, 14, 12);
  lv_obj_set_style_bg_color(avatar, Tema::branco(), 0);
  lv_obj_set_style_radius(avatar, 10, 0);
  lv_obj_set_style_border_width(avatar, 0, 0);
  lv_obj_set_style_pad_all(avatar, 0, 0);
  lv_obj_clear_flag(avatar, LV_OBJ_FLAG_CLICKABLE);
  char ini[2] = { cfg.nome.length() ? cfg.nome[0] : '?', '\0' };
  lv_obj_t* li = Widgets::texto(avatar, ini, Tema::fCorpo(), Tema::destaque());
  lv_obj_center(li);

  lv_obj_t* ola = Widgets::texto(topo,
      cfg.nome.length() ? (String("Olá, ") + cfg.nome + "!").c_str() : "Olá!",
      Tema::fSecundario(), Tema::branco());
  // Largura limitada: com três elementos à direita, nome longo precisa cortar
  // em vez de passar por baixo deles.
  lv_obj_set_width(ola, 120);
  lv_label_set_long_mode(ola, LV_LABEL_LONG_DOT);
  lv_obj_align(ola, LV_ALIGN_TOP_LEFT, 56, 20);

  // Engrenagem: círculo translúcido, como no design.
  lv_obj_t* eng = lv_btn_create(topo);
  lv_obj_set_size(eng, 32, 32);
  lv_obj_align(eng, LV_ALIGN_TOP_RIGHT, -14, 12);
  lv_obj_set_style_bg_color(eng, Tema::branco(), 0);
  lv_obj_set_style_bg_opa(eng, LV_OPA_20, 0);
  lv_obj_set_style_radius(eng, LV_RADIUS_CIRCLE, 0);
  lv_obj_set_style_shadow_width(eng, 0, 0);
  lv_obj_add_event_cb(eng, aoTocarTile, LV_EVENT_CLICKED, destConfig_);
  lv_obj_t* ie = lv_label_create(eng);   // símbolo: fonte embutida do LVGL
  lv_label_set_text(ie, LV_SYMBOL_SETTINGS);
  lv_obj_set_style_text_color(ie, Tema::branco(), 0);
  lv_obj_center(ie);

  // Recebimento por PIX: mesmo tamanho e tratamento da engrenagem, ao lado dela.
  lv_obj_t* btnPix = lv_btn_create(topo);
  lv_obj_set_size(btnPix, 32, 32);
  lv_obj_align(btnPix, LV_ALIGN_TOP_RIGHT, -54, 12);
  lv_obj_set_style_bg_color(btnPix, Tema::branco(), 0);
  lv_obj_set_style_bg_opa(btnPix, LV_OPA_20, 0);
  lv_obj_set_style_radius(btnPix, LV_RADIUS_CIRCLE, 0);
  lv_obj_set_style_shadow_width(btnPix, 0, 0);
  lv_obj_add_event_cb(btnPix, aoTocarTile, LV_EVENT_CLICKED, destPix_);
  Widgets::iconeQr(btnPix, 20, Tema::branco());

  lbl_selos_ = Widgets::pilula(topo, "", Tema::branco(), Tema::branco(),
                               Tema::fRotulo());
  lv_obj_set_style_bg_opa(lbl_selos_, LV_OPA_20, 0);
  // Deslocado para abrir espaço ao botão de PIX, que o usuário pediu colado
  // na engrenagem.
  lv_obj_align(lbl_selos_, LV_ALIGN_TOP_RIGHT, -94, 16);
  lv_obj_add_flag(lbl_selos_, LV_OBJ_FLAG_HIDDEN);

  lv_obj_t* rot = Widgets::rotulo(topo, "MEU SALDO", Tema::branco());
  lv_obj_set_style_text_opa(rot, LV_OPA_80, 0);
  lv_obj_align(rot, LV_ALIGN_TOP_LEFT, 14, 54);

  lv_obj_t* pre = Widgets::texto(topo, "R$", Tema::fCorpo(), Tema::branco());
  lv_obj_align(pre, LV_ALIGN_TOP_LEFT, 14, 80);

  lbl_saldo_ = Widgets::texto(topo, "--", Tema::fSaldo(), Tema::branco());
  lv_obj_align(lbl_saldo_, LV_ALIGN_TOP_LEFT, 38, 62);

  lbl_delta_ = Widgets::pilula(topo, "", Tema::branco(), Tema::branco(),
                               Tema::fRotulo());
  lv_obj_set_style_bg_opa(lbl_delta_, LV_OPA_30, 0);
  lv_obj_align(lbl_delta_, LV_ALIGN_TOP_RIGHT, -14, 70);

  // ---- três atalhos ----
  lbl_badgeTarefas_ = criarTile(raiz, 14,  "Tarefas", LV_SYMBOL_OK, Tema::azul(),
                                Tema::ambarClaro(), Tema::ambarEscuro(), "...", destTarefas_);
  lbl_badgeMetas_   = criarTile(raiz, 114, "Metas", LV_SYMBOL_GPS, Tema::destaque(),
                                Tema::verdeClaro(), Tema::verde(), "...", destMetas_);
                      criarTile(raiz, 214, "Quiz", LV_SYMBOL_EDIT, Tema::ambarEscuro(),
                                Tema::verdeClaro(), Tema::verde(), "+R$", destQuiz_);

  carregado_ = false;
}

void TelaMenu::atualizar() {
  if (carregado_) return;
  carregado_ = true;
  carregarDados();
}

void TelaMenu::carregarDados() {
  Resumo r;
  ApiStatus st = Rede::executar("resumo", [&]{ return DeviceApi::getResumo(r); });
  Sessao::tratarStatus(st);
  if (st == ApiStatus::Ok) {
    String brl = Formato::reais(r.saldoCentavos);
    lv_label_set_text(lbl_saldo_, brl.substring(3).c_str());   // sem o "R$ "
    String d = (r.deltaSemanaCentavos >= 0 ? "+" : "") +
               Formato::reais(r.deltaSemanaCentavos) + " na semana";
    lv_label_set_text(lbl_delta_, d.c_str());
    lv_obj_align(lbl_delta_, LV_ALIGN_TOP_RIGHT, -14, 70);
  }

  Tarefa tarefas[MAX_TAREFAS];
  size_t qtd = 0;
  st = Rede::executar("tarefas",
      [&]{ return DeviceApi::getTarefas(tarefas, MAX_TAREFAS, qtd); });
  Sessao::tratarStatus(st);
  if (st == ApiStatus::Ok) {
    int pendentes = 0;
    for (size_t i = 0; i < qtd; i++) {
      if (tarefas[i].status == TarefaStatus::Pendente) pendentes++;
    }
    lv_label_set_text(lbl_badgeTarefas_,
        pendentes == 0 ? "nenhuma"
                       : (String(pendentes) + (pendentes == 1 ? " nova" : " novas")).c_str());
  }

  Meta metas[MAX_METAS];
  qtd = 0;
  st = Rede::executar("metas",
      [&]{ return DeviceApi::getMetas(metas, MAX_METAS, qtd); });
  Sessao::tratarStatus(st);
  if (st == ApiStatus::Ok) {
    int maior = 0, selos = 0;
    for (size_t i = 0; i < qtd; i++) {
      if (metas[i].percentualAtingido > maior) maior = metas[i].percentualAtingido;
      if (metas[i].atingido) selos++;
    }
    lv_label_set_text(lbl_badgeMetas_,
        qtd == 0 ? "nenhuma" : (String(maior) + "%").c_str());
    // "Selos" ainda não é feature do backend: por ora é a contagem de metas
    // atingidas. Se virar feature própria, muda só aqui.
    if (selos > 0) {
      lv_label_set_text(lbl_selos_, (String(selos) + (selos == 1 ? " selo" : " selos")).c_str());
      lv_obj_clear_flag(lbl_selos_, LV_OBJ_FLAG_HIDDEN);
      lv_obj_align(lbl_selos_, LV_ALIGN_TOP_RIGHT, -54, 16);
    }
  }
}
