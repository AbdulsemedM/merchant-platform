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
import '../sales/sale_screen.dart';
import '../sales/sales_screen.dart' show saleStatusText;
import '../stock/stock_widgets.dart';
import 'collect_screen.dart';
import 'customer_form_screen.dart';
import 'customer_payment_screen.dart';
import 'customer_providers.dart';
import 'customers_screen.dart' show owedStyle;
import 'debt_screen.dart';
import 'statement.dart' show entryAmount;
import 'statement_screen.dart';

/// A customer (slice 6 spec §3.3): what they owe, **Money received**, and
/// their history: this phone's entries not sent or not yet in the balance on
/// top, then the server's, read online a page at a time.
class CustomerScreen extends ConsumerStatefulWidget {
  const CustomerScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends ConsumerState<CustomerScreen> {
  final List<CustomerEntry> _history = [];
  String? _next;
  bool _loading = false;
  bool _done = false;
  Object? _error;

  /// Raised when the first page is read again: a page asked for before is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<CustomerHistoryPage> _page({String? before}) async {
    final business = ref.read(selectedBusinessProvider)!.id;
    final customer = await ref.read(customerStoreProvider).one(business, widget.customerId);
    // The server doesn't know a customer who hasn't been sent.
    if (customer != null && !customer.isSent) return (entries: const <CustomerEntry>[], startSantim: 0, next: null);
    return ref.read(apiClientProvider).customerEntries(business, widget.customerId, before: before);
  }

