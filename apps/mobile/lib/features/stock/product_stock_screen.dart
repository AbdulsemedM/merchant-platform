import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/catalog/catalog.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import 'adjust_screen.dart';
import 'stock_providers.dart';
import 'stock_widgets.dart';

/// A product's stock at a location, with its history (slice 4 spec §3.5):
/// this phone's movements not sent or not yet in the balance on top, then
/// the server's history, read online a page at a time.
class ProductStockScreen extends ConsumerStatefulWidget {
  const ProductStockScreen({super.key, required this.productId, required this.locationId});

  final String productId;
  final String locationId;

  @override
  ConsumerState<ProductStockScreen> createState() => _ProductStockScreenState();
}

class _ProductStockScreenState extends ConsumerState<ProductStockScreen> {
  final List<StockMove> _history = [];
  String? _next;
  bool _loading = false;
  bool _done = false;
  Object? _error;

  /// Raised when the first page is read again: a page asked for before is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<StockHistoryPage> _page({String? before}) => ref
      .read(apiClientProvider)
      .stockHistory(ref.read(selectedBusinessProvider)!.id, locationId: widget.locationId, productId: widget.productId, before: before);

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
        _history.addAll(page.movements);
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
          ..addAll(page.movements);
        _next = page.next;
        _done = page.next == null;
        _error = null;
      });
    } on Object catch (e) {
      if (mounted && !quiet) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final key = (locationId: widget.locationId, productId: widget.productId);
    final line = ref.watch(stockLineProvider(key)).value;
    final waiting = ref.watch(stockWaitingProvider(key)).value ?? const <StockMove>[];
    // A movement leaves this phone's list once the server's balance includes
    // it: the server's history has it now.
    ref.listen(stockWaitingProvider(key), (previous, next) {
      final now = {for (final m in next.value ?? const <StockMove>[]) m.id};
      if ((previous?.value ?? const <StockMove>[]).any((m) => !now.contains(m.id))) unawaited(_reload(quiet: true));
    });
    final access = ref.watch(accessProvider).value;
    final canAdjust = access?.canAdjustStock(widget.locationId) ?? false;

    if (line == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final product = line.product;
    final split = splitQuantity(line.quantityMilli, product, l10n);
    final flag = stockFlag(line, l10n);
    // A movement in both lists shows once, as this phone's.
    final waitingIds = {for (final m in waiting) m.id};
    final waitingCounts = {for (final m in waiting) ?m.countId};
    final history = [
      for (final m in _history)
        if (!waitingIds.contains(m.id) && !waitingCounts.contains(m.countId)) m,
    ];

    void adjust({bool opening = false}) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdjustScreen(product: product, locationId: widget.locationId, opening: opening),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      floatingActionButton: canAdjust
          ? FloatingActionButton.extended(
              key: const ValueKey('stock-adjust'),
              icon: const Icon(Icons.tune),
              label: Text(line.hasStock || product.archived ? l10n.stockAdjustAction : l10n.stockOpeningAction),
              onPressed: () => adjust(opening: !line.hasStock && !product.archived),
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
                    Text(l10n.stockOnHand, style: theme.textTheme.bodyLarge),
                    StockQuantity(line, key: const ValueKey('product-stock-quantity'), style: theme.textTheme.headlineMedium),
                    if (split != null) Text(split, style: theme.textTheme.bodyLarge),
                    if (flag != null) Text(flag, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
                    if (line.lowStockMilli != null)
                      Text(l10n.stockLowLevel(baseQuantity(line.lowStockMilli!, product, l10n)), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.stockHistoryTitle, style: theme.textTheme.titleMedium),
            for (final (i, after) in balancesAfter(line.quantityMilli, waiting).indexed)
              _MoveTile(move: waiting[i], product: product, balanceMilli: after),
            for (final m in history) _MoveTile(move: m, product: product, balanceMilli: m.balanceMilli),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Text(
                      _error is NetworkException ? l10n.stockHistoryOffline : errorText(_error!, l10n),
                      key: const ValueKey('stock-history-error'),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(onPressed: _load, child: Text(l10n.retryAction)),
                  ],
                ),
              )
            else if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!_done)
              TextButton(key: const ValueKey('stock-history-more'), onPressed: _load, child: Text(l10n.stockHistoryMore))
            else if (waiting.isEmpty && history.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l10n.stockHistoryEmpty)),
          ],
        ),
      ),
    );
  }
}

class _MoveTile extends ConsumerWidget {
  const _MoveTile({required this.move, required this.product, this.balanceMilli});

  final StockMove move;
  final Product product;
  final int? balanceMilli;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = ref.watch(appSettingsProvider).dateDisplay.format(move.occurredAt.toLocal());
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(move.occurredAt.toLocal()));
    final sign = move.quantityMilli < 0 ? '−' : '+';
    final typed = '$sign${Quantity.format(move.enteredMilli)} ${unitLabel(move.unit, l10n)}';
    return ListTile(
      key: ValueKey('move-${move.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        move.waiting ? Icons.schedule : (move.quantityMilli < 0 ? Icons.remove_circle_outline : Icons.add_circle_outline),
        color: move.quantityMilli < 0 ? theme.colorScheme.error : theme.colorScheme.primary,
      ),
      title: Text(moveLabel(move, l10n)),
      subtitle: Text(['$date $time', if (move.waiting) l10n.stockWaiting else ?move.actorName, ?move.note].join(' · ')),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // A count records the difference, in the base unit.
          Text(
            move.kind == 'count' ? '$sign${baseQuantity(move.quantityMilli.abs(), product, l10n)}' : typed,
            style: theme.textTheme.titleSmall,
          ),
          if (balanceMilli != null)
            Text(l10n.stockBalanceAfter(baseQuantity(balanceMilli!, product, l10n)), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
