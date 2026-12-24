import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/catalog/catalog.dart';
import '../../core/sales/cart.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import '../stock/stock_providers.dart';
import '../stock/stock_widgets.dart';
import 'cart_screen.dart';
import 'payment_screen.dart';
import 'sale_dialogs.dart';
import 'sales_providers.dart';

/// Selling (slice 5 spec §3.1): products with their price and stock here; a
/// tap adds one to the cart, which waits at the bottom with its total.
class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key});

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> with StockPaging {
  final _search = TextEditingController();
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add(Product product, ProductUnit unit, {required String locationId, required String levelId, Cart? cart, int? setPrice}) async {
    int? typed;
    // A price typed for this unit already is used again.
    final priced = cart?.lines.any((l) => l.unit.id == unit.id && l.typedPriceSantim != null) ?? false;
    if (setPrice == null && !priced) {
      final answer = await askPrice(context, product: product, unit: unit);
      if (answer?.santim == null) return;
      typed = answer!.santim;
    }
    final userId = ref.read(accountsProvider).activeUserId;
    if (!mounted || userId == null) return;
    unawaited(HapticFeedback.selectionClick());
    await ref
        .read(cartStoreProvider)
        .add(
          ref.read(selectedBusinessProvider)!.id,
          locationId: locationId,
          userId: userId,
          priceLevelId: levelId,
          product: product,
          unit: unit,
          setPriceSantim: setPrice,
          typedPriceSantim: typed,
        );
  }

  void _chooseLevel(String levelId, Cart? cart) {
    ref.read(sellLevelProvider.notifier).choose(levelId);
    if (cart != null) unawaited(ref.read(cartStoreProvider).setPriceLevel(cart.id, levelId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = ref.watch(knownAccessProvider);
    final locations = ref.watch(sellLocationsProvider);
    final chosen = ref.watch(sellLocationProvider);
    final prices = ref.watch(priceBookProvider).value;
    final levels = ref.watch(priceLevelsProvider).value;

    if (access == null || locations == null || locations.isEmpty || prices == null || levels == null || levels.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.homeSell)),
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
    final locationId = location.id;
    final cart = ref.watch(cartProvider(locationId)).value;
    // The search was for the sale just finished.
    ref.listen(cartProvider(locationId), (before, after) {
      if (before?.value != null && after.hasValue && after.value == null && _search.text.isNotEmpty) setState(_search.clear);
    });
    // A cart keeps its level, even one put away since.
    final saved = cart?.priceLevelId ?? ref.watch(sellLevelProvider);
    final usable = [
      for (final l in levels)
        if (!l.archived || l.id == cart?.priceLevelId) l,
    ];
    final level = usable.where((l) => l.id == saved).firstOrNull ?? usable.firstOrNull ?? levels.first;
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived) c,
    ];
    final lines = pagedLines(locationId: locationId, text: _search.text, categoryId: _categoryId, activeOnly: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeSell),
        actions: [
          // Seldom changed, so it doesn't take a row from the products.
          if (usable.length > 1)
            PopupMenuButton<String>(
              key: const ValueKey('sell-level'),
              tooltip: l10n.sellPriceLevelLabel,
              initialValue: level.id,
              onSelected: (v) => _chooseLevel(v, cart),
              itemBuilder: (_) => [for (final l in usable) PopupMenuItem(key: ValueKey('sell-level-${l.id}'), value: l.id, child: Text(levelLabel(l, l10n)))],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(levelLabel(level, l10n), overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _CartBar(location: location),
      body: Column(
        children: [
          if (location.code.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                l10n.sellNoCode(location.name),
                key: const ValueKey('sell-no-code'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (locations.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                key: const ValueKey('sell-location'),
                initialValue: locationId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.stockLocationLabel),
                items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) {
                  if (v != null) ref.read(sellLocationProvider.notifier).choose(v);
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const ValueKey('sell-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.productsSearchHint,
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.clear), tooltip: l10n.searchClear, onPressed: () => setState(_search.clear)),
              ),
            ),
          ),
          if (categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final c in categories)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        key: ValueKey('sell-category-${c.id}'),
                        label: Text(c.name),
                        selected: _categoryId == c.id,
                        onSelected: (on) => setState(() => _categoryId = on ? c.id : null),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: AsyncBody(
              value: lines,
              onRetry: () => ref.invalidate(stockLinesProvider),
              data: (list) => list.isEmpty
                  ? Center(child: Text(_search.text.isEmpty && _categoryId == null ? l10n.productsEmpty : l10n.productsNoMatch))
                  : RefreshIndicator(
                      onRefresh: () => ref.read(syncServiceProvider).syncNow(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          showingLine(i, list.length);
                          final product = list[i].product;
                          return _ProductTile(
                            line: list[i],
                            showStock: access.canViewStock(locationId),
                            unit: tapUnit(product, prices, level.id, locationId),
                            priceOf: (u) => prices.applies(u.id, level.id, locationId),
                            inCart: [
                              for (final l in cart?.lines ?? const <CartLine>[])
                                if (l.product.id == product.id) l,
                            ],
                            onAdd: (u) => _add(
                              product,
                              u,
                              locationId: locationId,
                              levelId: level.id,
                              cart: cart,
                              setPrice: prices.applies(u.id, level.id, locationId),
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

/// A product to sell: a tap adds one [unit]; its other units have a button each.
class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.line,
    required this.showStock,
    required this.unit,
    required this.priceOf,
    required this.inCart,
    required this.onAdd,
  });

  final StockLine line;
  final bool showStock;
  final ProductUnit unit;
  final int? Function(ProductUnit unit) priceOf;
  final List<CartLine> inCart;
  final ValueChanged<ProductUnit> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final product = line.product;
    final others = [
      for (final u in product.activeUnits)
        if (u.id != unit.id) u,
    ];
    String price(ProductUnit u) => switch (priceOf(u)) {
      final santim? => Money.format(santim),
      null => l10n.priceNone,
    };
    final priceStyle = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    final cartText = [for (final l in inCart) '${Quantity.format(l.quantityMilli)} ${unitLabel(l.unit, l10n)}'].join(' + ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('sell-${product.id}'),
            onTap: () => onAdd(unit),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: theme.textTheme.titleMedium),
                        // One line, there from the start: a row that grew when
                        // its product is added would move the ones below from
                        // under the finger.
                        Row(
                          children: [
                            Text('', style: theme.textTheme.bodyMedium),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Row(
                                  children: [
                                    if (showStock) StockQuantity(line, style: theme.textTheme.bodyMedium),
                                    if (inCart.isNotEmpty) ...[
                                      if (showStock) const SizedBox(width: 12),
                                      Icon(Icons.shopping_cart, size: 16, color: theme.colorScheme.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        cartText,
                                        key: ValueKey('sell-in-cart-${product.id}'),
                                        semanticsLabel: l10n.sellInCart(cartText),
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // A long "no price" wraps; an amount is never broken in two.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (priceOf(unit) == null)
                          Text(price(unit), textAlign: TextAlign.end, style: priceStyle)
                        else
                          FittedBox(fit: BoxFit.scaleDown, child: Text(price(unit), style: priceStyle)),
                        Text(unitLabel(unit, l10n), textAlign: TextAlign.end, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (others.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final u in others)
                    OutlinedButton.icon(
                      key: ValueKey('sell-unit-${u.id}'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text('${unitLabel(u, l10n)} · ${price(u)}'),
                      onPressed: () => onAdd(u),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The cart's size and total, and the way to it and to payment.
class _CartBar extends ConsumerWidget {
  const _CartBar({required this.location});

  final Location location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final priced = ref.watch(pricedCartProvider(location.id));
    if (priced == null || priced.lines.isEmpty) return const SizedBox.shrink();
    final mayDiscount = ref.watch(knownAccessProvider)?.canDiscount(location.id) ?? false;
    void openCart() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CartScreen(locationId: location.id)));

    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const ValueKey('cart-bar'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: openCart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.shopping_cart_outlined, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.cartItems(priced.lines.length), style: theme.textTheme.bodySmall),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.moneyAmount(Money.format(priced.amounts?.totalSantim ?? priced.amountSantim)),
                                  key: const ValueKey('cart-total'),
                                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('sell-pay'),
                style: FilledButton.styleFrom(minimumSize: const Size(112, 56)),
                // What needs the person's eye first is in the cart: a missing or changed price, say.
                onPressed: priced.problem(mayDiscount: mayDiscount) != null || priced.priceChanged
                    ? openCart
                    : location.code.isEmpty
                    ? null
                    : () => openPayment(context, location, priced),
                child: Text(l10n.payAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
