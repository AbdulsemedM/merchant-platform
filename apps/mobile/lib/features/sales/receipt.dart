import 'package:flutter/material.dart';

import '../../core/api/models.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/date_display.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import 'sales_providers.dart';

/// What a receipt says (slice 5 spec §3.4), in the phone's language. The
/// picture and the text are made from it, so they always say the same.
@immutable
class Receipt {
  const Receipt._({required this.business, required this.head, required this.lines, required this.sums, required this.total, required this.payments, required this.note});

  final String business;

  /// Address, phone, TIN, location, number, date and time, cashier.
  final List<String> head;
  final List<({String name, String detail, String amount})> lines;

  /// Between the lines and the total: subtotal, discount, tax.
  final List<({String label, String amount})> sums;
  final ({String label, String amount}) total;

  /// Each payment, what was given and the change.
  final List<({String label, String amount})> payments;
  final String note;

  factory Receipt.of(
    Sale sale, {
    required BusinessSummary business,
    required String location,
    required AppLocalizations l10n,
    required DateDisplay dates,
  }) {
    final rate = sale.lines.fold(0, (rate, l) => l.taxRateBp > rate ? l.taxRateBp : rate);
    final taxed = sale.taxName != null && rate > 0;
    final tax = taxed ? l10n.taxSummary(sale.taxName!, formatRate(rate)) : '';
    return Receipt._(
      business: business.name,
      head: [
        if (business.address != null || business.city != null) [?business.address, ?business.city].join(', '),
        ?business.phone,
        if (business.tin case final tin?) '${l10n.businessTinLabel}: $tin',
        if (location.isNotEmpty) location,
        sale.number,
        '${dates.format(sale.occurredAt)} ${dates.time(sale.occurredAt)}',
        if (sale.actorName != null) '${l10n.roleCashier}: ${sale.actorName}',
      ],
      lines: [
        for (final l in sale.lines)
          (
            name: l.productName,
            detail: '${Quantity.format(l.quantityMilli)} ${unitLabel(l.unit, l10n)} × ${Money.format(l.priceSantim)}',
            amount: Money.format(l.amounts.amountSantim),
          ),
      ],
      sums: [
        if (sale.discountSantim > 0 || (taxed && !sale.taxIncluded)) (label: l10n.saleSubtotal, amount: Money.format(sale.amountSantim)),
        if (sale.discountSantim > 0) (label: l10n.discountAction, amount: Money.format(-sale.discountSantim)),
        if (taxed)
          (
            label: sale.taxIncluded ? l10n.priceTaxIncluded(tax) : l10n.priceTaxAdded(tax),
            amount: Money.format(sale.taxSantim),
          ),
      ],
      total: (label: l10n.saleTotal, amount: l10n.moneyAmount(Money.format(sale.totalSantim))),
      payments: [
        for (final p in sale.payments) ...[
          (label: [paymentLabel(p.method, l10n), ?p.reference].join(' · '), amount: Money.format(p.amountSantim)),
          if (p.tenderedSantim != null && p.changeSantim > 0) ...[
            (label: l10n.payGiven, amount: Money.format(p.tenderedSantim!)),
            (label: l10n.payChange, amount: Money.format(p.changeSantim)),
          ],
        ],
      ],
      note: l10n.receiptNotFiscal,
    );
  }

  /// For chats and SMS.
  String get text => [
    business,
    ...head,
    '',
    for (final l in lines) ...[l.name, '  ${l.detail} = ${l.amount}'],
    '',
    for (final s in sums) '${s.label}: ${s.amount}',
    '${total.label}: ${total.amount}',
    '',
    for (final p in payments) '${p.label}: ${p.amount}',
    if (payments.isNotEmpty) '',
    note,
  ].join('\n');
}

/// The receipt as it's shown and shared as a picture.
class ReceiptView extends StatelessWidget {
  const ReceiptView(this.receipt, {super.key});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium;
    final strong = body?.copyWith(fontWeight: FontWeight.w700);
    Widget row(String label, String amount, [TextStyle? style]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style ?? body)),
          const SizedBox(width: 12),
          Text(amount, style: style ?? body),
        ],
      ),
    );

    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(receipt.business, textAlign: TextAlign.center, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            for (final h in receipt.head) Text(h, textAlign: TextAlign.center, style: body),
            const Divider(height: 24),
            for (final l in receipt.lines) ...[Text(l.name, style: strong), row(l.detail, l.amount)],
            const Divider(height: 24),
            for (final s in receipt.sums) row(s.label, s.amount),
            row(receipt.total.label, receipt.total.amount, theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            if (receipt.payments.isNotEmpty) const Divider(height: 24),
            for (final p in receipt.payments) row(p.label, p.amount),
            const SizedBox(height: 16),
            Text(receipt.note, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
