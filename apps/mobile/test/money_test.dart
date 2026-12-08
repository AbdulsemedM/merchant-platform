import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/utils/money.dart';

void main() {
  group('Money.format', () {
    test('formats santim with grouping', () {
      expect(Money.format(0), '0.00');
      expect(Money.format(5), '0.05');
      expect(Money.format(123450), '1,234.50');
      expect(Money.format(100000000), '1,000,000.00');
      expect(Money.format(-2550), '-25.50');
    });
  });

  group('Money.parse', () {
    test('accepts common inputs', () {
      expect(Money.parse('1234'), 123400);
      expect(Money.parse('1,234.5'), 123450);
      expect(Money.parse(' 0.75 '), 75);
      expect(Money.parse('12.'), 1200);
      expect(Money.parse('-3.10'), -310);
    });
    test('rejects invalid input', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('abc'), isNull);
      expect(Money.parse('1.234'), isNull);
      expect(Money.parse('1.2.3'), isNull);
    });
    test('round-trips', () {
      for (final v in [0, 1, 99, 100, 123456789, -42]) {
        expect(Money.parse(Money.format(v)), v);
      }
    });
  });
}
