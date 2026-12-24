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
import '../sales/sale_dialogs.dart';
import '../stock/stock_providers.dart' show reasonLabel;
import 'customer_providers.dart';
import 'customers_screen.dart' show owedStyle;
import 'location_field.dart';

/// What [customer] owed before Vexon ([opening]), or a correction of their
/// debt: more or less, and why (slice 6 spec §3.5).
class DebtScreen extends ConsumerStatefulWidget {
  const DebtScreen({super.key, required this.customer, required this.opening});

  final Customer customer;
  final bool opening;

  @override
  ConsumerState<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends ConsumerState<DebtScreen> {
  /// Made once: saving twice is one entry.
  final String _id = const Uuid().v7();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late bool _more = widget.opening;
  String? _reason;
  bool _tried = false;
  bool _busy = false;
  String? _error;

  int? get _typed => switch (parseAmount(_amount.text)) {
    final santim? when santim > 0 => santim,
    _ => null,
  };

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Why the amount can't be saved; null when it can.
  String? _amountProblem(Customer customer, AppLocalizations l10n) {
    final typed = _typed;
    if (typed == null) return l10n.priceInvalid;
    // Nobody fails to pay more than they owe.
    if (_reason == 'wont_be_paid' && typed > customer.owedSantim) return l10n.returnOffDebtMost(l10n.moneyAmount(Money.format(customer.owedSantim)));
    return null;
  }

  Future<void> _save(Customer customer, Location location) async {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.read(accountsProvider);
    final business = ref.read(selectedBusinessProvider);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    setState(() => _tried = true);
    if (_busy || business == null || accounts.activeUserId == null || _amountProblem(customer, l10n) != null) return;
    if (!widget.opening && (_reason == null || (_reason == 'other' && note == null))) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = ref.read(syncServiceProvider);
    try {
      await sync.ready;
      await sync.customers.correct(
        business.id,
        id: _id,
        actorId: accounts.activeUserId!,
        actorName: accounts.active?.user.name,
        customer: customer,
        location: location,
        reason: widget.opening ? null : _reason,
        amountSantim: _more ? _typed! : -_typed!,
        note: note,
        occurredAt: DateTime.now(),
      );
    } on Object catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'customers'));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.debtNotSaved;
      });
      return;
    }
    unawaited(sync.syncNow());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = widget.opening ? l10n.debtOpeningAction : l10n.debtCorrectAction;
    // As sync brings it, also while the amount is typed.
    final customer = ref.watch(customerProvider(widget.customer.id)).value ?? widget.customer;
    final locations = ref.watch(manageLocationsProvider);
    if (locations == null || locations.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: locations == null ? const CircularProgressIndicator() : Text(l10n.errorPermissionDenied, textAlign: TextAlign.center)),
      );
    }
    final chosen = ref.watch(manageLocationProvider);
    final location = locations.where((l) => l.id == chosen).firstOrNull ?? locations.first;
    final typed = _typed;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(customer.name, style: theme.textTheme.titleLarge),
            Text(owedText(customer.owedSantim, l10n), style: owedStyle(theme.textTheme.titleMedium, customer.owedSantim, theme)),
            const SizedBox(height: 16),
            if (widget.opening) ...[Text(l10n.debtOpeningHelp), const SizedBox(height: 16)],
            LocationField(
              fieldKey: const ValueKey('debt-location'),
              locations: locations,
              location: location,
              onChanged: _busy ? null : ref.read(manageLocationProvider.notifier).choose,
            ),
            if (!widget.opening) ...[
              Wrap(
                spacing: 8,
                children: [
                  for (final more in [false, true])
                    ChoiceChip(
                      key: ValueKey(more ? 'debt-more' : 'debt-less'),
                      label: Text(more ? l10n.debtMore : l10n.debtLess),
                      selected: _more == more,
                      onSelected: (_) => setState(() {
                        _more = more;
                        if (more && _reason == 'wont_be_paid') _reason = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('debt-amount'),
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: moneyInput,
              style: theme.textTheme.headlineSmall,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.discountAmount,
                errorMaxLines: 3,
                errorText: _tried ? _amountProblem(customer, l10n) : null,
              ),
            ),
            if (typed != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.payAfter(owedText(customer.owedSantim + (_more ? typed : -typed), l10n)),
                key: const ValueKey('debt-after'),
                style: theme.textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: 16),
            if (!widget.opening) ...[
              Text(l10n.stockReasonLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (reason, label) in [
                    if (!_more && customer.owedSantim > 0) ('wont_be_paid', l10n.customerEntryWontBePaid),
                    ('mistake', l10n.debtMistake),
                    ('other', reasonLabel('other', l10n)),
                  ])
                    ChoiceChip(
                      key: ValueKey('debt-$reason'),
                      label: Text(label),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
              if (_tried && _reason == null)
                Text(l10n.stockReasonRequired, key: const ValueKey('debt-reason-error'), style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('debt-note'),
              controller: _note,
              maxLength: 500,
              maxLines: null,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _reason == 'other' ? l10n.conflictNote : l10n.stockNoteLabel,
                counterText: '',
                errorText: _tried && _reason == 'other' && _note.text.trim().isEmpty ? l10n.stockNoteRequired : null,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            SaveButton(key: const ValueKey('debt-save'), busy: _busy, onPressed: () => _save(customer, location), label: l10n.saveAction),
          ],
        ),
      ),
    );
  }
}
