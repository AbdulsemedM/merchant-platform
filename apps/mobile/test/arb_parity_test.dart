import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every language must define exactly the same message keys as English,
/// and keep the same placeholders.
void main() {
  Map<String, dynamic> load(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

  Set<String> messageKeys(Map<String, dynamic> arb) => arb.keys.where((k) => !k.startsWith('@')).toSet();

  // `{name}`, or `{count, plural, …}`; not the text of a plural case (`=1{Sign in…}`).
  Set<String> placeholders(String message) =>
      RegExp(r'\{(\w+)[,}]').allMatches(message).map((m) => m.group(1)!).toSet();

  final en = load('en');

  for (final lang in ['am', 'om']) {
    test('$lang has the same keys and placeholders as en', () {
      final other = load(lang);
      expect(messageKeys(other), messageKeys(en));
      for (final key in messageKeys(en)) {
        expect(placeholders(other[key] as String), placeholders(en[key] as String), reason: '$lang:$key');
        expect((other[key] as String).trim(), isNotEmpty, reason: '$lang:$key is empty');
      }
    });
  }

  // Home shows both tiles: once they were the singular and the plural of one word.
  test('stock and products have different words in every language', () {
    for (final lang in ['en', 'am', 'om']) {
      final arb = load(lang);
      expect(arb['homeProducts'], isNot(startsWith(arb['homeStock'] as String)), reason: lang);
    }
  });
}
