import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Campo do código de 6 dígitos que o cofrinho mostra na telinha.
///
/// Seis caixas desenhadas, um campo de texto invisível por trás. Seis campos de
/// verdade exigiriam pular o foco a cada tecla — e quebrariam no apagar e no
/// colar. As cores são as mesmas que o cofrinho usa (`#EAF1FF` e `#1D4ED8`) de
/// propósito: quem digita está olhando para os dois ao mesmo tempo.
///
/// Vive aqui, e não dentro de uma tela, porque é usado em dois lugares: a tela
/// de parear avulsa e o último passo do onboarding.
class PairingCodeField extends StatelessWidget {
  const PairingCodeField({
    super.key,
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onSubmitted,
    this.hasError = false,
    this.enabled = true,
  });

  static const length = 6;

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final texto = controller.text;
    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 0.82,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.blueTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hasError
                            ? AppColors.red
                            : (focus.hasFocus && i == texto.length
                                ? AppColors.blue
                                : Colors.transparent),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      i < texto.length ? texto[i] : '',
                      style: AppTypography.h1.copyWith(
                        fontSize: 26,
                        color: AppColors.blueDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        // Invisível mas presente: é ele que recebe o teclado. `Positioned.fill`
        // faz o toque em qualquer caixa cair aqui.
        Positioned.fill(
          child: TextField(
            controller: controller,
            focusNode: focus,
            // `readOnly` em vez de `enabled: false` enquanto envia: desabilitar
            // torna o campo não-focável, e aí o foco não volta sozinho depois
            // de um erro — o usuário teria que tocar nas caixas de novo.
            readOnly: !enabled,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(length),
            ],
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            showCursor: false,
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            decoration: const InputDecoration(
              border: InputBorder.none,
              counterText: '',
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
