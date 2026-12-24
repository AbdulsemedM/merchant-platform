import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/sync/stock_writes.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import 'stock_providers.dart';
import 'stock_widgets.dart';

/// Balances older than this may miss other phones' sales (spec §3.3 step 4).
const countFreshness = Duration(minutes: 15);

/// Opens a count at [locationId], warning first when this phone is offline
/// or hasn't pulled balances for [countFreshness] (spec §3.3, §9).
Future<void> startCount(BuildContext context, WidgetRef ref, String locationId) async {
  final l10n = AppLocalizations.of(context);
  final pulledAt = ref.read(stockPulledAtProvider(ref.read(selectedBusinessProvider)!.id));
  final offline = ref.read(syncStatusProvider).isOnline == false;
  final age = pulledAt == null ? null : DateTime.now().difference(pulledAt);
  if (offline || age == null || age > countFreshness) {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(age == null ? l10n.stockCountNeverSynced : l10n.stockCountStale(age.inMinutes)),
        actions: [
          TextButton(
            key: const ValueKey('count-anyway'),
            onPressed: () => Navigator.of(context).pop('count'),
            child: Text(l10n.stockCountAnyway),
          ),
          FilledButton(
            key: const ValueKey('count-sync'),
            onPressed: () => Navigator.of(context).pop('sync'),
            child: Text(l10n.syncNowAction),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == 'sync') {
      await ref.read(syncServiceProvider).syncNow();
      ref.invalidate(stockPulledAtProvider);
    }
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CountScreen(locationId: locationId)));
}

class _Counted {
  _Counted(this.product) : unit = product.baseUnit;

  final Product product;
  final quantity = TextEditingController();
  ProductUnit unit;

  /// What the phone showed when the quantity was last typed (§4.5). A sale
  /// that arrives while the count goes on must not change it.
  int expectedMilli = 0;
  String? error;
}

/// A stock count (spec §3.3): the person types what they counted, in any
/// unit; the expected quantity shows only once the count is finished.
class CountScreen extends ConsumerStatefulWidget {
  const CountScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends ConsumerState<CountScreen> with StockPaging {
  final String _id = const Uuid().v7();
  final DateTime _startedAt = DateTime.now();
  final _search = TextEditingController();
  final Map<String, _Counted> _counted = {};
  String? _categoryId;
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    for (final c in _counted.values) {
      c.quantity.dispose();
    }
    super.dispose();
  }

  _Counted _entry(Product product) => _counted.putIfAbsent(product.id, () => _Counted(product));

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _record();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _record() async {
    final l10n = AppLocalizations.of(context);
    final typed = [
      for (final c in _counted.values)
        if (c.quantity.text.trim().isNotEmpty) c,
    ];
    var valid = true;
    for (final c in typed) {
      c.error = quantityError(c.quantity.text, c.unit, l10n, allowZero: true);
      if (c.error != null) valid = false;
    }
    setState(() {});
    if (!valid) return;
    if (typed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.stockCountNothing)));
      return;
    }
    final businessId = ref.read(selectedBusinessProvider)!.id;
    final lines = <CountLine>[
      for (final c in typed)
        (
          productId: c.product.id,
          productUnitId: c.unit.id,
          factorMilli: c.unit.factorMilli,
          enteredMilli: Quantity.parse(c.quantity.text)!,
          expectedMilli: c.expectedMilli,
        ),
    ];
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _Differences(lines: lines, products: {for (final c in typed) c.product.id: c.product}),
    );
    if (confirmed != true || !mounted) return;

    // The scope as counted: everything in the category (or business), or picked products.
    final inScope = typed.every((c) => _categoryId == null || c.product.categoryId == _categoryId);
    final whole = inScope && typed.length == await ref.read(stockStoreProvider).countable(businessId, categoryId: _categoryId);
    final scope = !whole ? 'picked' : (_categoryId == null ? 'all' : 'category');

    if (!mounted) return;
    final sync = ref.read(syncServiceProvider);
    await sync.ready;
    await sync.stock.count(
      businessId,
      actorId: ref.read(accountsProvider).activeUserId!,
      id: _id,
      locationId: widget.locationId,
      scope: scope,
      categoryId: scope == 'category' ? _categoryId : null,
      startedAt: _startedAt,
      finishedAt: DateTime.now(),
      lines: lines,
      newId: const Uuid().v7,
    );
    unawaited(sync.syncNow());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.stockCountSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived) c,
    ];
    final lines = pagedLines(locationId: widget.locationId, text: _search.text, categoryId: _categoryId);
    final typedCount = _counted.values.where((c) => c.quantity.text.trim().isNotEmpty).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stockCountTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            key: const ValueKey('count-finish'),
            onPressed: _busy ? null : _finish,
            child: Text(l10n.stockCountFinish(typedCount)),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const ValueKey('count-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.productsSearchHint),
            ),
          ),
          if (categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(l10n.categoryAll),
                      selected: _categoryId == null,
                      onSelected: (_) => setState(() => _categoryId = null),
                    ),
                  ),
                  for (final c in categories)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _categoryId == c.id,
                        onSelected: (_) => setState(() => _categoryId = c.id),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.stockCountHint, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: AsyncBody(
              value: lines,
              onRetry: () => ref.invalidate(stockLinesProvider),
              data: (list) => ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  showingLine(i, list.length);
                  final c = _entry(list[i].product);
                  return Card(
                    key: ValueKey('count-${c.product.id}'),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.product.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  key: ValueKey('count-quantity-${c.product.id}'),
                                  controller: c.quantity,
                                  onChanged: (_) => setState(() => c.expectedMilli = list[i].quantityMilli),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  textInputAction: TextInputAction.next,
                                  decoration: rowFieldDecoration(l10n.stockCountedLabel, error: c.error),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: UnitDropdown(
                                  dropdownKey: ValueKey('count-unit-${c.product.id}'),
                                  product: c.product,
                                  value: c.unit,
                                  onChanged: (u) => setState(() => c.unit = u),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the count found: more, less or the same as expected, per product.
class _Differences extends StatelessWidget {
  const _Differences({required this.lines, required this.products});

  final List<CountLine> lines;
  final Map<String, Product> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final differing = lines.where((l) => l.enteredMilli * l.factorMilli ~/ 1000 != l.expectedMilli).length;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.stockCountSummary(lines.length, differing), style: theme.textTheme.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final l in lines)
                    Builder(
                      builder: (context) {
                        final product = products[l.productId]!;
                        final counted = l.enteredMilli * l.factorMilli ~/ 1000;
                        final diff = counted - l.expectedMilli;
                        return ListTile(
                          key: ValueKey('difference-${l.productId}'),
                          title: Text(product.name),
                          subtitle: Text(
                            l10n.stockCountLine(baseQuantity(counted, product, l10n), baseQuantity(l.expectedMilli, product, l10n)),
                          ),
                          trailing: Text(
                            diff == 0
                                ? l10n.stockCountSame
                                : diff > 0
                                ? l10n.stockCountMore(baseQuantity(diff, product, l10n))
                                : l10n.stockCountLess(baseQuantity(-diff, product, l10n)),
                            style: theme.textTheme.titleSmall?.copyWith(color: diff < 0 ? theme.colorScheme.error : null),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.stockCountBack)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('count-record'),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l10n.stockCountRecord),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
