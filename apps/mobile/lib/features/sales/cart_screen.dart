import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/sales/cart.dart';
import '../../core/sales/sale_math.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import '../stock/stock_providers.dart';
import '../stock/stock_widgets.dart';
import 'payment_screen.dart';
import 'sale_dialogs.dart';
import 'sales_providers.dart';

/// The cart (slice 5 spec §3.1–3.3): each line's unit, quantity and price,
/// a discount, and what to settle before paying.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final priced = ref.watch(pricedCartProvider(locationId));
    final location = ref.watch(sellLocationsProvider)?.where((l) => l.id == locationId).firstOrNull;
    final prices = ref.watch(priceBookProvider).value;
    final mayDiscount = ref.watch(knownAccessProvider)?.canDiscount(locationId) ?? false;
    final store = ref.read(cartStoreProvider);

    if (priced == null || priced.lines.isEmpty || prices == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cartTitle)),
        body: Center(child: Text(l10n.cartEmpty)),
      );
    }
    final cart = priced.cart;
    final problem = priced.problem(mayDiscount: mayDiscount);

    Future<void> discount() async {
      final answer = await askDiscount(context, amountSantim: priced.amountSantim, current: cart.discountSantim, reason: cart.discountReason);
      if (answer != null) await store.setDiscount(cart.id, answer.santim, reason: answer.reason);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cartTitle),
        actions: [
          IconButton(
            key: const ValueKey('cart-clear'),
            icon: const Icon(Icons.remove_shopping_cart_outlined),
            tooltip: l10n.cartClearAction,
            onPressed: () async {
              if (await confirm(context, title: l10n.cartClearAction, message: l10n.cartClearConfirm, action: l10n.cartRemove)) {
                await store.clear(cart.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        elevation: 8,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (cart.discountSantim > 0) ...[
                  _TotalRow(label: l10n.saleSubtotal, value: Money.format(priced.amountSantim)),
                  _TotalRow(key: const ValueKey('cart-discount-row'), label: l10n.discountAction, value: Money.format(-cart.discountSantim)),
                ],
                if (priced.amounts case final amounts? when amounts.taxSantim > 0)
                  _TotalRow(label: taxLine(priced.tax!, l10n), value: Money.format(amounts.taxSantim)),
                _TotalRow(
                  label: l10n.saleTotal,
                  value: priced.amounts == null ? '—' : l10n.moneyAmount(Money.format(priced.amounts!.totalSantim)),
                  valueKey: const ValueKey('cart-screen-total'),
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (problem != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      problemText(problem, l10n),
                      key: const ValueKey('cart-problem'),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                Row(
                  children: [
                    // Someone who may not give a discount can still take one out.
                    if (mayDiscount || cart.discountSantim > 0) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('cart-discount'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                          icon: const Icon(Icons.percent),
                          label: Text(mayDiscount ? l10n.discountAction : l10n.discountRemove),
                          onPressed: mayDiscount ? discount : () => store.setDiscount(cart.id, 0),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('cart-pay'),
                        onPressed: problem != null || location == null || location.code.isEmpty
                            ? null
                            : () => openPayment(context, location, priced),
                        child: Text(l10n.payAction),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (final l in priced.lines)
            _LineCard(key: ValueKey(l.line.id), cart: priced, line: l, locationId: locationId, mayDiscount: mayDiscount, prices: prices),
        ],
      ),
    );
  }
}

/// "incl. VAT 15%" or "+ VAT 15%".
String taxLine(Tax tax, AppLocalizations l10n) {
  final name = l10n.taxSummary(tax.name, formatRate(tax.rateBp));
  return tax.included ? l10n.priceTaxIncluded(name) : l10n.priceTaxAdded(name);
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({super.key, required this.label, required this.value, this.valueKey, this.style});

  final String label;
  final String value;
  final Key? valueKey;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Text(label, style: style),
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(value, key: valueKey, style: style),
          ),
        ),
      ],
    ),
  );
}

class _LineCard extends ConsumerWidget {
  const _LineCard({super.key, required this.cart, required this.line, required this.locationId, required this.mayDiscount, required this.prices});

  final PricedCart cart;
  final PricedLine line;
  final String locationId;
  final bool mayDiscount;
  final PriceBook prices;

