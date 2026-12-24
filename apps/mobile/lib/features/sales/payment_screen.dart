import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/sales/cart.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'payment_parts.dart';
import 'receipt_screen.dart';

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

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  /// Made once: completing twice records one sale (§4.1).
  final String _saleId = const Uuid().v7();
  late final _parts = PaymentParts(_total);
  bool _busy = false;
  String? _error;

  int get _total => widget.cart.amounts!.totalSantim;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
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
        payments: _parts.payments(),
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
                  if (_error ?? _parts.problem(l10n) case final text?)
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
                    onPressed: _parts.covered ? _complete : null,
                    label: l10n.payComplete,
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
            if (_total > 0) PaymentPartsEditor(_parts, busy: _busy),
          ],
        ),
      ),
    );
  }
}
