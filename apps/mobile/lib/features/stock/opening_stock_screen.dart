import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'stock_providers.dart';
import 'stock_widgets.dart';

/// Opening stock at a location (slice 4 spec §3.1): products with no stock
/// there yet, a quantity and unit each, and an optional cost per unit.
/// Save records one opening movement per product with a quantity.
class OpeningStockScreen extends ConsumerStatefulWidget {
  const OpeningStockScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<OpeningStockScreen> createState() => _OpeningStockScreenState();
}

class _Draft {
  _Draft(this.product) : unit = product.baseUnit;

  final Product product;
  final String id = const Uuid().v7();
  final quantity = TextEditingController();
  final cost = TextEditingController();
  ProductUnit unit;
  String? error;

  void dispose() {
    quantity.dispose();
    cost.dispose();
  }
}

class _OpeningStockScreenState extends ConsumerState<OpeningStockScreen> with StockPaging {
  final _search = TextEditingController();
  final Map<String, _Draft> _drafts = {};
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    for (final d in _drafts.values) {
      d.dispose();
    }
    super.dispose();
  }

  _Draft _draft(Product product) => _drafts.putIfAbsent(product.id, () => _Draft(product));

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final filled = [
      for (final d in _drafts.values)
        if (d.quantity.text.trim().isNotEmpty) d,
    ];
    var valid = true;
    for (final d in filled) {
      final costText = d.cost.text.trim();
      d.error =
          quantityError(d.quantity.text, d.unit, l10n) ??
          (costText.isNotEmpty && Money.parse(costText) == null ? l10n.stockCostInvalid : null);
      if (d.error != null) valid = false;
    }
    setState(() {});
    if (!valid) return;
    if (filled.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.stockOpeningNothing)));
      return;
    }
    setState(() => _busy = true);
    final sync = ref.read(syncServiceProvider);
    await sync.ready;
    final businessId = ref.read(selectedBusinessProvider)!.id;
    final actorId = ref.read(accountsProvider).activeUserId!;
    final now = DateTime.now();
    for (final d in filled) {
      final cost = d.cost.text.trim();
      await sync.stock.move(
        businessId,
        actorId: actorId,
        id: d.id,
        locationId: widget.locationId,
        productId: d.product.id,
        kind: 'opening',
        productUnitId: d.unit.id,
        factorMilli: d.unit.factorMilli,
        enteredMilli: Quantity.parse(d.quantity.text)!,
        unitCostSantim: cost.isEmpty ? null : Money.parse(cost),
        occurredAt: now,
      );
    }
    unawaited(sync.syncNow());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.stockOpeningSaved(filled.length))));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canCost = ref.watch(accessProvider).value?.can('prices.change', widget.locationId) ?? false;
    final lines = pagedLines(locationId: widget.locationId, text: _search.text, withoutStock: true);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stockOpeningTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(key: const ValueKey('opening-save'), onPressed: _busy ? null : _save, child: Text(l10n.saveAction)),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const ValueKey('opening-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.productsSearchHint),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.stockOpeningHint, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: AsyncBody(
              value: lines,
              onRetry: () => ref.invalidate(stockLinesProvider),
              data: (list) => list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l10n.stockOpeningNone, textAlign: TextAlign.center),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        showingLine(i, list.length);
                        final d = _draft(list[i].product);
                        return Card(
                          key: ValueKey('opening-${d.product.id}'),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.product.name, style: theme.textTheme.titleMedium),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        key: ValueKey('opening-quantity-${d.product.id}'),
                                        controller: d.quantity,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        textInputAction: TextInputAction.next,
                                        decoration: rowFieldDecoration(l10n.stockQuantityLabel, error: d.error),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: UnitDropdown(
                                        dropdownKey: ValueKey('opening-unit-${d.product.id}'),
                                        product: d.product,
                                        value: d.unit,
                                        onChanged: (u) => setState(() => d.unit = u),
                                      ),
                                    ),
                                    if (canCost) ...[
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 96,
                                        child: TextField(
                                          key: ValueKey('opening-cost-${d.product.id}'),
                                          controller: d.cost,
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          textInputAction: TextInputAction.next,
                                          decoration: rowFieldDecoration(l10n.stockCostShort),
                                        ),
                                      ),
                                    ],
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
