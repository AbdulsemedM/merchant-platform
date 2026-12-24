import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/customers/customers.dart';
import 'package:stock_mobile/core/utils/date_display.dart';
import 'package:stock_mobile/features/customers/customer_providers.dart';
import 'package:stock_mobile/features/customers/statement.dart';
import 'package:stock_mobile/l10n/app_localizations.dart';

// The statement (docs/slices/06-customers-credit.md §3.6, criterion 12).

CustomerEntry entry(String id, String kind, int amount, int owed, DateTime at, {String? number, int? total, String? note}) => CustomerEntry(
  id: id,
  kind: kind,
  reason: kind == 'correction' ? 'mistake' : null,
  amountSantim: amount,
  balanceSantim: owed,
  number: number,
  totalSantim: total,
  note: note,
  locationId: 'l1',
  occurredAt: at,
);

final entries = [
  entry('1', 'sale', 9000, 59000, DateTime(2026, 12, 2, 9), number: 'ME-D01-000001', total: 19000),
  entry('2', 'sale', 0, 59000, DateTime(2026, 12, 3, 9), number: 'ME-D01-000002', total: 9500),
  entry('3', 'payment', -70000, -11000, DateTime(2026, 12, 4, 9), number: 'ME-D01-000003', total: 70000),
  entry('4', 'return', 0, -11000, DateTime(2026, 12, 5, 9), number: 'ME-D01-000004', total: 9500),
  entry('5', 'correction', 1000, -10000, DateTime(2026, 12, 6, 9), note: 'Ours only'),
];

