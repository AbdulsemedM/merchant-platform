import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/sales/cart.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'receipt_screen.dart';
import 'sale_dialogs.dart';
import 'sales_providers.dart';

/// Takes payment for [cart] as it is now: what the customer was told stays
/// what they pay, even when sync brings another price meanwhile.
void openPayment(BuildContext context, Location location, PricedCart cart) => unawaited(
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PaymentScreen(location: location, cart: cart))),
);

/// Payment in full by one or more methods (slice 5 spec §3.1, §4.2).
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.location, required this.cart});

  final Location location;
  final PricedCart cart;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

/// One method and its part of the total. Until its amount is typed, the
/// last part is whatever the others leave.
class _Part {
  _Part(this.method);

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

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  /// Made once: completing twice records one sale (§4.1).
  final String _saleId = const Uuid().v7();
  final List<_Part> _parts = [_Part('cash')];
  bool _busy = false;
  String? _error;

  int get _total => widget.cart.amounts!.totalSantim;

  @override
  void dispose() {
    for (final p in _parts) {
      p.dispose();
    }
    super.dispose();
  }

  /// [part]'s amount in santim; null when what is typed isn't one.
  int? _amountOf(_Part part) {
    if (part.typed) return part.amount.text.trim().isEmpty ? 0 : parseAmount(part.amount.text);
    final others = _parts.where((p) => p != part).fold(0, (sum, p) => sum + (p.typed ? _amountOf(p) ?? 0 : 0));
    return others > _total ? 0 : _total - others;
  }

  /// What the customer gave for a cash [part]; null when nothing is typed.
  int? _givenOf(_Part part) => part.method == 'cash' && part.given.text.trim().isNotEmpty ? parseAmount(part.given.text) : null;

  bool _givenWrong(_Part part) {
    if (part.method != 'cash' || part.given.text.trim().isEmpty) return false;
    final given = _givenOf(part);
    return given == null || given < (_amountOf(part) ?? 0);
  }

  int get _paid => _parts.fold(0, (sum, p) => sum + (_amountOf(p) ?? 0));

  bool get _covered =>
      _paid == _total &&
      _parts.every((p) => !_givenWrong(p) && _amountOf(p) != null && (_total == 0 || _amountOf(p)! > 0));

  /// Applies a change, then shows what is left in the part that takes the rest.
  void _change(VoidCallback change) => setState(() {
    change();
    for (final p in _parts) {
      if (!p.typed) p.amount.text = Money.format(_amountOf(p)!).replaceAll(',', '');
    }
  });

  void _add() {
    final used = {for (final p in _parts) p.method};
    _change(() {
      // The one before waits for its amount; the new one takes the rest.
      for (final p in _parts.where((p) => !p.typed)) {
        p.typed = true;
        p.amount.clear();
      }
      _parts.add(_Part(paymentMethods.firstWhere((m) => !used.contains(m), orElse: () => 'other')));
    });
  }

  void _remove(_Part part) {
    _change(() {
      _parts.remove(part);
      if (_parts.length == 1) _parts.single.typed = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => part.dispose());
  }

  Future<void> _complete() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final business = ref.read(selectedBusinessProvider);
    final accounts = ref.read(accountsProvider);
    final access = ref.read(knownAccessProvider);
    final cart = widget.cart;
    if (_busy || business == null || accounts.activeUserId == null || access == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = ref.read(syncServiceProvider);
    try {
      await sync.ready;
      await sync.sales.complete(
        business.id,
        id: _saleId,
        actorId: accounts.activeUserId!,
        actorName: accounts.active?.user.name,
        location: widget.location,
        deviceCode: access.deviceCode,
        priceLevelId: cart.cart.priceLevelId,
        tax: cart.tax,
        lines: [
          for (final l in cart.lines)
            (
              id: const Uuid().v7(),
              product: l.line.product,
              unit: l.line.unit,
              quantityMilli: l.line.quantityMilli,
              listPriceSantim: l.listPriceSantim,
              priceSantim: l.priceSantim!,
              priceReason: l.priceOverridden ? l.line.priceReason : null,
              taxRateBp: l.taxRateBp,
            ),
        ],
        discountSantim: cart.cart.discountSantim,
        discountReason: cart.cart.discountReason,
        payments: [
          if (_total > 0)
            for (final p in _parts)
              Payment(
                id: p.id,
                method: p.method,
                amountSantim: _amountOf(p)!,
                tenderedSantim: _givenOf(p),
                reference: p.method == 'cash' || p.reference.text.trim().isEmpty ? null : p.reference.text.trim(),
              ),
        ],
        occurredAt: DateTime.now(),
        cartId: cart.cart.id,
      );
    } on Object catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'sales'));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.saleNotSaved;
      });
      return;
    }
    unawaited(sync.syncNow());
    if (!mounted) return;
    // Back from the receipt is Sell, ready for the next customer.
    unawaited(
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => ReceiptScreen(saleId: _saleId)),
        (route) => route.settings is Page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = _total - _paid;
    final big = theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800);

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.payAction)),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error ??
                        (left > 0
                            ? l10n.payStillDue(l10n.moneyAmount(Money.format(left)))
                            : left < 0
                            ? l10n.payTooMuch(l10n.moneyAmount(Money.format(-left)))
                            : _total > 0 && _parts.any((p) => (_amountOf(p) ?? 0) == 0)
                            ? l10n.priceInvalid
                            : null)
                    case final text?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      text,
                      key: const ValueKey('pay-left'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                SaveButton(
                  key: const ValueKey('pay-complete'),
                  busy: _busy,
                  onPressed: _covered ? _complete : null,
                  label: l10n.payComplete,
                ),
              ],
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.payDue, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.moneyAmount(Money.format(_total)), key: const ValueKey('pay-due'), style: big),
            ),
            const SizedBox(height: 16),
            if (_total > 0) ...[
              for (final p in _parts) _partCard(p, l10n, theme),
              const SizedBox(height: 8),
              TextButton.icon(
                key: const ValueKey('pay-add'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.add),
                label: Text(l10n.payAdd),
                onPressed: _parts.length >= 10 || _busy ? null : _add,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _partCard(_Part part, AppLocalizations l10n, ThemeData theme) {
    final i = _parts.indexOf(part);
    final amount = _amountOf(part);
    final given = _givenOf(part);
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
                          onSelected: (_) => setState(() => part.method = m),
                        ),
                    ],
                  ),
                ),
                if (_parts.length > 1)
                  IconButton(
                    key: ValueKey('pay-remove-$i'),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.payRemove,
                    onPressed: () => _remove(part),
                  ),
              ],
            ),
            if (_parts.length > 1) ...[
              const SizedBox(height: 12),
              TextField(
                key: ValueKey('pay-amount-$i'),
                controller: part.amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: moneyInput,
                autofocus: part.typed && i == _parts.length - 2,
                onChanged: (_) => _change(() => part.typed = true),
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
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.payGiven,
                  errorText: !_givenWrong(part)
                      ? null
                      : given == null
                      ? l10n.priceInvalid
                      : l10n.payStillDue(l10n.moneyAmount(Money.format(amount! - given))),
                ),
              ),
              if (given != null && !_givenWrong(part) && amount != null) ...[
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
