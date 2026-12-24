import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/customers/customers.dart';
import '../../core/sales/cart.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../customers/customer_pick_screen.dart';
import '../customers/customer_providers.dart';
import 'payment_parts.dart';
import 'receipt_screen.dart';
import 'sales_providers.dart';

/// Takes payment for [cart] as it is now: what the customer was told stays
/// what they pay, even when sync brings another price meanwhile.
void openPayment(BuildContext context, Location location, PricedCart cart) => unawaited(
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PaymentScreen(location: location, cart: cart))),
);

/// Payment by one or more methods (slice 5 spec §3.1, §4.2), in full, or
/// with the rest on credit for a chosen customer (slice 6 spec §3.1).
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.location, required this.cart});

  final Location location;
  final PricedCart cart;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  /// Made once: completing twice records one sale (§4.1).
  final String _saleId = const Uuid().v7();
  late final _parts = PaymentParts(_total);
  late String? _customerId = widget.cart.cart.customerId;
  bool _busy = false;
  String? _error;

  int get _total => widget.cart.amounts!.totalSantim;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final id = await Navigator.of(context).push(MaterialPageRoute<String>(builder: (_) => const CustomerPickScreen()));
    if (id != null) _setCustomer(id);
  }

  /// Kept with the cart: closing this screen doesn't lose who is buying.
  void _setCustomer(String? id) {
    if (!mounted) return;
    setState(() => _customerId = id);
    unawaited(ref.read(cartStoreProvider).setCustomer(widget.cart.cart.id, id));
  }

  /// Whether [credit] more is above what [customer] may owe, as this phone knows it (§4.3).
  static bool _overLimit(Customer customer, int credit) {
    final limit = customer.creditLimitSantim;
    return limit != null && credit > 0 && customer.owedSantim + credit > limit;
  }

  String _limitText(Customer customer, AppLocalizations l10n) => l10n.creditOverLimit(
    l10n.moneyAmount(Money.format(customer.creditLimitSantim!)),
    customer.name,
    l10n.moneyAmount(Money.format(customer.owedSantim > 0 ? customer.owedSantim : 0)),
  );

  Future<bool> _sellAnyway(Customer customer, AppLocalizations l10n) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(_limitText(customer, l10n)),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
            FilledButton(
              key: const ValueKey('pay-over-limit-ok'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.creditSellAnyway),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _complete(Customer? customer) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final business = ref.read(selectedBusinessProvider);
    final accounts = ref.read(accountsProvider);
    final access = ref.read(knownAccessProvider);
    final cart = widget.cart;
    if (_busy || business == null || accounts.activeUserId == null || access == null) return;
    final credit = _parts.credit;
    if (customer != null && _overLimit(customer, credit) && !await _sellAnyway(customer, l10n)) return;
    if (!mounted) return;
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
        payments: _parts.payments(),
        customer: customer,
        creditSantim: credit,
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
    final access = ref.watch(knownAccessProvider);
    final seesCustomers = access?.canSeeCustomers ?? false;
    final mayCredit = access?.canCredit(widget.location.id) ?? false;
    final chosen = seesCustomers && _customerId != null ? ref.watch(customerProvider(_customerId!)) : null;
    final customer = chosen?.value;
    // One still being read isn't a walk-in.
    final ready = chosen == null || chosen.hasValue;
    final mayOwe = customer != null && mayCredit;
    if (_parts.mayOwe != mayOwe) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _parts.mayOwe = mayOwe;
      });
    }

    /// Why it can't be completed; null when it can.
    String? problem() {
      final left = _parts.total - _parts.paid - _parts.credit;
      if (left > 0 && _parts.parts.every((p) => _parts.amountOf(p) != null)) {
        final amount = l10n.moneyAmount(Money.format(left));
        if (!mayCredit) return l10n.payNoCredit(amount);
        if (customer == null) return l10n.payChooseToOwe(amount);
      }
      if (_parts.problem(l10n) case final text?) return text;
      if (customer != null && _overLimit(customer, _parts.credit) && !access!.canManageCustomers) {
        return '${_limitText(customer, l10n)} ${l10n.creditAskManager}';
      }
      return null;
    }

    final big = theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800);

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.payAction)),
        bottomNavigationBar: ListenableBuilder(
          listenable: _parts,
          builder: (context, _) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error ?? problem() case final text?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        text,
                        key: const ValueKey('pay-left'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
                      ),
                    ),
                  if (customer != null && _parts.credit > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.payAfter(owedText(customer.owedSantim + _parts.credit, l10n)),
                        key: const ValueKey('pay-after'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  SaveButton(
                    key: const ValueKey('pay-complete'),
                    busy: _busy,
                    onPressed: ready && _parts.covered && problem() == null ? () => _complete(customer) : null,
                    label: _parts.credit > 0 ? l10n.payCompleteCredit(l10n.moneyAmount(Money.format(_parts.credit))) : l10n.payComplete,
                  ),
                ],
              ),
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
            if (seesCustomers)
              Card(
                child: ListTile(
                  key: const ValueKey('pay-customer'),
                  leading: const Icon(Icons.person_outline),
                  title: Text(customer?.name ?? l10n.payWalkIn),
                  subtitle: Text(customer == null ? l10n.payCustomer : owedText(customer.owedSantim, l10n)),
                  trailing: customer == null
                      ? const Icon(Icons.chevron_right)
                      : IconButton(
                          key: const ValueKey('pay-customer-remove'),
                          icon: const Icon(Icons.close),
                          tooltip: l10n.payRemoveCustomer,
                          onPressed: _busy ? null : () => _setCustomer(null),
                        ),
                  onTap: _busy ? null : _choose,
                ),
              ),
            if (_total > 0) PaymentPartsEditor(_parts, busy: _busy),
          ],
        ),
      ),
    );
  }
}
