import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/customers/customers.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../sales/payment_parts.dart';
import '../sales/sale_dialogs.dart';
import 'customer_payment_screen.dart';
import 'customer_providers.dart';
import 'customers_screen.dart' show owedStyle;

/// Money received from [customer] (slice 6 spec §3.3, §4.4): starts with all
/// they owe; the person changes it to what they were given.
class CollectScreen extends ConsumerStatefulWidget {
  const CollectScreen({super.key, required this.customer});

  final Customer customer;

  @override
  ConsumerState<CollectScreen> createState() => _CollectScreenState();
}

class _CollectScreenState extends ConsumerState<CollectScreen> {
  /// Made once: recording twice is one payment (§4.4).
  final String _id = const Uuid().v7();
  late final _amount = TextEditingController(
    text: widget.customer.owedSantim > 0 ? Money.format(widget.customer.owedSantim).replaceAll(',', '') : '',
  );
  late final _parts = PaymentParts(widget.customer.owedSantim > 0 ? widget.customer.owedSantim : 0);
  bool _touched = false;
  bool _busy = false;
  String? _error;

  /// What is typed, or null when it isn't an amount.
  int? get _total => parseAmount(_amount.text);

  @override
  void dispose() {
    _amount.dispose();
    _parts.dispose();
    super.dispose();
  }

  Future<void> _record(Customer customer, Location location) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final business = ref.read(selectedBusinessProvider);
    final accounts = ref.read(accountsProvider);
    final access = ref.read(knownAccessProvider);
    if (_busy || business == null || accounts.activeUserId == null || access == null) return;
    // Another phone may know of a sale this one hasn't heard of, so more than
    // the debt is only a warning.
    if (_parts.total > customer.owedSantim && !await _keepAhead(customer, l10n)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = ref.read(syncServiceProvider);
    final CustomerPayment? payment;
    try {
      await sync.ready;
      await sync.customers.receive(
        business.id,
        id: _id,
        actorId: accounts.activeUserId!,
        actorName: accounts.active?.user.name,
        customer: customer,
        location: location,
        deviceCode: access.deviceCode,
        payments: _parts.payments(),
        occurredAt: DateTime.now(),
      );
      payment = await ref.read(customerStoreProvider).payment(_id);
    } on Object catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'customers'));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.collectNotSaved;
      });
      return;
    }
    unawaited(sync.syncNow());
    if (!mounted) return;
    unawaited(
      navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => CustomerPaymentScreen(payment: payment!, justRecorded: true))),
    );
  }

  Future<bool> _keepAhead(Customer customer, AppLocalizations l10n) async {
    final owed = customer.owedSantim;
    final extra = l10n.moneyAmount(Money.format(_parts.total - (owed > 0 ? owed : 0)));
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(
              owed > 0
                  ? l10n.collectAhead(extra, customer.name, l10n.moneyAmount(Money.format(owed)))
                  : l10n.collectAllAhead(extra, customer.name),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
              FilledButton(
                key: const ValueKey('collect-ahead-ok'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.collectSave(l10n.moneyAmount(Money.format(_parts.total)))),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // As sync brings it, also while the amount is typed.
    final customer = ref.watch(customerProvider(widget.customer.id)).value ?? widget.customer;
    final locations = ref.watch(collectLocationsProvider);
    final chosen = ref.watch(collectLocationProvider);
    if (locations == null || locations.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.moneyReceived)),
        body: Center(
          child: locations == null
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.collectNoLocation, textAlign: TextAlign.center),
                ),
        ),
      );
    }
    final location = locations.where((l) => l.id == chosen).firstOrNull ?? locations.first;
    final noCode = location.code.isEmpty;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.moneyReceived)),
        bottomNavigationBar: ListenableBuilder(
          listenable: _parts,
          builder: (context, _) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (noCode ? l10n.collectNoCode(location.name) : _error ?? _parts.problem(l10n) case final text?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        text,
                        key: const ValueKey('collect-problem'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
                      ),
                    ),
                  SaveButton(
                    key: const ValueKey('collect-save'),
                    busy: _busy,
                    onPressed: !noCode && _parts.total > 0 && _parts.covered ? () => _record(customer, location) : null,
                    label: l10n.collectSave(l10n.moneyAmount(Money.format(_parts.total))),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(customer.name, style: theme.textTheme.titleLarge),
            Text(
              owedText(customer.owedSantim, l10n),
              key: const ValueKey('collect-owed'),
              style: owedStyle(theme.textTheme.titleMedium, customer.owedSantim, theme),
            ),
            const SizedBox(height: 16),
            if (locations.length > 1) ...[
              DropdownButtonFormField<String>(
                key: const ValueKey('collect-location'),
                initialValue: location.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.stockLocationLabel),
                items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name, overflow: TextOverflow.ellipsis))],
                onChanged: _busy ? null : (v) => v == null ? null : ref.read(collectLocationProvider.notifier).choose(v),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('collect-amount'),
              controller: _amount,
              autofocus: widget.customer.owedSantim <= 0,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: moneyInput,
              style: theme.textTheme.headlineSmall,
              // The first tap selects the debt, to type over it.
              onTap: () {
                if (!_touched) _amount.selection = TextSelection(baseOffset: 0, extentOffset: _amount.text.length);
                _touched = true;
              },
              onChanged: (_) => setState(() => _parts.total = _total ?? 0),
              decoration: InputDecoration(
                labelText: l10n.collectAmount,
                errorText: _amount.text.trim().isNotEmpty && _total == null ? l10n.priceInvalid : null,
              ),
            ),
            const SizedBox(height: 16),
            PaymentPartsEditor(_parts, busy: _busy),
          ],
        ),
      ),
    );
  }
}
