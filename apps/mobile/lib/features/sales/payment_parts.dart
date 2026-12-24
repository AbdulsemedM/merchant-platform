import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import 'sale_dialogs.dart';
import 'sales_providers.dart';

/// One method and its part of the total. Until its amount is typed, the
/// last part is whatever the others leave.
class PaymentPart {
  PaymentPart(this.method);

  final String id = const Uuid().v7();
  String method;
  final amount = TextEditingController();
  final given = TextEditingController();
  final reference = TextEditingController();
  bool typed = false;

  void dispose() {
    amount.dispose();
    given.dispose();
    reference.dispose();
  }
}

/// How a total is paid, by one method or several (slice 5 spec §4.2):
/// for a sale, and for money received from a customer. With [mayOwe], what
/// the parts don't cover is left on credit, all of it when there are none
/// (slice 6 spec §3.1).
class PaymentParts extends ChangeNotifier {
  PaymentParts([this._total = 0]);

  final List<PaymentPart> parts = [PaymentPart('cash')];

  /// Santim to pay.
  int get total => _total;
  int _total;
  set total(int value) => _change(() => _total = value);

  bool get mayOwe => _mayOwe;
  bool _mayOwe = false;
  set mayOwe(bool value) {
    if (value == _mayOwe) return;
    _change(() {
      _mayOwe = value;
      if (value) return;
      // Everything is to be paid again.
      if (parts.isEmpty) parts.add(PaymentPart('cash'));
      if (parts.length == 1) parts.single.typed = false;
    });
  }

  @override
  void dispose() {
    for (final p in parts) {
      p.dispose();
    }
    super.dispose();
  }

  /// [part]'s amount in santim; null when what is typed isn't one.
  int? amountOf(PaymentPart part) {
    if (part.typed) return part.amount.text.trim().isEmpty ? 0 : parseAmount(part.amount.text);
    final others = parts.where((p) => p != part).fold(0, (sum, p) => sum + (p.typed ? amountOf(p) ?? 0 : 0));
    return others > _total ? 0 : _total - others;
  }

  /// What the customer gave for a cash [part]; null when nothing is typed.
  int? givenOf(PaymentPart part) => part.method == 'cash' && part.given.text.trim().isNotEmpty ? parseAmount(part.given.text) : null;

  bool givenWrong(PaymentPart part) {
    if (part.method != 'cash' || part.given.text.trim().isEmpty) return false;
    final given = givenOf(part);
    return given == null || given < (amountOf(part) ?? 0);
  }

  int get paid => parts.fold(0, (sum, p) => sum + (amountOf(p) ?? 0));

  /// What is left unpaid, for a customer who may owe.
  int get credit => _mayOwe && paid < _total ? _total - paid : 0;

  /// Whether the parts, with what is on credit, are the total, each with an
  /// amount; one left empty is no payment when the rest may be on credit.
  bool get covered =>
      paid + credit == _total &&
      parts.every((p) => !givenWrong(p) && amountOf(p) != null && (_total == 0 || _mayOwe || amountOf(p)! > 0));

  /// Why the parts aren't the total, for the person; null when they are.
  String? problem(AppLocalizations l10n) {
    if (parts.any((p) => amountOf(p) == null)) return l10n.priceInvalid;
    final left = _total - paid - credit;
    if (left > 0) return l10n.payStillDue(l10n.moneyAmount(Money.format(left)));
    if (left < 0) return l10n.payTooMuch(l10n.moneyAmount(Money.format(-left)));
    return _total > 0 && !_mayOwe && parts.any((p) => amountOf(p) == 0) ? l10n.priceInvalid : null;
  }

  /// To record; none when there is nothing to pay.
  List<Payment> payments() => [
    for (final p in parts)
      if (amountOf(p)! > 0)
        Payment(
          id: p.id,
          method: p.method,
          amountSantim: amountOf(p)!,
          tenderedSantim: givenOf(p),
          reference: p.method == 'cash' || p.reference.text.trim().isEmpty ? null : p.reference.text.trim(),
        ),
  ];

  /// Applies a change, then shows what is left in the part that takes the rest.
  void _change(VoidCallback change) {
    change();
    for (final p in parts) {
      if (!p.typed) p.amount.text = Money.format(amountOf(p)!).replaceAll(',', '');
    }
    notifyListeners();
  }