  /// What this location has less than the cart takes, or null when there's enough (D-021).
  String? _short(StockLine? stock, AppLocalizations l10n) {
    if (stock == null) return null;
    final product = line.line.product;
    var wanted = 0;
    for (final l in cart.lines) {
      if (l.line.product.id == product.id) wanted += toBaseMilli(l.line.quantityMilli, l.line.unit.factorMilli) ?? 0;
    }
    if (wanted <= stock.quantityMilli) return null;
    return stock.quantityMilli <= 0 ? l10n.cartStockNone : l10n.cartStockLeft(baseQuantity(stock.quantityMilli, product, l10n));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final store = ref.read(cartStoreProvider);
    final l = line.line;
    final price = line.priceSantim;
    final set = line.listPriceSantim;
    final seesStock = ref.watch(knownAccessProvider)?.canViewStock(locationId) ?? false;
    final short = seesStock ? _short(ref.watch(stockLineProvider((locationId: locationId, productId: l.product.id))).value, l10n) : null;
    // Typing a price is for a missing one, or for people who may change it (§4.3).
    final canType = set == null || mayDiscount;

    Future<void> editPrice() async {
      final answer = await askPrice(
        context,
        product: l.product,
        unit: l.unit,
        current: price,
        setPrice: set,
        reason: l.priceReason,
        canType: canType,
      );
      if (answer == null) return;
      await store.setPrice(l.id, answer.santim, reason: answer.reason);
      // Going back to the set price means it was seen.
      if (answer.santim == null) await store.priceSeen(l.id, set);
    }

    Future<void> editQuantity() async {
      final milli = await askQuantity(context, product: l.product, unit: l.unit, current: l.quantityMilli);
      if (milli != null) await store.setQuantity(l.id, milli);
    }

    Future<void> changeUnit(ProductUnit unit) async {
      await store.setUnit(l.id, unit, setPriceSantim: prices.applies(unit.id, cart.cart.priceLevelId, locationId));
      // "0.333 dozen" is no number of bottles' thousandths; start again from one.
      if (toBaseMilli(l.quantityMilli, unit.factorMilli) == null) await store.setQuantity(l.id, baseFactor);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(l.product.name, style: theme.textTheme.titleMedium)),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    price == null ? '—' : Money.format(lineAmount(price, l.quantityMilli)),
                    key: ValueKey('cart-amount-${l.unit.id}'),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                if (l.product.activeUnits.any((u) => u.id == l.unit.id))
                  UnitDropdown(product: l.product, value: l.unit, onChanged: changeUnit, dropdownKey: ValueKey('cart-unit-${l.unit.id}'))
                else
                  Text(unitLabel(l.unit, l10n)),
                const Spacer(),
                TextButton.icon(
                  key: ValueKey('cart-price-${l.unit.id}'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: canType || line.priceOverridden ? editPrice : null,
                  icon: canType || line.priceOverridden ? const Icon(Icons.edit_outlined, size: 18) : const SizedBox.shrink(),
                  label: Text(
                    price == null ? l10n.priceEnter : '× ${Money.format(price)}',
                    style: line.priceOverridden ? const TextStyle(fontWeight: FontWeight.w700) : null,
                  ),
                ),
              ],
            ),
            if (line.priceOverridden)
              Text(
                [l10n.priceSetIs(Money.format(set!)), ?l.priceReason].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            if (line.changedFrom case final before? when set != null) ...[
              Text(
                l10n.cartPriceChanged(Money.format(before), Money.format(set), l.product.name),
                key: ValueKey('cart-price-changed-${l.unit.id}'),
                style: TextStyle(color: Colors.orange.shade900),
              ),
              Row(
                children: [
                  TextButton(
                    key: ValueKey('cart-price-seen-${l.unit.id}'),
                    onPressed: () => store.priceSeen(l.id, set),
                    child: Text(l10n.cartPriceSeen),
                  ),
                  if (mayDiscount)
                    TextButton(
                      key: ValueKey('cart-price-keep-${l.unit.id}'),
                      onPressed: () => store.setPrice(l.id, before),
                      child: Text(l10n.cartPriceKeep(Money.format(before))),
                    ),
                ],
              ),
            ],
            Row(
              children: [
                if (l.quantityMilli > baseFactor)
                  IconButton.filledTonal(
                    key: ValueKey('cart-less-${l.unit.id}'),
                    icon: const Icon(Icons.remove),
                    tooltip: l10n.cartLess,
                    onPressed: () => store.changeQuantity(l.id, -baseFactor),
                  )
                else
                  IconButton.filledTonal(
                    key: ValueKey('cart-remove-${l.unit.id}'),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.cartRemove,
                    onPressed: () => store.remove(l.id),
                  ),
                TextButton(
                  key: ValueKey('cart-quantity-${l.unit.id}'),
                  style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: editQuantity,
                  child: Text(Quantity.format(l.quantityMilli), style: theme.textTheme.titleLarge),
                ),
                IconButton.filledTonal(
                  key: ValueKey('cart-more-${l.unit.id}'),
                  icon: const Icon(Icons.add),
                  tooltip: l10n.cartMore,
                  onPressed: () => store.changeQuantity(l.id, baseFactor),
                ),
                const SizedBox(width: 12),
                if (short != null)
                  Expanded(
                    child: Text(
                      short,
                      key: ValueKey('cart-short-${l.unit.id}'),
                      textAlign: TextAlign.end,
                      style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
