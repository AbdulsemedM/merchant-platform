import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/sales/sale_math.dart';

// Slice 5 spec §4.2 and §4.6, on the cases the server is tested on too.

void main() {
  final cases = jsonDecode(File('../../packages/sale-math/cases.json').readAsStringSync()) as Map<String, dynamic>;
  List<Map<String, dynamic>> of(String key) => (cases[key] as List).cast<Map<String, dynamic>>();

  group('a sale', () {
    for (final c in of('sales')) {
      test(c['name'] as String, () {
        final lines = (c['lines'] as List).cast<Map<String, dynamic>>();
        final amounts = saleAmounts(
          lines: [
            for (final l in lines)
              (priceSantim: l['priceSantim'] as int, quantityMilli: l['quantityMilli'] as int, taxRateBp: l['taxRateBp'] as int),
          ],
          discountSantim: c['discountSantim'] as int,
          taxIncluded: c['taxIncluded'] as bool,
        )!;
        expect(amounts.lines, [
          for (final l in lines)
            LineAmounts(
              amountSantim: l['amountSantim'] as int,
              discountSantim: l['discountSantim'] as int,
              taxSantim: l['taxSantim'] as int,
              totalSantim: l['totalSantim'] as int,
            ),
        ]);
        expect(amounts.taxSantim, c['taxSantim']);
        expect(amounts.totalSantim, c['totalSantim']);
      });
    }

    test('a discount larger than the sale is refused', () {
      const line = (priceSantim: 100, quantityMilli: 1000, taxRateBp: 0);
      expect(saleAmounts(lines: const [line], discountSantim: 101, taxIncluded: true), isNull);
      expect(saleAmounts(lines: const [line], discountSantim: 100, taxIncluded: true)!.totalSantim, 0);
    });
  });

  group('a return', () {
    for (final c in of('returns')) {
      test(c['name'] as String, () {
        final sold = (quantityMilli: c['soldMilli'] as int, totalSantim: c['totalSantim'] as int, taxSantim: c['taxSantim'] as int);
        var back = nothingReturned;
        for (final p in (c['parts'] as List).cast<Map<String, dynamic>>()) {
          final quantity = p['quantityMilli'] as int;
          final part = returnAmounts(sold, back, quantity);
          expect(part, (totalSantim: p['totalSantim'], taxSantim: p['taxSantim']));
          back = (
            quantityMilli: back.quantityMilli + quantity,
            totalSantim: back.totalSantim + part.totalSantim,
            taxSantim: back.taxSantim + part.taxSantim,
          );
        }
      });
    }
  });

  test('a percentage becomes an amount, rounded half-up', () {
    expect(shareOf(9_995, 1000), 1_000);
    expect(shareOf(9_994, 1000), 999);
    expect(shareOf(123_456, 250), 3_086);
  });
}
