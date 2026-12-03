import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/money.dart';

/// Formats raw digit input as centavos → "1.234,56" as the user types.
class CentavosInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final cents = int.parse(digits);
    final formatted = Money.format(cents, withSymbol: false);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Reads the current centavos value from a controller driven by
/// [CentavosInputFormatter].
int centsFromText(String text) => Money.tryParse(text) ?? 0;

/// A large, centered amount input showing "R$ 0,00". Used on deposit/expense
/// and reward sheets. [accentColor] tints the amount (green credit / red debit).
class BigMoneyField extends StatelessWidget {
  const BigMoneyField({
    super.key,
    required this.controller,
    this.accentColor = AppColors.ink900,
    this.autofocus = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final Color accentColor;
  final bool autofocus;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      inputFormatters: [CentavosInputFormatter()],
      textAlign: TextAlign.center,
      cursorColor: accentColor,
      onChanged: (v) => onChanged?.call(centsFromText(v)),
      style: AppTypography.balance.copyWith(color: accentColor, fontSize: 48),
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        prefixIcon: null,
        hintText: '0,00',
        hintStyle: AppTypography.balance
            .copyWith(color: AppColors.ink400, fontSize: 48),
        prefixText: r'R$ ',
        prefixStyle: AppTypography.h2.copyWith(color: accentColor),
      ),
    );
  }
}
