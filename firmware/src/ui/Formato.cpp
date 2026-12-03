#include "ui/Formato.h"

namespace Formato {

  String reais(long centavos) {
    bool negativo = centavos < 0;
    long v = labs(centavos);
    long inteiros = v / 100, cents = v % 100;

    // Ponto a cada 3 dígitos, da direita pra esquerda.
    String digitos = String(inteiros), comPontos = "";
    int c = 0;
    for (int i = digitos.length() - 1; i >= 0; i--) {
      comPontos = String(digitos[i]) + comPontos;
      if (++c % 3 == 0 && i > 0) comPontos = String(".") + comPontos;
    }

    char cb[4];
    snprintf(cb, sizeof(cb), "%02ld", cents);
    return String("R$ ") + (negativo ? "-" : "") + comPontos + "," + cb;
  }
}
