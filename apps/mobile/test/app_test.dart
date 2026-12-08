import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  testWidgets('first launch asks for a language, then sign-in in that language', (tester) async {
    await pumpApp(tester, {});
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromoo'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-om')));
    await tester.pumpAndSettle();

    expect(find.text('Imeelii ykn lakkoofsa bilbilaa kee galchi'), findsOneWidget);
  });

  testWidgets('a set-up Oromo user lands on home with their business', (tester) async {
    await pumpApp(tester, setUpPrefs('om'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1');
    expect(find.text('Gurgurtaa'), findsOneWidget);
    expect(find.text('0.00 Birrii'), findsOneWidget);
    expect(find.text('Almaz Trading'), findsOneWidget);
  });

  testWidgets('Amharic home uses Ethiopian calendar by default', (tester) async {
    await pumpApp(tester, setUpPrefs('am'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1');
    expect(find.text('ሽያጭ'), findsOneWidget);
    final date = tester.widget<Text>(find.byKey(const ValueKey('today-date'))).data!;
    expect(date, startsWith('ዛሬ · '));
    expect(RegExp(r'20\d\d$').firstMatch(date)!.group(0), isNot(DateTime.now().year.toString()),
        reason: 'Ethiopian year is 7–8 years behind Gregorian');
  });

  testWidgets('English user can switch to the Ethiopian calendar in settings', (tester) async {
    await pumpApp(tester, setUpPrefs('en'), session: signedIn, pins: {'u1': '1234'}, unlocked: 'u1');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-ethiopian')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Today: '), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.calendar'), 'ethiopian');
  });
}
