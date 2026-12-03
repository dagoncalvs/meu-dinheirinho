#pragma once
#include "ui/Tela.h"
// =============================================================================
// TelaWifi — o cofrinho pede uma rede.
//
// Aparece em dois momentos: no primeiro boot, quando não há Wi-Fi gravado, e
// quando uma credencial gravada não entra (senha do Wi-Fi mudou, rede sumiu).
// Uma queda passageira do roteador NÃO traz ninguém para cá — isso seria
// transformar um problema de dez segundos numa reconfiguração.
//
// Mostra um QR no formato padrão de Wi-Fi: a câmera do celular reconhece e
// oferece "conectar-se à rede" com um toque, sem procurar a rede numa lista
// nem digitar senha. Nome e senha continuam escritos ao lado, para quem não
// puder usar a câmera.
//
// Tela fixa: o relógio de inatividade não pode levá-la embora enquanto alguém
// digita a senha do Wi-Fi no telefone.
// =============================================================================
class TelaWifi : public Tela {
public:
  void construir(lv_obj_t* raiz) override;
  void atualizar() override;
  bool fixa() const override { return true; }
  const char* nome() const override { return "wifi"; }

private:
  void pintar();

  lv_obj_t* moldura_   = nullptr;
  lv_obj_t* qr_        = nullptr;
  lv_obj_t* lblApoio_  = nullptr;
  lv_obj_t* lblRede_   = nullptr;
  lv_obj_t* lblSenha_  = nullptr;
  lv_obj_t* lblStatus_ = nullptr;

  // Só repinta quando algo muda: pintar a cada volta do loop faria o LVGL
  // remontar texto 200 vezes por segundo sem motivo.
  int ultimoEstado_ = -1;
  String ultimaRede_;
  String ultimaSenha_;
};
