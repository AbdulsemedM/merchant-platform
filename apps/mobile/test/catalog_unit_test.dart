import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:stock_mobile/core/catalog/catalog.dart';
import 'package:stock_mobile/core/catalog/name_search.dart';
import 'package:stock_mobile/core/catalog/price_id.dart';
import 'package:stock_mobile/core/utils/money.dart';
import 'package:stock_mobile/core/utils/quantity.dart';
import 'package:stock_mobile/features/catalog/catalog_providers.dart';

void main() {
  group('normalizeName (criterion 7)', () {
    // The same table the API tests against: the phone and the server agree.
    final file = File('../../packages/name-search/cases.json');
    final cases = (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['cases'] as List<dynamic>;

    for (final c in cases.cast<Map<String, dynamic>>()) {
      test('${c['input']} → ${c['expected']}: ${c['why']}', () {
        expect(normalizeName(c['input'] as String), c['expected']);
      });
    }

    test('the shared table covers every folded row', () {
      final inputs = cases.map((c) => (c as Map<String, dynamic>)['input'] as String).join();
      for (final letter in ['ሠ', 'ሐ', 'ኀ', 'ዐ', 'ፀ']) {
        expect(inputs, contains(letter));
      }
    });

    test('typing ሰ finds a name written with ሠ', () {
      expect(normalizeName('ሠራዊት ዘይት').contains(normalizeName('ሰራ')), isTrue);
    });
  });

  group('priceId', () {
    // The vectors of the API's tests (master-data.spec.ts): both derive the same id.
    test('matches the server for a business price', () {
      expect(
        priceId('0193a1b2-0000-7000-8000-000000000001', '0193a1b2-0000-7000-8000-000000000002', null),
        '5a0096c0-b126-5140-bcf1-d21240649282',
      );
    });

    test('matches the server for a location price', () {
      expect(
        priceId('0193a1b2-0000-7000-8000-000000000001', '0193a1b2-0000-7000-8000-000000000002', '0193a1b2-0000-7000-8000-000000000003'),
        'f2e6555e-f422-5936-b94e-dd3d0e6c6030',
      );
    });
  });

  group('Quantity (criterion 6)', () {
    test('parses into thousandths without floating point', () {
      expect(Quantity.parse('0.5'), 500);
      expect(Quantity.parse('12'), 12000);
      expect(Quantity.parse('1,250.125'), 1250125);
      expect(Quantity.parse(' 3. '), 3000);
    });

    test('refuses too many decimals, negatives and text', () {
      for (final bad in ['0.0005', '-1', '', 'abc', '1.2.3']) {
        expect(Quantity.parse(bad), isNull, reason: bad);
      }
    });

    test('formats without trailing zeros, and round-trips', () {
      expect(Quantity.format(500), '0.5');
      expect(Quantity.format(12000), '12');
      expect(Quantity.format(1250125), '1,250.125');
      for (final v in [0, 1, 500, 1000, 12000, 1250125, 999999999]) {
        expect(Quantity.parse(Quantity.format(v)), v);
      }
    });
  });

  group('Money input (criterion 6)', () {
    test('"1,080.50" is 108050 santim, and three decimals are refused', () {
      expect(Money.parse('1,080.50'), 108050);
      expect(Money.parse('1080.5'), 108050);
      expect(Money.parse('1,080.505'), isNull);
    });

    // Amharic and Afaan Oromo write amounts like English: Western digits,
    // commas between thousands and a point before santim. The helper is the
    // same for all three, checked against intl's patterns where it has them.
    for (final locale in ['en', 'am']) {
      test('groups digits as $locale does', () {
        final reference = NumberFormat('#,##0.00', locale);
        for (final santim in [0, 5, 108050, 123456789]) {
          final birr = '${santim ~/ 100}.${(santim % 100).toString().padLeft(2, '0')}';
          expect(Money.format(santim), reference.format(num.parse(birr)));
        }
      });
    }

    test('om uses the same grouping', () {
      expect(Money.format(108050), '1,080.50');
      expect(Money.parse('1,080.50'), 108050);
    });
  });

  group('tax rate', () {
    test('parses percent into basis points', () {
      expect(parseRate('15'), 1500);
      expect(parseRate('15.5'), 1550);
      expect(parseRate('0'), 0);
      expect(parseRate('100'), 10000);
    });

    test('refuses three decimals and above 100% (criterion 12)', () {
      for (final bad in ['15.555', '100.01', '101', '-1', '']) {
        expect(parseRate(bad), isNull, reason: bad);
      }
    });

    test('formats back', () {
      expect(formatRate(1500), '15');
      expect(formatRate(1550), '15.5');
      expect(formatRate(1505), '15.05');
    });
  });

  group('PriceBook (criterion 10)', () {
    const unit = 'u1';
    const level = 'retail';
    Price price(String? location, int? santim) => Price(
      id: priceId(unit, level, location),
      productUnitId: unit,
      priceLevelId: level,
      locationId: location,
      priceSantim: santim,
      version: 1,
    );
    final prices = {for (final p in [price(null, 9500), price('l1', 9800), price('l2', null)]) p.id: p};

    test("a location's own price replaces the business price there", () {
      final book = PriceBook(prices, pricesPerLocation: true);
      expect(book.applies(unit, level, 'l1'), 9800);
      expect(book.applies(unit, level, 'l3'), 9500, reason: 'no price of its own');
      expect(book.applies(unit, level, 'l2'), 9500, reason: 'cleared: back to the business price');
      expect(book.applies(unit, level, null), 9500);
    });

    test('turning the setting off keeps location prices but stops using them', () {
      final book = PriceBook(prices);
      expect(book.applies(unit, level, 'l1'), 9500);
      expect(book.locationPrice(unit, level, 'l1'), 9800);
    });
  });
}