void main() {
  group('months (both calendars)', () {
    const gregorian = DateDisplay(languageCode: 'en', calendar: CalendarSystem.gregorian);
    const ethiopian = DateDisplay(languageCode: 'en', calendar: CalendarSystem.ethiopian);

    test('Gregorian, over the new year', () {
      final now = DateTime(2027, 1, 15, 23, 59);
      expect(gregorian.monthStart(now), DateTime(2027));
      expect(gregorian.monthStart(now, ago: 1), DateTime(2026, 12));
    });

    test('Ethiopian: Tahsas starts on 10 December', () {
      final now = DateTime(2026, 12, 24, 9);
      expect(ethiopian.monthStart(now), DateTime(2026, 12, 10));
      expect(ethiopian.monthStart(now, ago: 1), DateTime(2026, 11, 10));
      expect(ethiopian.monthStart(DateTime(2026, 12, 10)), DateTime(2026, 12, 10));
      expect(ethiopian.monthStart(DateTime(2026, 12, 9, 23, 59)), DateTime(2026, 11, 10));
    });

    test('Ethiopian, over the new year: Pagume is the month before Meskerem', () {
      final meskerem = DateTime(2026, 9, 20);
      expect(ethiopian.format(ethiopian.monthStart(meskerem)), '1 Meskerem 2019');
      expect(ethiopian.format(ethiopian.monthStart(meskerem, ago: 1)), '1 Pagume 2018');
      expect(ethiopian.format(ethiopian.monthStart(meskerem, ago: 2)), '1 Nehase 2018');
    });

    test('last month ends where this month starts', () {
      for (final dates in [gregorian, ethiopian]) {
        final now = DateTime(2026, 12, 24, 9);
        expect(periodOf(StatementPeriod.lastMonth, dates, now).to, periodOf(StatementPeriod.thisMonth, dates, now).from);
        expect(periodOf(StatementPeriod.all, dates, now), (from: null, to: null));
      }
    });
  });

  group('reading', () {
    Future<CustomerHistoryPage> page(List<CustomerEntry> oldestFirst, String? before, {int size = 2}) async {
      final all = oldestFirst.reversed.toList();
      final from = before == null ? 0 : all.indexWhere((e) => e.id == before) + 1;
      final some = all.skip(from).take(size).toList();
      return (entries: some, startSantim: 50000, next: from + size < all.length ? some.last.id : null);
    }

    test('every page, oldest first', () async {
      final read = (await readStatement((before) => page(entries, before)))!;
      expect([for (final e in read.entries) e.id], ['1', '2', '3', '4', '5']);
      expect(read.startSantim, 50000);
    });

    test('an entry that arrives between two pages is read again, not missed', () async {
      // Made offline on the 2nd, it arrives once the first page has been read.
      final late = [
        entries[0],
        entry('late', 'sale', 100, 59100, DateTime(2026, 12, 2, 10), number: 'ME-D02-000001', total: 100),
        for (final e in entries.skip(1)) entry(e.id, e.kind, e.amountSantim, e.balanceSantim! + 100, e.occurredAt, number: e.number, total: e.totalSantim),
      ];
      var asked = 0;
      final read = (await readStatement((before) => page(asked++ == 0 ? entries : late, before)))!;
      expect([for (final e in read.entries) e.id], ['1', 'late', '2', '3', '4', '5']);
    });

    test('one that never agrees with the server isn’t shown', () async {
      final wrong = [entries[0], entries[2]].map((e) => entry(e.id, e.kind, e.amountSantim, 1, e.occurredAt)).toList();
      expect(await readStatement((before) => page(wrong, before)), isNull);
    });
  });

  for (final language in ['en', 'am', 'om']) {
    for (final calendar in CalendarSystem.values) {
      test('criterion 12: the opening amount and the entries make the closing amount [$language, ${calendar.name}]', () async {
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        final dates = DateDisplay(languageCode: language, calendar: calendar);
        final now = DateTime(2026, 12, 24, 9);
        final statement = Statement.of(
          (startSantim: 50000, entries: entries),
          business: 'Merkato Trading',
          customer: 'Abebe',
          period: (from: DateTime(2026, 12), to: null),
          now: now,
          l10n: l10n,
          dates: dates,
        );
        final sum = entries.fold(50000, (owed, e) => owed + e.amountSantim);
        expect(statement.start, owedText(50000, l10n));
        expect(statement.end, owedText(sum, l10n));
        expect(statement.end, statement.rows.last.owed);
        expect(statement.rows.map((r) => r.owed), [for (final e in entries) owedText(e.balanceSantim!, l10n)]);
        expect(statement.head, ['Merkato Trading', l10n.statementTitle, 'Abebe', '${dates.format(DateTime(2026, 12))} – ${dates.format(now)}']);
        expect(statement.text, isNot(contains('Ours only')), reason: 'notes are the shop’s own');
      });
    }
  }

  test('as text', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    const dates = DateDisplay(languageCode: 'en', calendar: CalendarSystem.gregorian);
    Statement of(StatementEntries read) => Statement.of(
      read,
      business: 'Merkato Trading',
      customer: 'Abebe',
      period: (from: DateTime(2026, 11), to: DateTime(2026, 12)),
      now: DateTime(2026, 12, 24),
      l10n: l10n,
      dates: dates,
    );
    expect(
      of((startSantim: 50000, entries: entries.take(4).toList())).text,
      'Merkato Trading\nStatement\nAbebe\n1 November 2026 – 30 November 2026\n\n'
      'At the start: Owes 500.00 Birr\n\n'
      '2 December 2026 · Sale ME-D01-000001\n  +90.00 → Owes 590.00 Birr\n'
      '3 December 2026 · Sale ME-D01-000002\n  95.00 paid → Owes 590.00 Birr\n'
      '4 December 2026 · Money received ME-D01-000003\n  −700.00 → Paid 110.00 Birr ahead\n'
      '5 December 2026 · Return ME-D01-000004\n  95.00 given back → Paid 110.00 Birr ahead\n\n'
      'At the end: Paid 110.00 Birr ahead',
    );
    expect(of((startSantim: 0, entries: const [])).text, contains('At the start: Owes nothing\n\nNothing in this period.\n\nAt the end: Owes nothing'));
  });
}
