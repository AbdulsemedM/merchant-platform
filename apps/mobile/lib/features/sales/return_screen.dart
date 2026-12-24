import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/catalog/catalog.dart';
import '../../core/customers/customers.dart';
import '../../core/sales/sale_math.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import '../customers/customer_providers.dart';
import '../stock/stock_widgets.dart';
import 'sale_dialogs.dart';
import 'sales_providers.dart';

/// Goods given back from a sale, and the money for them (slice 5 spec §3.5,
/// §4.6): lines and quantities, whether they go back to stock, how the money
/// goes back, and why. Returning everything cancels a sale made by mistake.
/// From a customer, it's first taken off what they owe (slice 6 spec §3.4).
class ReturnScreen extends ConsumerStatefulWidget {
  const ReturnScreen({super.key, required this.sale, required this.location});

  final Sale sale;
  final Location location;

  @override
  ConsumerState<ReturnScreen> createState() => _ReturnScreenState();
}

class _LineDraft {
  final String id = const Uuid().v7();
  final quantity = TextEditingController();
  bool restock = true;
  String? error;
}

class _ReturnScreenState extends ConsumerState<ReturnScreen> {
  /// Made once: saving twice records one return.
  final String _id = const Uuid().v7();
  final String _paymentId = const Uuid().v7();
  late final Map<String, _LineDraft> _drafts = {
    for (final l in widget.sale.lines)
      if (_leftOf(l) > 0) l.id: _LineDraft(),
  };
  final _reason = TextEditingController();
  final _reference = TextEditingController();
  final _offDebt = TextEditingController();

