import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/customers/customers.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../sales/receipt.dart';
import '../sales/receipt_screen.dart';

/// The receipt of money received (slice 6 spec §3.3): right after it's
/// recorded, and later from the customer's history, where it can be
/// cancelled (§3.5). Closes with true when it was.
class CustomerPaymentScreen extends ConsumerStatefulWidget {
  const CustomerPaymentScreen({super.key, required this.payment, this.justRecorded = false});

  final CustomerPayment payment;

  /// Shows the change to give, and **Done**.
  final bool justRecorded;

  @override
  ConsumerState<CustomerPaymentScreen> createState() => _CustomerPaymentScreenState();
}

class _CustomerPaymentScreenState extends ConsumerState<CustomerPaymentScreen> {
  final _picture = GlobalKey();
  bool _busy = false;

  /// Gives it back (§4.4): online, so that it happens once.
  Future<void> _cancel(String businessId) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    // The server doesn't have it yet.
    if (widget.payment.status == SaleStatus.pending) return say(l10n.paymentCancelOffline);
    final reason = await askReason(
      context,
      title: '${l10n.paymentCancelAction}?',
      message: l10n.paymentCancelMessage(l10n.moneyAmount(Money.format(widget.payment.totalSantim)), widget.payment.customerName),
      missing: l10n.paymentCancelWhy,
      action: l10n.paymentCancelAction,
      actionKey: const ValueKey('payment-cancel-confirm'),
      keep: l10n.paymentCancelKeep,
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final sync = ref.read(syncServiceProvider);
    try {
      final balance = await ref.read(apiClientProvider).cancelCustomerPayment(businessId, widget.payment.id, reason: reason);
      await sync.ready;
      await sync.customers.storeBalance(businessId, balance);
      say(l10n.paymentCancelDone);
    } on Object catch (e) {
      // On another phone, or here when the answer to the first try was lost.
      final already = e is ApiException && e.code == 'already_cancelled';
      say(e is NetworkException ? l10n.paymentCancelOffline : errorText(e, l10n));
      if (!already) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      unawaited(sync.syncNow());
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final business = ref.watch(selectedBusinessProvider);
    if (business == null) return Scaffold(appBar: AppBar());
    final payment = widget.payment;
    final receipt = Receipt.ofPayment(
      payment,
      business: business,
      location: ref.watch(locationsProvider).value?.where((l) => l.id == payment.locationId).firstOrNull?.name ?? '',
      l10n: l10n,
      dates: ref.watch(appSettingsProvider).dateDisplay,
    );
    final mayCancel =
        !widget.justRecorded &&
        !payment.cancelled &&
        payment.status != SaleStatus.quarantined &&
        (ref.watch(knownAccessProvider)?.can('customers.manage', payment.locationId) ?? false);
    final change = widget.justRecorded ? payment.payments.fold(0, (sum, p) => sum + p.changeSantim) : 0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyReceived)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('receipt-share'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.shareAction),
                  onPressed: () => shareReceipt(context, ref, receipt.text, payment.number, _picture),
                ),
              ),
              if (widget.justRecorded) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('receipt-done'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(MaterialLocalizations.of(context).okButtonLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (change > 0) ...[
              Text(l10n.payChange, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.moneyAmount(Money.format(change)),
                  key: const ValueKey('receipt-change'),
                  style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 16),
            ],
            RepaintBoundary(key: _picture, child: ReceiptView(receipt)),
            if (mayCancel) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                key: const ValueKey('payment-cancel'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: theme.colorScheme.error),
                icon: const Icon(Icons.money_off),
                label: Text(l10n.paymentCancelAction),
                onPressed: _busy ? null : () => _cancel(business.id),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
