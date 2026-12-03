/// Money helpers. Money is ALWAYS an integer number of centavos across the
/// entire app (entities, state, logic). Conversion to/from "R$ x,yz" happens
/// only here, at the presentation boundary. Never use double/float for money.
abstract final class Money {
  /// Formats [centavos] as a Brazilian currency string, e.g. `12850 → "R$ 128,50"`.
  static String format(int centavos, {bool withSymbol = true}) {
    final negative = centavos < 0;
    final abs = centavos.abs();
    final reais = abs ~/ 100;
    final cents = abs % 100;

    final reaisStr = _groupThousands(reais);
    final centsStr = cents.toString().padLeft(2, '0');
    final sign = negative ? '-' : '';
    final symbol = withSymbol ? r'R$ ' : '';
    return '$sign$symbol$reaisStr,$centsStr';
  }

  /// Formats with an explicit leading sign, e.g. credit `+R$ 5,00` /
  /// debit `-R$ 5,00`. A zero value is rendered without a sign.
  static String formatSigned(int centavos) {
    if (centavos == 0) return format(0);
    final sign = centavos > 0 ? '+' : '-';
    return '$sign${format(centavos.abs())}';
  }

  /// Parses free user input ("128,50", "R$ 128.50", "1.234,56", "10") into
  /// an integer number of centavos. Returns null when the input can't be read.
  static int? tryParse(String input) {
    var s = input.trim();
    if (s.isEmpty) return null;
    // Strip currency symbol and spaces.
    s = s.replaceAll(RegExp(r'[R$\s]'), '');
    if (s.isEmpty) return null;

    final hasComma = s.contains(',');
    final hasDot = s.contains('.');

    if (hasComma) {
      // pt-BR convention: dots are thousands separators, comma is decimal.
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else if (hasDot) {
      // A single trailing dot group with 1-2 digits is treated as decimals;
      // otherwise dots are thousands separators.
      final parts = s.split('.');
      if (parts.length == 2 && parts.last.length <= 2) {
        // keep as decimal
      } else {
        s = s.replaceAll('.', '');
      }
    }

    final value = double.tryParse(s);
    if (value == null || value.isNaN || value.isInfinite) return null;
    // Round to the nearest cent to avoid binary float drift.
    return (value * 100).round();
  }

  static String _groupThousands(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