  Future<void> _load() async {
    if (_loading || _done) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _page(before: _next);
      if (!mounted || generation != _generation) return;
      setState(() {
        _history.addAll(page.entries);
        _next = page.next;
        _done = page.next == null;
      });
    } on Object catch (e) {
      if (mounted && generation == _generation) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Reads the first page again, keeping what is shown until it arrives.
  /// [quiet]: a failure changes nothing on the screen.
  Future<void> _reload({bool quiet = false}) async {
    try {
      final page = await _page();
      if (!mounted) return;
      setState(() {
        _generation++;
        _history
          ..clear()
          ..addAll(page.entries);
        _next = page.next;
        _done = page.next == null;
        _error = null;
      });
    } on Object catch (e) {
      if (mounted && !quiet) setState(() => _error = e);
    }
  }

  /// The receipt of a payment in the history.
  Future<void> _openPayment(Customer customer, CustomerEntry entry) async {
    final navigator = Navigator.of(context);
    final payment = entry.balanceSantim == null
        ? await ref.read(customerStoreProvider).payment(entry.id)
        : CustomerPayment(
            id: entry.id,
            customerId: customer.id,
            customerName: customer.name,
            locationId: entry.locationId,
            number: entry.number ?? '',
            totalSantim: entry.totalSantim ?? entry.amountSantim.abs(),
            payments: entry.payments,
            owedAfterSantim: entry.balanceSantim!,
            actorName: entry.actorName,
            cancelled: entry.cancelled,
            occurredAt: entry.occurredAt,
          );
    if (payment == null) return;
    final cancelled = await navigator.push(MaterialPageRoute<bool>(builder: (_) => CustomerPaymentScreen(payment: payment)));
    if (cancelled ?? false) await _reload(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loaded = ref.watch(customerProvider(widget.customerId));
    final waiting = ref.watch(customerWaitingProvider(widget.customerId)).value ?? const <CustomerEntry>[];
    // An entry leaves this phone's list once the server's balance includes
    // it: the server's history has it now.
    ref.listen(customerWaitingProvider(widget.customerId), (previous, next) {
      final now = {for (final e in next.value ?? const <CustomerEntry>[]) e.id};
      if ((previous?.value ?? const <CustomerEntry>[]).any((e) => !now.contains(e.id))) unawaited(_reload(quiet: true));
    });
    final access = ref.watch(knownAccessProvider);
    final customer = loaded.value;
    if (customer == null || access == null || !access.canSeeCustomers) {
      // Gone from the phone, or from what this person may see (§5).
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: loaded.isLoading ? const CircularProgressIndicator() : Text(l10n.customersNoMatch)),
      );
    }
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final pulledAt = ref.watch(customersPulledAtProvider(ref.watch(selectedBusinessProvider)!.id));
    // An entry in both lists shows once: as the server's when it held it and
    // the owner has accepted it since, else as this phone's, which isn't in the balance yet.
    final recorded = {for (final e in _history) e.id};
    final mine = [
      for (final e in waiting)
        if (e.status != SaleStatus.quarantined || !recorded.contains(e.id)) e,
    ];
    final mineIds = {for (final e in mine) e.id};
    final history = [
      for (final e in _history)
        if (!mineIds.contains(e.id)) e,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          if (access.canManageCustomers)
            IconButton(
              key: const ValueKey('customer-edit'),
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.customerEdit,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomerFormScreen(customer: customer))),
            ),
          if (ref.watch(manageLocationsProvider)?.isNotEmpty ?? false)
            PopupMenuButton<bool>(
              key: const ValueKey('customer-menu'),
              onSelected: (opening) => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => DebtScreen(customer: customer, opening: opening))),
              itemBuilder: (_) => [
                // Once per customer; the server refuses a second one this phone doesn't know of.
                if (![...waiting, ..._history].any((e) => e.kind == 'opening'))
                  PopupMenuItem(key: const ValueKey('customer-opening'), value: true, child: Text(l10n.debtOpeningAction)),
                PopupMenuItem(key: const ValueKey('customer-correct'), value: false, child: Text(l10n.debtCorrectAction)),
              ],
            ),
        ],
      ),
      floatingActionButton: access.canCollect()
          ? FloatingActionButton.extended(
              key: const ValueKey('customer-collect'),
              icon: const Icon(Icons.payments_outlined),
              label: Text(l10n.moneyReceived),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CollectScreen(customer: customer))),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      owedText(customer.owedSantim, l10n),
                      key: const ValueKey('customer-owed'),
                      style: owedStyle(theme.textTheme.headlineSmall, customer.owedSantim, theme),
                    ),
                    const SizedBox(height: 4),
                    if (customer.lastPaidAt case final at?)
                      Text(l10n.customerLastPaid(dates.format(at)), key: const ValueKey('customer-last-paid')),
                    if (customer.creditLimitSantim case final limit?) Text(l10n.customerLimitIs(l10n.moneyAmount(Money.format(limit)))),
                    if (customer.phone case final phone?) SelectableText(phone),
                    if (customer.note case final note?) Text(note),
                    if (customer.archived) Text(l10n.productsShowArchived),
                    Text(
                      pulledAt == null ? l10n.stockNeverSynced : l10n.stockUpdatedAt(agoText(pulledAt, l10n)),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text(l10n.stockHistoryTitle, style: theme.textTheme.titleMedium)),
                // The server has nothing on a customer who hasn't been sent.
                if (customer.isSent)
                  Flexible(
                    child: TextButton.icon(
                      key: const ValueKey('customer-statement'),
                      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                      icon: const Icon(Icons.description_outlined),
                      label: Text(l10n.statementTitle),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StatementScreen(customer: customer))),
                    ),
                  ),
              ],
            ),
            for (final (i, after) in owedAfter(customer.owedSantim, mine).indexed)
              _EntryTile(entry: mine[i], owedSantim: after, onOpen: () => _openPayment(customer, mine[i])),
            for (final e in history) _EntryTile(entry: e, owedSantim: e.balanceSantim, onOpen: () => _openPayment(customer, e)),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Text(
                      _error is NetworkException ? l10n.customerHistoryOffline : errorText(_error!, l10n),
                      key: const ValueKey('customer-history-error'),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(key: const ValueKey('customer-history-retry'), onPressed: _load, child: Text(l10n.retryAction)),
                  ],
                ),
              )
            else if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!_done)
              TextButton(key: const ValueKey('customer-history-more'), onPressed: _load, child: Text(l10n.stockHistoryMore))
            else if (mine.isEmpty && history.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l10n.customerHistoryEmpty)),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends ConsumerWidget {
  const _EntryTile({required this.entry, required this.owedSantim, required this.onOpen});

  final CustomerEntry entry;

  /// What they owed after it; null for one that doesn't count.
  final int? owedSantim;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final e = entry;
    final more = e.amountSantim > 0;
    final status = saleStatusText(e.status, l10n);
    final amount = entryAmount(e, l10n);
    return ListTile(
      key: ValueKey('entry-${e.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        e.status != SaleStatus.recorded
            ? Icons.schedule
            : switch (e.kind) {
                'sale' => Icons.shopping_bag_outlined,
                'return' => Icons.assignment_return_outlined,
                'payment' => Icons.payments_outlined,
                'payment_cancelled' => Icons.money_off,
                _ => Icons.edit_note,
              },
        color: more ? theme.colorScheme.error : theme.colorScheme.primary,
      ),
      title: Text(
        entryLabel(e, l10n),
        style: e.cancelled ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Text(
        [
          '${dates.format(e.occurredAt)} ${dates.time(e.occurredAt)}',
          if (status != null) status else ?e.actorName,
          if (e.cancelled) l10n.customerPaymentCancelled,
          ?e.note,
        ].join(' · '),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 150),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(amount, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (owedSantim != null)
              Text(
                owedText(owedSantim!, l10n),
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      onTap: switch (e.kind) {
        'payment' => onOpen,
        'sale' => () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SaleScreen(saleId: e.id))),
        _ => null,
      },
    );
  }
}
