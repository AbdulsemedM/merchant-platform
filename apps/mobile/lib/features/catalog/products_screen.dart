import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'catalog_providers.dart';
import 'product_form_screen.dart';

/// Products (slice 3 spec §3.3): everyone in the business can look; people
/// with `products.manage` add and change them.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> with ProductPaging {
  final _search = TextEditingController();
  String? _categoryId;
  bool _archived = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open([Product? product]) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProductFormScreen(product: product)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;
    final categories = [for (final c in ref.watch(categoriesProvider).value ?? const <Category>[]) if (!c.archived) c];
    final query = (text: _search.text, categoryId: _categoryId, archived: _archived);
    final products = pagedProducts(query);
    final canPrice = access != null && access.can('prices.change');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productsTitle),
        actions: [
          if (canPrice)
            IconButton(
              key: const ValueKey('products-prices'),
              icon: const Icon(Icons.sell_outlined),
              tooltip: l10n.pricesTitle,
              onPressed: () => context.push(Routes.prices),
            ),
        ],
      ),
      floatingActionButton: access?.canManageProducts ?? false
          ? FloatingActionButton.extended(
              key: const ValueKey('product-add'),
              icon: const Icon(Icons.add),
              label: Text(l10n.addProductAction),
              onPressed: _open,
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const ValueKey('products-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.productsSearchHint,
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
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
                _Chip(label: l10n.categoryAll, selected: _categoryId == null, onTap: () => setState(() => _categoryId = null)),
                for (final c in categories)
                  _Chip(
                    key: ValueKey('category-chip-${c.id}'),
                    label: c.name,
                    selected: _categoryId == c.id,
                    onTap: () => setState(() => _categoryId = c.id),
                  ),
                _Chip(
                  key: const ValueKey('products-archived'),
                  label: l10n.productsShowArchived,
                  selected: _archived,
                  icon: Icons.inventory_outlined,
                  onTap: () => setState(() => _archived = !_archived),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: products,
              onRetry: retryProducts,
              data: (list) => list.isEmpty
                  ? Center(child: Text(query.text.isEmpty && _categoryId == null ? l10n.productsEmpty : l10n.productsNoMatch))
                  : RefreshIndicator(
                      onRefresh: () => ref.read(syncServiceProvider).syncNow(),
                      // Lazy: thousands of products on a 2 GB phone (§8).
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          showingProduct(i, list.length);
                          final p = list[i];
                          return Card(
                            child: ListTile(
                              key: ValueKey('product-${p.id}'),
                              title: Text(p.name, style: theme.textTheme.titleMedium),
                              subtitle: Text(
                                [?p.code, unitsSummary(p, l10n)].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _open(p),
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

/// "bottle · carton (12)": the base unit, then the others with their size.
String unitsSummary(Product product, AppLocalizations l10n) => [
  for (final u in product.activeUnits)
    u.isBase ? unitLabel(u, l10n) : '${unitLabel(u, l10n)} (${Quantity.format(u.factorMilli)})',
].join(' · ');

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: FilterChip(
      avatar: icon == null ? null : Icon(icon, size: 18),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}
