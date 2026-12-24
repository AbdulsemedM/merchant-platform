import 'package:flutter/material.dart';

import '../../core/api/models.dart';
import '../../core/customers/customers.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/date_display.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import 'sales_providers.dart';

/// What a receipt says (slice 5 spec §3.4; for money received, slice 6
/// §3.3), in the phone's language. The picture and the text
/// are made from it, so they always say the same.
@immutable
class Receipt {
  const Receipt._({
    required this.business,
    required this.head,
    this.lines = const [],
    this.sums = const [],
    required this.total,
    required this.payments,
    this.after = const [],
    required this.note,
  });

  final String business;

  /// Address, phone, TIN, location, number, date and time, cashier, customer.
  final List<String> head;
  final List<({String name, String detail, String amount})> lines;

  /// Between the lines and the total: subtotal, discount, tax.
  final List<({String label, String amount})> sums;
  final ({String label, String amount}) total;

  /// Each payment, what was given and the change; for a sale, what is on credit.
  final List<({String label, String amount})> payments;

  /// What the customer owes now; empty when they aren't known.
  final List<({String label, String amount})> after;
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
        ..._place(business, location, l10n),
        sale.number,
        '${dates.format(sale.occurredAt)} ${dates.time(sale.occurredAt)}',
        if (sale.actorName != null) '${l10n.roleCashier}: ${sale.actorName}',
        if (sale.customerName case final name?) l10n.receiptCustomer(name),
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
        ..._payments(sale.payments, l10n),
        if (sale.creditSantim > 0) (label: l10n.payOnCredit, amount: Money.format(sale.creditSantim)),
      ],
      note: l10n.receiptNotFiscal,
    );
  }

  /// Money received from a customer.
  factory Receipt.ofPayment(
    CustomerPayment payment, {
    required BusinessSummary business,
    required String location,
    required AppLocalizations l10n,
    required DateDisplay dates,
  }) => Receipt._(
    business: business.name,
    head: [
      ..._place(business, location, l10n),
      payment.number,
      '${dates.format(payment.occurredAt)} ${dates.time(payment.occurredAt)}',
      if (payment.actorName != null) l10n.receiptReceivedBy(payment.actorName!),
      l10n.receiptFrom(payment.customerName),
      if (payment.cancelled) l10n.customerPaymentCancelled,
    ],
    total: (label: l10n.moneyReceived, amount: l10n.moneyAmount(Money.format(payment.totalSantim))),
    payments: _payments(payment.payments, l10n),
    after: [
      (
        label: payment.owedAfterSantim < 0 ? l10n.receiptPaidAhead : l10n.receiptStillOwes,
        amount: Money.format(payment.owedAfterSantim.abs()),
      ),
    ],
    note: l10n.receiptNotFiscal,
  );

  /// Where it was: address, phone, TIN and location.
  static List<String> _place(BusinessSummary business, String location, AppLocalizations l10n) => [
    if (business.address != null || business.city != null) [?business.address, ?business.city].join(', '),
    ?business.phone,
    if (business.tin case final tin?) '${l10n.businessTinLabel}: $tin',
    if (location.isNotEmpty) location,
  ];

  static List<({String label, String amount})> _payments(List<Payment> payments, AppLocalizations l10n) => [
    for (final p in payments) ...[
      (label: [paymentLabel(p.method, l10n), ?p.reference].join(' · '), amount: Money.format(p.amountSantim)),
      if (p.tenderedSantim != null && p.changeSantim > 0) ...[
        (label: l10n.payGiven, amount: Money.format(p.tenderedSantim!)),
        (label: l10n.payChange, amount: Money.format(p.changeSantim)),
      ],
    ],
  ];

  /// For chats and SMS.
  String get text => [
    [business, ...head],
    [
      for (final l in lines) ...[l.name, '  ${l.detail} = ${l.amount}'],
    ],
    [for (final s in sums) '${s.label}: ${s.amount}', '${total.label}: ${total.amount}'],
    [for (final p in payments) '${p.label}: ${p.amount}'],
    [for (final a in after) '${a.label}: ${a.amount}'],
    [note],
  ].where((block) => block.isNotEmpty).map((block) => block.join('\n')).join('\n\n');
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
      child: LayoutBuilder(
        builder: (context, size) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label, style: style ?? body)),
            const SizedBox(width: 12),
            // Millions in large text get smaller rather than cut off.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: size.maxWidth * 0.6),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(amount, style: style ?? body)),
            ),
          ],
        ),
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
            if (receipt.lines.isNotEmpty) const Divider(height: 24),
            for (final l in receipt.lines) ...[Text(l.name, style: strong), row(l.detail, l.amount)],
            const Divider(height: 24),
            for (final s in receipt.sums) row(s.label, s.amount),
            row(receipt.total.label, receipt.total.amount, theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            if (receipt.payments.isNotEmpty) const Divider(height: 24),
            for (final p in receipt.payments) row(p.label, p.amount),
            if (receipt.after.isNotEmpty) const Divider(height: 24),
            for (final a in receipt.after) row(a.label, a.amount, strong),
            const SizedBox(height: 16),
            Text(receipt.note, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
