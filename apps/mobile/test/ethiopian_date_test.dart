import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/utils/date_display.dart';
import 'package:stock_mobile/core/utils/ethiopian_date.dart';

void main() {
  group('EthiopianDate.fromGregorian', () {
    final cases = <DateTime, EthiopianDate>{
      // Ethiopian New Year falls on Sep 12 before a Gregorian leap year, else Sep 11.
      DateTime(2019, 9, 12): const EthiopianDate(2012, 1, 1),
      DateTime(2023, 9, 12): const EthiopianDate(2016, 1, 1),
      DateTime(2024, 9, 11): const EthiopianDate(2017, 1, 1),
      DateTime(2025, 9, 11): const EthiopianDate(2018, 1, 1),
      // Pagume 6 exists in Ethiopian leap years (year % 4 == 3).
      DateTime(2023, 9, 11): const EthiopianDate(2015, 13, 6),
      DateTime(2024, 9, 10): const EthiopianDate(2016, 13, 5),
      // Genna (Ethiopian Christmas) = Tahsas 29, usually Jan 7.
      DateTime(2025, 1, 7): const EthiopianDate(2017, 4, 29),
      DateTime(2026, 12, 8): const EthiopianDate(2019, 3, 29),
      DateTime(2000, 1, 1): const EthiopianDate(1992, 4, 22),
    };

    cases.forEach((gregorian, expected) {
      test('$gregorian -> $expected', () {
        expect(EthiopianDate.fromGregorian(gregorian), expected);
      });
    });

    test('ignores time of day', () {
      expect(
        EthiopianDate.fromGregorian(DateTime(2025, 1, 7, 23, 59)),
        const EthiopianDate(2017, 4, 29),
      );
    });
  });

  test('round-trips every day across several leap cycles', () {
    var day = DateTime.utc(2010, 1, 1);
    final end = DateTime.utc(2032, 12, 31);
    while (!day.isAfter(end)) {
      final eth = EthiopianDate.fromGregorian(day);
      expect(eth.day, inInclusiveRange(1, EthiopianDate.daysInMonth(eth.year, eth.month)));
      expect(eth.toGregorian(), day);
      day = day.add(const Duration(days: 1));
    }
  });

  test('leap years', () {
    expect(EthiopianDate.isLeapYear(2015), isTrue);
    expect(EthiopianDate.isLeapYear(2016), isFalse);
    expect(EthiopianDate.daysInMonth(2015, 13), 6);
    expect(EthiopianDate.daysInMonth(2016, 13), 5);
  });

  group('DateDisplay', () {
    final date = DateTime(2025, 1, 7, 12);
    test('Ethiopian in Amharic', () {
      expect(const DateDisplay(languageCode: 'am', calendar: CalendarSystem.ethiopian).format(date), '29 ታኅሣሥ 2017');
    });
    test('Ethiopian in Afaan Oromoo', () {
      expect(const DateDisplay(languageCode: 'om', calendar: CalendarSystem.ethiopian).format(date), '29 Muddee 2017');
    });
    test('Gregorian in English', () {
      expect(const DateDisplay(languageCode: 'en', calendar: CalendarSystem.gregorian).format(date), '7 January 2025');
    });
    test('unknown language falls back to English names', () {
      expect(const DateDisplay(languageCode: 'fr', calendar: CalendarSystem.ethiopian).format(date), '29 Tahsas 2017');
    });
  });
}
