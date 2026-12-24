import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/stock/stock.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import 'count_screen.dart';
import 'opening_stock_screen.dart';
import 'product_stock_screen.dart';
import 'stock_providers.dart';
import 'stock_widgets.dart';

/// Stock at the chosen location (slice 4 spec §3, §8): balances, search, and
/// filters below zero / low / all; opening stock and counts from here.
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key, this.filter = StockFilter.all});

  final StockFilter filter;

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> with StockPaging {
  final _search = TextEditingController();
  late StockFilter _filter = widget.filter;
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _push(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(knownAccessProvider);
    final locations = ref.watch(stockLocationsProvider);
    final chosen = ref.watch(stockLocationProvider);
    // The choice comes from access alone; the list knows which locations are active.
    final locationId = locations.isEmpty || locations.any((l) => l.id == chosen) ? chosen : locations.first.id;
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived) c,
    ];

    if (access == null || locationId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.stockTitle)),
        body: Center(
          child: access == null && ref.watch(accessProvider).isLoading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.stockNoLocation, textAlign: TextAlign.center),
                ),
        ),
      );
    }
    final canAdjust = access.canAdjustStock(locationId);
    final canCount = access.canCountStock(locationId);
    final lines = pagedLines(locationId: locationId, text: _search.text, categoryId: _categoryId, filter: _filter);
    final pulledAt = ref.watch(stockPulledAtProvider(ref.watch(selectedBusinessProvider)!.id));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stockTitle)),
      bottomNavigationBar: canAdjust || canCount
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    if (canAdjust)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('stock-opening'),
                          icon: const Icon(Icons.playlist_add),
                          label: Text(l10n.stockOpeningAction),
                          onPressed: () => _push(OpeningStockScreen(locationId: locationId)),
                        ),
                      ),
                    if (canAdjust && canCount) const SizedBox(width: 12),
                    if (canCount)
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('stock-count'),
                          icon: const Icon(Icons.fact_check_outlined),
                          label: Text(l10n.stockCountAction),
                          onPressed: () => startCount(context, ref, locationId),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          if (locations.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                key: const ValueKey('stock-location'),
                initialValue: locationId,
                decoration: InputDecoration(labelText: l10n.stockLocationLabel),
                items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name))],
                onChanged: (v) {
                  if (v != null) ref.read(stockLocationProvider.notifier).choose(v);
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const ValueKey('stock-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.productsSearchHint,
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: l10n.searchClear,
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (f, label) in [
                  (StockFilter.all, l10n.stockFilterAll),
                  (StockFilter.negative, l10n.stockBelowZero),
                  (StockFilter.low, l10n.stockLow),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      key: ValueKey('stock-filter-${f.name}'),
                      label: Text(label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(c.name),
                      selected: _categoryId == c.id,
                      onSelected: (on) => setState(() => _categoryId = on ? c.id : null),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                pulledAt == null ? l10n.stockNeverSynced : l10n.stockUpdatedAt(_ago(pulledAt, l10n)),
                key: const ValueKey('stock-freshness'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: lines,
              onRetry: () => ref.invalidate(stockLinesProvider),
              data: (list) => list.isEmpty
                  ? Center(child: Text(_search.text.isEmpty && _filter == StockFilter.all ? l10n.productsEmpty : l10n.productsNoMatch))
                  : RefreshIndicator(
                      onRefresh: () => ref.read(syncServiceProvider).syncNow(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          showingLine(i, list.length);
                          final line = list[i];
                          final split = splitQuantity(line.quantityMilli, line.product, l10n);
                          final flag = stockFlag(line, l10n);
                          return Card(
                            child: ListTile(
                              key: ValueKey('stock-${line.product.id}'),
                              title: Text(line.product.name, style: theme.textTheme.titleMedium),
                              subtitle: split == null && flag == null ? null : Text([?flag, ?split].join(' · ')),
                              trailing: StockQuantity(line),
                              onTap: () => _push(ProductStockScreen(productId: line.product.id, locationId: locationId)),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "5 min ago", "2 h ago", or the date.
String _ago(DateTime at, AppLocalizations l10n) {
  final minutes = DateTime.now().difference(at).inMinutes;
  if (minutes < 1) return l10n.stockJustNow;
  if (minutes < 60) return l10n.stockMinutesAgo(minutes);
  if (minutes < 24 * 60) return l10n.stockHoursAgo(minutes ~/ 60);
  return l10n.stockDaysAgo(minutes ~/ (24 * 60));
}
