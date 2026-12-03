import 'package:flutter_test/flutter_test.dart';
import 'package:meu_dinheirinho_app/core/utils/money.dart';

void main() {
  group('Money.format', () {
    test('formats centavos as R\$ with two decimals', () {
      expect(Money.format(12850), r'R$ 128,50');
      expect(Money.format(0), r'R$ 0,00');
      expect(Money.format(5), r'R$ 0,05');
      expect(Money.format(100), r'R$ 1,00');
    });

    test('groups thousands with dots', () {
      expect(Money.format(123456), r'R$ 1.234,56');
      expect(Money.format(100000000), r'R$ 1.000.000,00');
    });

    test('handles negatives', () {
      expect(Money.format(-6000), r'-R$ 60,00');
    });

    test('formatSigned adds explicit sign', () {
      expect(Money.formatSigned(500), r'+R$ 5,00');
      expect(Money.formatSigned(-1200), r'-R$ 12,00');
      expect(Money.formatSigned(0), r'R$ 0,00');
    });
  });

  group('Money.tryParse', () {
    test('parses pt-BR formatted values', () {
      expect(Money.tryParse('128,50'), 12850);
      expect(Money.tryParse(r'R$ 1.234,56'), 123456);
      expect(Money.tryParse('20'), 2000);
      expect(Money.tryParse('10.50'), 1050);
    });

    test('returns null for invalid input', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
    });

    test('round-trips with format', () {
      const value = 4237;
      expect(Money.tryParse(Money.format(value, withSymbol: false)), value);
    });
  });
}
