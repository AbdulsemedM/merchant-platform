import 'package:flutter/material.dart';

import '../../core/customers/customers.dart';
import '../../core/utils/date_display.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import 'customer_providers.dart';

enum StatementPeriod { thisMonth, lastMonth, all }

/// [period]'s first moment, and the first one after it, in the phone's
/// calendar; null where it has no end.
({DateTime? from, DateTime? to}) periodOf(StatementPeriod period, DateDisplay dates, DateTime now) => switch (period) {
  StatementPeriod.thisMonth => (from: dates.monthStart(now), to: null),
  StatementPeriod.lastMonth => (from: dates.monthStart(now, ago: 1), to: dates.monthStart(now)),
  StatementPeriod.all => (from: null, to: null),
};

/// A customer's entries in a period, oldest first, with what they owed at its start.
typedef StatementEntries = ({int startSantim, List<CustomerEntry> entries});

/// Reads every page with [page]. An entry made offline can arrive between
/// two of them and be missed, so what they owed after each entry is added
/// up and compared with the server's; when it differs, all is read again.
/// Null when it kept changing.
Future<StatementEntries?> readStatement(Future<CustomerHistoryPage> Function(String? before) page) async {
  for (var attempt = 0; attempt < 3; attempt++) {
    final newestFirst = <CustomerEntry>[];
    int start;
    String? next;
    do {
      final read = await page(next);
      newestFirst.addAll(read.entries);
      start = read.startSantim;
      next = read.next;
    } while (next != null);
    final entries = newestFirst.reversed.toList();
    var owed = start;
    if (entries.every((e) => (owed += e.amountSantim) == e.balanceSantim)) return (startSantim: start, entries: entries);
  }
  return null;
}

/// What a statement says (slice 6 spec §3.6), in the phone's language and
/// calendar. The picture and the text are made from it. Notes stay out: they
/// are the shop's own.
@immutable
class Statement {
  const Statement._({
    required this.head,
    required this.start,
    required this.rows,
    required this.end,
    required this.empty,
    required this.startLabel,
    required this.endLabel,
  });

  /// The business, "Statement", the customer and the period.
  final List<String> head;
  final String startLabel;
  final String start;
  final List<({String date, String label, String amount, String owed})> rows;
  final String endLabel;
  final String end;

  /// Said when there are no [rows].
  final String empty;

  factory Statement.of(
    StatementEntries read, {
    required String business,
    required String customer,
    required ({DateTime? from, DateTime? to}) period,
    required DateTime now,
    required AppLocalizations l10n,
    required DateDisplay dates,
  }) {
    var owed = read.startSantim;
    final rows = [
      for (final e in read.entries)
        (date: dates.format(e.occurredAt), label: entryLabel(e, l10n), amount: entryAmount(e, l10n), owed: owedText(owed += e.amountSantim, l10n)),
    ];
    final first = period.from ?? read.entries.firstOrNull?.occurredAt;
    final last = period.to == null ? now : DateTime(period.to!.year, period.to!.month, period.to!.day - 1);
    return Statement._(
      head: [
        business,
        l10n.statementTitle,
        customer,
        [if (first != null) dates.format(first), dates.format(last)].join(' – '),
      ],
      startLabel: l10n.statementStart,
      start: owedText(read.startSantim, l10n),
      rows: rows,
      endLabel: l10n.statementEnd,
      end: owedText(owed, l10n),
      empty: l10n.statementEmpty,
    );
  }

  /// For chats and SMS.
  String get text => [
    head.join('\n'),
    '$startLabel: $start',
    if (rows.isEmpty) empty else [for (final r in rows) '${r.date} · ${r.label}\n  ${r.amount} → ${r.owed}'].join('\n'),
    '$endLabel: $end',
  ].join('\n\n');
}

/// "+90.00", "−300.00", or for one that changed no debt, what it was worth.
String entryAmount(CustomerEntry e, AppLocalizations l10n) {
  if (e.amountSantim != 0) return '${e.amountSantim > 0 ? '+' : '−'}${Money.format(e.amountSantim.abs())}';
  final total = Money.format(e.totalSantim ?? 0);
  return e.kind == 'return' ? l10n.statementGivenBack(total) : l10n.customerEntryPaid(total);
}

/// The statement as it's shown and shared as a picture. A long one is only
/// shown ([lazy]): rows are built as they are scrolled to.
class StatementView extends StatelessWidget {
  const StatementView(this.statement, {super.key, this.lazy = false});

  final Statement statement;
  final bool lazy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium;
    final strong = body?.copyWith(fontWeight: FontWeight.w700);
    final s = statement;

    Widget line(String label, String value, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: LayoutBuilder(
        builder: (context, size) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label, style: style)),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: size.maxWidth * 0.55),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: style)),
            ),
          ],
        ),
      ),
    );

    final top = [
      Text(s.head.first, textAlign: TextAlign.center, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      for (final h in s.head.skip(1)) Text(h, textAlign: TextAlign.center, style: body),
      const Divider(height: 24),
      line(s.startLabel, s.start, strong),
      const Divider(height: 24),
      if (s.rows.isEmpty) Text(s.empty, textAlign: TextAlign.center, style: body),
    ];
    Widget row(int i) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [line(s.rows[i].label, s.rows[i].amount, strong), line(s.rows[i].date, s.rows[i].owed, theme.textTheme.bodySmall)],
      ),
    );
    final bottom = [const Divider(height: 24), line(s.endLabel, s.end, strong)];

    if (lazy) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: top.length + s.rows.length + bottom.length,
        itemBuilder: (_, i) => i < top.length
            ? top[i]
            : i < top.length + s.rows.length
            ? row(i - top.length)
            : bottom[i - top.length - s.rows.length],
      );
    }
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...top, for (var i = 0; i < s.rows.length; i++) row(i), ...bottom],
        ),
      ),
    );
  }
}
