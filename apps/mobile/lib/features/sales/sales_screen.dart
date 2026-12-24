import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../../app/session/sync_providers.dart';
import 'sale_screen.dart';
import 'sales_providers.dart';

/// This phone's sales a list shows.
typedef LocalSalesQuery = ({String locationId, DateTime? from, DateTime? to, String number, String? actorId});

final localSalesProvider = StreamProvider.autoDispose.family<List<SaleSummary>, LocalSalesQuery>(
  (ref, q) => ref
      .read(salesStoreProvider)
      .watchSales(ref.watch(selectedBusinessProvider)!.id, q.locationId, actorId: q.actorId, from: q.from, to: q.to, number: q.number),
);

/// Sales at a location (slice 5 spec §3.5): this phone's at once, those not
/// sent yet included, and the server's a page at a time when connected.
class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  final _search = TextEditingController();

  /// Midnight of the day shown; null for all days.
  DateTime? _day;

  final List<SaleSummary> _server = [];
  String? _next;
  bool _loading = false;
  Object? _error;
  Timer? _debounce;

  /// The location and filter the server's pages are for. An answer to an
  /// earlier question is dropped.
  Object? _asked;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  DateTime? get _dayEnd => _day == null ? null : DateTime(_day!.year, _day!.month, _day!.day + 1);

  /// The typed part of a number, as numbers are written.
  String get _number => _search.text.trim().toUpperCase();

  /// Whether a number can look like that; the server refuses the others.
  bool get _possible => RegExp(r'^[A-Z0-9-]{0,30}$').hasMatch(_number);

  /// Reads the first page again when the location or filter changed.
  void _ask(String locationId, {bool again = false}) {
    final key = (locationId, _day, _number);
    if (key == _asked && !again) return;
    final sameQuestion = key == _asked;
    _asked = key;
    _debounce?.cancel();
    if (!sameQuestion) {
      _server.clear();
      _next = null;
    }
    _error = null;
    _loading = _possible;
    if (!_possible) return;
    // Typing a number asks once it pauses.
    _debounce = Timer(_number.isEmpty || again ? Duration.zero : const Duration(milliseconds: 400), () => _load(locationId, first: true));
  }

  Future<void> _load(String locationId, {bool first = false}) async {
    final key = _asked;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final page = await ref
          .read(apiClientProvider)
          .sales(
            ref.read(selectedBusinessProvider)!.id,
            locationId: locationId,
            from: _day,
            to: _dayEnd,
            number: _number.isEmpty ? null : _number,
            before: first ? null : _next,
          );
      if (!mounted || key != _asked) return;
      setState(() {
        if (first) _server.clear();
        _server.addAll(page.sales);
        _next = page.next;
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted || key != _asked) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _chooseDay() async {
    final today = DateTime.now();
    final dates = ref.read(appSettingsProvider).dateDisplay;
    // A list, not a calendar: the platform's calendar has no Ethiopian months.
    final day = await showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView.builder(
          itemCount: 120,
          itemBuilder: (context, i) {
            final d = DateTime(today.year, today.month, today.day - i);
            return ListTile(
              key: ValueKey('sales-day-$i'),
              title: Text(dates.format(d)),
              selected: d == _day,
              onTap: () => Navigator.of(context).pop(d),
            );
          },
        ),
      ),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(knownAccessProvider);
    final locations = ref.watch(salesLocationsProvider);
    final chosen = ref.watch(salesLocationProvider);
    if (access == null || locations == null || locations.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.homeSales)),
        body: Center(
          child: locations != null && locations.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.sellNoLocation, textAlign: TextAlign.center),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final location = locations.where((l) => l.id == chosen).firstOrNull ?? locations.first;
    _ask(location.id);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
    final here = ref.watch(
      localSalesProvider((
        locationId: location.id,
        from: _day,
        to: _dayEnd,
        number: _number,
        actorId: access.seesAllSales(location.id) ? null : userId,
      )),
    );
    final sales = mergeSales(here.value ?? const [], _server, more: _next != null);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeSales)),
      body: Column(
        children: [
          if (locations.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                key: const ValueKey('sales-location'),
                initialValue: location.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.stockLocationLabel),
                items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) {
                  if (v != null) ref.read(salesLocationProvider.notifier).choose(v);
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const ValueKey('sales-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.salesSearchHint,
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.clear), tooltip: l10n.searchClear, onPressed: () => setState(_search.clear)),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (key, label, selected, onTap) in [
                  ('sales-all-days', l10n.salesAllDays, _day == null, () => setState(() => _day = null)),
                  ('sales-today', l10n.salesToday, _day == today, () => setState(() => _day = today)),
                  (
                    'sales-choose-day',
                    _day == null || _day == today ? l10n.salesChooseDay : dates.format(_day!),
                    _day != null && _day != today,
                    _chooseDay,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(key: ValueKey(key), label: Text(label), selected: selected, onSelected: (_) => onTap()),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                unawaited(ref.read(syncServiceProvider).syncNow());
                await _load(location.id, first: true);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (sales.isEmpty && !_loading && !here.isLoading)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.salesNone, textAlign: TextAlign.center),
                    ),
                  for (final s in sales)
                    Card(
                      child: ListTile(
                        key: ValueKey('sale-${s.id}'),
                        title: Text(s.number, style: theme.textTheme.titleMedium),
                        subtitle: Text(
                          [
                            [
                              if (_day == null) dates.format(s.occurredAt),
                              dates.time(s.occurredAt),
                              if (access.seesAllSales(location.id)) ?s.actorName,
                            ].join(' · '),
                            if (s.customerName != null)
                              [s.customerName!, if (s.creditSantim > 0) l10n.saleOnCredit(l10n.moneyAmount(Money.format(s.creditSantim)))].join(' · '),
                            ?saleStatusText(s.status, l10n),
                            if (s.returnedSantim > 0) l10n.saleReturned(l10n.moneyAmount(Money.format(s.returnedSantim))),
                          ].join('\n'),
                        ),
                        trailing: Text(
                          Money.format(s.totalSantim),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SaleScreen(saleId: s.id))),
                      ),
                    ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error case final e?) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        e is NetworkException ? l10n.salesOffline : errorText(e, l10n),
                        key: const ValueKey('sales-error'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => _load(location.id, first: _server.isEmpty),
                        child: Text(l10n.retryAction),
                      ),
                    ),
                  ] else if (_next != null)
                    Center(
                      child: TextButton(
                        key: const ValueKey('sales-more'),
                        onPressed: () => _load(location.id),
                        child: Text(l10n.salesMore),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What to say of a sale or return the server hasn't recorded; null when it has.
String? saleStatusText(SaleStatus status, AppLocalizations l10n) => switch (status) {
  SaleStatus.pending => l10n.saleWaiting,
  SaleStatus.quarantined => l10n.saleHeld,
  SaleStatus.recorded => null,
};
