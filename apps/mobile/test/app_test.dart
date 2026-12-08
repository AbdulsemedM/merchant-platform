import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/app/app.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';

Future<void> pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(instance)],
      child: const StockApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch asks for a language, then shows home in it', (tester) async {
    await pumpApp(tester, {});
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromoo'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-om')));
    await tester.pumpAndSettle();

    expect(find.text('Gurgurtaa'), findsOneWidget);
    expect(find.text('0.00 Birrii'), findsOneWidget);
  });

  testWidgets('Amharic home uses Ethiopian calendar by default', (tester) async {
    await pumpApp(tester, {'settings.language': 'am'});
    expect(find.text('ሽያጭ'), findsOneWidget);
    final date = tester.widget<Text>(find.byKey(const ValueKey('today-date'))).data!;
    expect(date, startsWith('ዛሬ · '));
    expect(RegExp(r'20\d\d$').firstMatch(date)!.group(0), isNot(DateTime.now().year.toString()),
        reason: 'Ethiopian year is 7–8 years behind Gregorian');
  });

  testWidgets('English user can switch to the Ethiopian calendar in settings', (tester) async {
    await pumpApp(tester, {'settings.language': 'en'});
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-ethiopian')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Today: '), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.calendar'), 'ethiopian');
  });
}