  void typed(PaymentPart part) => _change(() => part.typed = true);

  void method(PaymentPart part, String method) => _change(() => part.method = method);

  /// What was given or a reference was typed.
  void touched() => notifyListeners();

  void add() {
    final used = {for (final p in parts) p.method};
    _change(() {
      // The one before waits for its amount; the new one takes the rest.
      for (final p in parts.where((p) => !p.typed)) {
        p.typed = true;
        p.amount.clear();
      }
      parts.add(PaymentPart(paymentMethods.firstWhere((m) => !used.contains(m), orElse: () => 'other')));
    });
  }

  void remove(PaymentPart part) {
    _change(() {
      parts.remove(part);
      // The last one pays it all, unless the rest may be on credit.
      if (parts.length == 1 && !_mayOwe) parts.single.typed = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => part.dispose());
  }

  /// Leaves the whole total on credit.
  void clear() {
    for (final p in [...parts]) {
      remove(p);
    }
  }
}

/// A card per part, and **Add payment**.
class PaymentPartsEditor extends StatelessWidget {
  const PaymentPartsEditor(this.parts, {super.key, required this.busy});

  final PaymentParts parts;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: parts,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p) in parts.parts.indexed) _card(i, p, l10n, theme),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const ValueKey('pay-add'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.add),
            label: Text(l10n.payAdd),
            onPressed: parts.parts.length >= 10 || busy ? null : parts.add,
          ),
          if (parts.mayOwe && parts.parts.isNotEmpty)
            TextButton.icon(
              key: const ValueKey('pay-all-credit'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.schedule),
              label: Text(l10n.payAllCredit),
              onPressed: busy ? null : parts.clear,
            ),
        ],
      ),
    );
  }

  Widget _card(int i, PaymentPart part, AppLocalizations l10n, ThemeData theme) {
    // Alone it's the whole total, unless it may be less.
    final several = parts.parts.length > 1 || parts.mayOwe;
    final amount = parts.amountOf(part);
    final given = parts.givenOf(part);
    final givenWrong = parts.givenWrong(part);
    return Card(
      key: ValueKey('pay-part-${part.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final m in paymentMethods)
                        ChoiceChip(
                          key: ValueKey('pay-$i-$m'),
                          label: Text(paymentLabel(m, l10n)),
                          selected: part.method == m,
                          onSelected: (_) => parts.method(part, m),
                        ),
                    ],
                  ),
                ),
                if (several)
                  IconButton(
                    key: ValueKey('pay-remove-$i'),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.payRemove,
                    onPressed: () => parts.remove(part),
                  ),
              ],
            ),
            if (several) ...[
              const SizedBox(height: 12),
              TextField(
                key: ValueKey('pay-amount-$i'),
                controller: part.amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: moneyInput,
                autofocus: part.typed && parts.parts.length > 1 && i == parts.parts.length - 2,
                onChanged: (_) => parts.typed(part),
                decoration: InputDecoration(labelText: l10n.discountAmount, errorText: amount == null ? l10n.priceInvalid : null),
              ),
            ],
            const SizedBox(height: 12),
            if (part.method == 'cash') ...[
              TextField(
                key: ValueKey('pay-given-$i'),
                controller: part.given,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: moneyInput,
                onChanged: (_) => parts.touched(),
                decoration: InputDecoration(
                  labelText: l10n.payGiven,
                  errorText: !givenWrong
                      ? null
                      : given == null
                      ? l10n.priceInvalid
                      : l10n.payStillDue(l10n.moneyAmount(Money.format(amount! - given))),
                ),
              ),
              if (given != null && !givenWrong && amount != null) ...[
                const SizedBox(height: 12),
                Text(l10n.payChange, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.moneyAmount(Money.format(given - amount)),
                    key: const ValueKey('pay-change'),
                    style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ] else
              TextField(
                key: ValueKey('pay-reference-$i'),
                controller: part.reference,
                maxLength: 100,
                decoration: InputDecoration(labelText: l10n.payReference, counterText: ''),
              ),
          ],
        ),
      ),
    );
  }
}