  /// Whether the person chose how much is taken off the debt.
  bool _offDebtTyped = false;
  late String _method = widget.sale.payments.firstOrNull?.method ?? 'cash';
  String? _reasonError;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final d in _drafts.values) {
      d.quantity.dispose();
    }
    _reason.dispose();
    _reference.dispose();
    _offDebt.dispose();
    super.dispose();
  }

  int _leftOf(SaleLine l) => l.quantityMilli - widget.sale.returnedOf(l.id).quantityMilli;

  String _amountOf(int milli, SaleLine l, AppLocalizations l10n) => '${Quantity.format(milli)} ${unitLabel(l.unit, l10n)}';

  /// What is wrong with the quantity typed for [l], or null.
  String? _wrong(SaleLine l, AppLocalizations l10n) {
    final text = _drafts[l.id]!.quantity.text.trim();
    if (text.isEmpty) return null;
    final milli = Quantity.parse(text);
    if (milli != null && milli > _leftOf(l)) return l10n.returnTooMuch(_amountOf(_leftOf(l), l, l10n));
    return quantityError(text, l.unit, l10n, allowZero: true);
  }

  /// The lines with a right quantity above zero.
  List<(SaleLine, int)> _chosen(AppLocalizations l10n) => [
    for (final l in widget.sale.lines)
      if (_drafts[l.id] case final d? when _wrong(l, l10n) == null)
        if (Quantity.parse(d.quantity.text) case final milli? when milli > 0) (l, milli),
  ];

  int _total(List<(SaleLine, int)> chosen) =>
      chosen.fold(0, (sum, c) => sum + returnAmounts(c.$1.sold, widget.sale.returnedOf(c.$1.id), c.$2).totalSantim);

  /// What the customer owes: as this phone knows it, else what is left of the
  /// sale's own credit, for someone who may not see customers.
  int _owed(Customer? customer) {
    final owed = customer?.owedSantim ?? widget.sale.creditSantim - widget.sale.creditedSantim;
    return owed > 0 ? owed : 0;
  }

  /// How much of [total] is taken off the debt; null when what is typed can't be.
  int? _creditOf(int total, Customer? customer) {
    if (widget.sale.customerId == null) return 0;
    if (!_offDebtTyped) return math.min(total, _owed(customer));
    final typed = _offDebt.text.trim().isEmpty ? 0 : parseAmount(_offDebt.text);
    return typed == null || typed > total ? null : typed;
  }

  void _set(SaleLine l, int milli) => setState(() {
    _drafts[l.id]!.quantity.text = milli <= 0 ? '' : Quantity.format(milli).replaceAll(',', '');
    _error = null;
  });

  void _all() {
    for (final l in widget.sale.lines) {
      if (_drafts.containsKey(l.id)) _set(l, _leftOf(l));
    }
  }

  Future<void> _save(Customer? customer) async {
    final l10n = AppLocalizations.of(context);
    final chosen = _chosen(l10n);
    final reason = _reason.text.trim();
    final wrong = widget.sale.lines.any((l) => _drafts.containsKey(l.id) && _wrong(l, l10n) != null);
    setState(() {
      _reasonError = reason.isEmpty ? l10n.returnReasonRequired : null;
      _error = !wrong && chosen.isEmpty ? l10n.returnNothing : null;
    });
    final total = _total(chosen);
    final credit = _creditOf(total, customer);
    if (_busy || wrong || chosen.isEmpty || reason.isEmpty || credit == null) return;
    final business = ref.read(selectedBusinessProvider);
    final accounts = ref.read(accountsProvider);
    final access = ref.read(knownAccessProvider);
    if (business == null || accounts.activeUserId == null || access == null) return;
    setState(() => _busy = true);
    final sync = ref.read(syncServiceProvider);
    try {
      await sync.ready;
      await sync.sales.giveBack(
        business.id,
        id: _id,
        actorId: accounts.activeUserId!,
        actorName: accounts.active?.user.name,
        sale: widget.sale,
        location: widget.location,
        deviceCode: access.deviceCode,
        lines: [
          for (final (l, milli) in chosen) (id: _drafts[l.id]!.id, line: l, quantityMilli: milli, restock: _drafts[l.id]!.restock),
        ],
        reason: reason,
        payments: [
          if (total > credit)
            Payment(
              id: _paymentId,
              method: _method,
              amountSantim: total - credit,
              reference: _method == 'cash' || _reference.text.trim().isEmpty ? null : _reference.text.trim(),
            ),
        ],
        creditSantim: credit,
        occurredAt: DateTime.now(),
      );
    } on Object catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'sales'));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.returnNotSaved;
      });
      return;
    }
    unawaited(sync.syncNow());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.returnSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = _total(_chosen(l10n));
    final customerId = widget.sale.customerId;
    final seesCustomers = ref.watch(knownAccessProvider)?.canSeeCustomers ?? false;
    final customer = customerId == null || !seesCustomers ? null : ref.watch(customerProvider(customerId)).value;
    final credit = _creditOf(total, customer);
    // What the person didn't choose follows the lines.
    if (!_offDebtTyped) {
      final text = credit! == 0 ? '' : Money.format(credit).replaceAll(',', '');
      if (_offDebt.text != text) _offDebt.text = text;
    }
    final money = total - (credit ?? 0);

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.returnAction)),
        bottomNavigationBar: Material(
          color: Colors.white,
          elevation: 8,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(l10n.returnGiveBack, style: theme.textTheme.titleMedium),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            l10n.moneyAmount(Money.format(money)),
                            key: const ValueKey('return-total'),
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error case final e?)
                    Text(
                      e,
                      key: const ValueKey('return-error'),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  const SizedBox(height: 8),
                  SaveButton(key: const ValueKey('return-save'), busy: _busy, onPressed: () => _save(customer), label: l10n.returnAction),
                ],
              ),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('return-all'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _all,
                child: Text(l10n.returnAll),
              ),
            ),
            for (final l in widget.sale.lines) _line(l, l10n, theme),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('return-reason'),
              controller: _reason,
              maxLength: 200,
              onChanged: (_) {
                if (_reasonError != null) setState(() => _reasonError = null);
              },
              decoration: InputDecoration(labelText: l10n.returnReason, errorText: _reasonError, counterText: ''),
            ),
            const SizedBox(height: 16),
            if (customerId != null) ...[
              Text(widget.sale.customerName ?? '', style: theme.textTheme.titleMedium),
              if (customer != null) Text(owedText(customer.owedSantim, l10n), key: const ValueKey('return-owed')),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('return-off-debt'),
                controller: _offDebt,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: moneyInput,
                onChanged: (_) => setState(() => _offDebtTyped = true),
                decoration: InputDecoration(
                  labelText: l10n.returnOffDebt,
                  errorText: credit == null ? l10n.returnOffDebtMost(l10n.moneyAmount(Money.format(total))) : null,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (customerId == null || money > 0) ...[
              Text(l10n.returnGiveBack, style: theme.textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in paymentMethods)
                    ChoiceChip(
                      key: ValueKey('return-pay-$m'),
                      label: Text(paymentLabel(m, l10n)),
                      selected: _method == m,
                      onSelected: (_) => setState(() => _method = m),
                    ),
                ],
              ),
              if (_method != 'cash') ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('return-reference'),
                  controller: _reference,
                  maxLength: 100,
                  decoration: InputDecoration(labelText: l10n.payReference, counterText: ''),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(SaleLine l, AppLocalizations l10n, ThemeData theme) {
    final d = _drafts[l.id];
    final left = _leftOf(l);
    final now = d == null ? 0 : Quantity.parse(d.quantity.text) ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.productName, style: theme.textTheme.titleMedium),
            Text(d == null ? l10n.returnNoneLeft : l10n.returnLeft(_amountOf(left, l, l10n)), style: theme.textTheme.bodyMedium),
            if (d != null) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton.filledTonal(
                    key: ValueKey('return-less-${l.id}'),
                    icon: const Icon(Icons.remove),
                    tooltip: l10n.cartLess,
                    onPressed: now <= 0 ? null : () => _set(l, now - baseFactor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: ValueKey('return-quantity-${l.id}'),
                      controller: d.quantity,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: quantityInput,
                      onChanged: (_) => setState(() => _error = null),
                      decoration: InputDecoration(
                        labelText: l10n.stockQuantityLabel,
                        suffixText: unitLabel(l.unit, l10n),
                        errorText: _wrong(l, l10n),
                        errorMaxLines: 3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: ValueKey('return-more-${l.id}'),
                    icon: const Icon(Icons.add),
                    tooltip: l10n.cartMore,
                    // The last step takes what is left, half a unit for example.
                    onPressed: now >= left ? null : () => _set(l, now + baseFactor > left ? left : now + baseFactor),
                  ),
                ],
              ),
              if (now > 0)
                SwitchListTile(
                  key: ValueKey('return-restock-${l.id}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.returnRestock),
                  value: d.restock,
                  onChanged: (v) => setState(() => d.restock = v),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
