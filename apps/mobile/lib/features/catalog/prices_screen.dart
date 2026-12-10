import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../core/catalog/catalog.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'catalog_providers.dart';

/// Quick price changes (slice 3 spec §3.2): the products, each unit with one
/// chip per price level. A tap edits that price; each change is saved and
/// queued as the person goes.
class PricesScreen extends ConsumerStatefulWidget {
  const PricesScreen({super.key});

  @override
  ConsumerState<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends ConsumerState<PricesScreen> with ProductPaging {
  final _search = TextEditingController();
  String _query = '';

  /// The location whose prices are shown, or null for the business prices.
  String? _locationId;
  bool _locationChosen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _edit(Product product, ProductUnit unit, PriceLevel level, PriceBook book, String? locationId) async {
    final l10n = AppLocalizations.of(context);
    final own = locationId == null ? book.businessPrice(unit.id, level.id) : book.locationPrice(unit.id, level.id, locationId);
    final result = await showDialog<({int? santim})>(
      context: context,
      builder: (_) => _PriceDialog(
        title: l10n.priceDialogTitle(product.name, unitLabel(unit, l10n), levelLabel(level, l10n)),
        current: own,
        fallback: locationId == null ? null : book.businessPrice(unit.id, level.id),
      ),
    );
    if (result == null || result.santim == own || !mounted) return;
    final sync = ref.read(syncServiceProvider);
    try {
      await sync.ready;
      await sync.catalog.setPrice(
        ref.read(selectedBusinessProvider)!.id,
        actorId: ref.read(accountsProvider).activeUserId!,
        productId: product.id,
        unitId: unit.id,
        levelId: level.id,
        locationId: locationId,
        priceSantim: result.santim,
      );
      unawaited(sync.syncNow());
    } on Exception catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;
    final settings = ref.watch(catalogSettingsProvider).value ?? const CatalogSettings();
    final levels = [for (final l in ref.watch(priceLevelsProvider).value ?? const <PriceLevel>[]) if (!l.archived) l];
    final book = ref.watch(priceBookProvider).value ?? const PriceBook({});
    final products = pagedProducts((text: _query, categoryId: null, archived: false));

    // With prices by location, the person picks whose prices to change:
    // every location they may change prices at, and all locations when
    // they may change the business prices (§5).
    final canBusiness = access?.canChangePrice(null) ?? false;
    final locations = settings.pricesPerLocation
        ? [
            for (final loc in ref.watch(locationsProvider).value ?? const <Location>[])
              if (loc.active && (access?.canChangePrice(loc.id) ?? false)) loc,
          ]
        : const <Location>[];
    if (!_locationChosen && !canBusiness && locations.isNotEmpty) _locationId = locations.first.id;
    final locationId = settings.pricesPerLocation ? _locationId : null;
    final canEdit = access?.canChangePrice(locationId) ?? false;
    final tax = settings.tax;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pricesTitle)),
      body: Column(
        children: [
          if (settings.pricesPerLocation)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                key: const ValueKey('prices-location'),
                initialValue: locationId ?? '',
                isExpanded: true,
                decoration: InputDecoration(border: const OutlineInputBorder(), helperText: l10n.pricesLocationHelper, helperMaxLines: 3),
                items: [
                  if (canBusiness) DropdownMenuItem(value: '', child: Text(l10n.pricesAllLocations)),
                  for (final loc in locations) DropdownMenuItem(value: loc.id, child: Text(loc.name)),
                ],
                onChanged: (v) => setState(() {
                  _locationChosen = true;
                  _locationId = v == '' ? null : v;
                }),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const ValueKey('prices-search'),
              controller: _search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.productsSearchHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: products,
              onRetry: retryProducts,
              data: (list) => list.isEmpty
                  ? Center(child: Text(_query.isEmpty ? l10n.productsEmpty : l10n.productsNoMatch))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        showingProduct(i, list.length);
                        final product = list[i];
                        final taxNote = switch (tax) {
                          _ when product.taxExempt => null,
                          final t? => t.included ? l10n.priceTaxIncluded(t.name) : l10n.priceTaxAdded(t.name),
                          null => null,
                        };
                        return Card(
                          key: ValueKey('prices-${product.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(product.name, style: theme.textTheme.titleMedium)),
                                    if (taxNote != null) Text(taxNote, style: theme.textTheme.bodySmall),
                                  ],
                                ),
                                for (final unit in sortUnits(product.units))
                                  if (!unit.archived)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 88,
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 8),
                                              child: Text(unitLabel(unit, l10n), style: theme.textTheme.bodyMedium),
                                            ),
                                          ),
                                          Expanded(
                                            child: Wrap(
                                              spacing: 8,
                                              runSpacing: 4,
                                              children: [
                                                for (final level in levels)
                                                  _PriceChip(
                                                    key: ValueKey('price-${unit.id}-${level.id}'),
                                                    level: levelLabel(level, l10n),
                                                    own: locationId == null
                                                        ? book.businessPrice(unit.id, level.id)
                                                        : book.locationPrice(unit.id, level.id, locationId),
                                                    fallback: locationId == null ? null : book.businessPrice(unit.id, level.id),
                                                    onTap: canEdit ? () => _edit(product, unit, level, book, locationId) : null,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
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

/// One price: its level and amount; a location without its own shows the
/// business price in grey.
class _PriceChip extends StatelessWidget {
  const _PriceChip({super.key, required this.level, required this.own, required this.fallback, required this.onTap});

  final String level;
  final int? own;
  final int? fallback;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = own ?? fallback;
    final text = shown == null ? l10n.priceNone : Money.format(shown);
    return ActionChip(
      onPressed: onTap,
      label: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$level  ', style: theme.textTheme.bodySmall),
            TextSpan(
              text: text,
              style: TextStyle(
                fontWeight: own != null ? FontWeight.w600 : null,
                color: own == null ? theme.disabledColor : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The price field: Save keeps what was typed, Clear removes the price
/// (for a location, back to the business price).
class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.title, required this.current, required this.fallback});

  final String title;
  final int? current;
  final int? fallback;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _input = TextEditingController(text: widget.current == null ? '' : Money.format(widget.current!));
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _save() {
    final text = _input.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop((santim: null));
      return;
    }
    final value = Money.parse(text);
    if (value == null || value < 0) {
      setState(() => _error = AppLocalizations.of(context).priceInvalid);
      return;
    }
    Navigator.of(context).pop((santim: value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('price-input'),
        controller: _input,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          errorText: _error,
          hintText: widget.fallback == null ? l10n.priceNone : Money.format(widget.fallback!),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(key: const ValueKey('price-clear'), onPressed: () => Navigator.of(context).pop((santim: null)), child: Text(l10n.clearPriceAction)),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        FilledButton(key: const ValueKey('price-save'), onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}
