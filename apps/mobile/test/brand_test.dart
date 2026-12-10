import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/app/theme/vexon_brand.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

import 'test_app.dart';

/// The polygons of an Android vector drawable's paths, in order.
List<List<Offset>> vectorPolygons(String file) {
  final xml = File(file).readAsStringSync();
  return [
    for (final m in RegExp(r'pathData="M([^"]+) Z"').allMatches(xml))
      [
        for (final point in m.group(1)!.split(' L'))
          Offset(double.parse(point.split(',')[0]), double.parse(point.split(',')[1])),
      ],
  ];
}

void main() {
  test('the launcher icon and splash draw the same mark as the app', () {
    const mark = [VexonMarkGeometry.chevron, VexonMarkGeometry.upperBlade, VexonMarkGeometry.lowerBlade];
    for (final file in ['ic_launcher_foreground.xml', 'ic_launcher_monochrome.xml']) {
      expect(vectorPolygons('android/app/src/main/res/drawable/$file'), mark, reason: file);
    }
  });

  test('the app is called Vexon, with a Vexon application id', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), contains('android:label="Vexon"'));
    expect(File('android/app/build.gradle.kts').readAsStringSync(), contains('applicationId = "et.vexon.app"'));
    for (final language in ['am', 'om', 'en']) {
      expect(lookupAppLocalizations(Locale(language)).appTitle, 'Vexon');
    }
  });

  for (final language in ['am', 'om', 'en']) {
    testWidgets('[$language] the first screens show the name and the tagline in the person\'s language', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      await pumpApp(tester, {'settings.language': language});
      expect(find.byKey(const ValueKey('brand-header')), findsOneWidget);
      expect(find.byType(VexonWordmark), findsOneWidget);
      expect(find.text(l10n.appTagline), findsOneWidget);
    });
  }

  testWidgets('the language screen shows the brand before a language is chosen', (tester) async {
    await pumpApp(tester, const {});
    expect(find.byKey(const ValueKey('language-am')), findsOneWidget);
    expect(find.byKey(const ValueKey('brand-header')), findsOneWidget);
  });
}
