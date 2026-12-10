import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/models.dart';
import '../../core/catalog/catalog.dart';
import '../../l10n/app_localizations.dart';

/// The catalog of the selected business, read from the phone's copy (slice 3
/// spec §8): changes made here show at once, before they are sent.
final catalogStoreProvider = Provider<CatalogStore>((ref) => CatalogStore(ref.watch(appDatabaseProvider)));

String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// What the products list shows: a search, a category, archived or not.
typedef ProductFilter = ({String text, String? categoryId, bool archived});

/// A filter and how many of its products to read.
typedef ProductQuery = ({ProductFilter filter, int limit});

final productsProvider = StreamProvider.autoDispose.family<List<Product>, ProductQuery>(
  (ref, q) => ref
      .read(catalogStoreProvider)
      .watchProducts(_businessId(ref), query: q.filter.text, categoryId: q.filter.categoryId, archived: q.filter.archived, limit: q.limit),
);

/// Products are read a page at a time: 5,000 on a 2 GB phone (slice 3 spec
/// §8) would take too long to read whole.
const productPage = 100;

/// A products list that reads the next page as the person nears its end.
mixin ProductPaging<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int _limit = productPage;
  ProductFilter? _filter;
  List<Product>? _shown;

  /// The products of [filter]. While a new search or page loads, the last
  /// results stay on screen instead of a spinner.
  AsyncValue<List<Product>> pagedProducts(ProductFilter filter) {
    if (filter != _filter) {
      _filter = filter;
      _limit = productPage;
    }
    final value = ref.watch(productsProvider((filter: filter, limit: _limit)));
    if (value.hasValue) _shown = value.value;
    return value.isLoading && _shown != null ? AsyncData(_shown!) : value;
  }

  /// Retries the current page after an error.
  void retryProducts() {
    if (_filter case final f?) ref.invalidate(productsProvider((filter: f, limit: _limit)));
  }

  /// From the list's item builder: near the end of a full page, asks for the next.
  void showingProduct(int index, int length) {
    if (length < _limit || index < length - 20) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && length >= _limit) setState(() => _limit = length + productPage);
    });
  }
}

final categoriesProvider = StreamProvider.autoDispose<List<Category>>(
  (ref) => ref.read(catalogStoreProvider).watchCategories(_businessId(ref)),
);

final priceLevelsProvider = StreamProvider.autoDispose<List<PriceLevel>>(
  (ref) => ref.read(catalogStoreProvider).watchPriceLevels(_businessId(ref)),
);

final catalogSettingsProvider = StreamProvider.autoDispose<CatalogSettings>(
  (ref) => ref.read(catalogStoreProvider).watchSettings(_businessId(ref)),
);

final priceBookProvider = StreamProvider.autoDispose<PriceBook>((ref) {
  final perLocation = ref.watch(catalogSettingsProvider).value?.pricesPerLocation ?? false;
  return ref.read(catalogStoreProvider).watchPrices(_businessId(ref)).map((byId) => PriceBook(byId, pricesPerLocation: perLocation));
});

/// What the person using the app may change in the catalog (slice 3 spec §5).
extension CatalogPermissions on BusinessAccess {
  /// Products, units and categories: the permission at any location.
  bool get canManageProducts => can('products.manage');

  /// Business prices apply everywhere, so they need the permission
  /// business-wide; a location's own prices need it there.
  bool canChangePrice(String? locationId) => locationId == null
      ? businessWideRole != null && permissionsByLocation.isNotEmpty && permissionsByLocation.values.every((p) => p.contains('prices.change'))
      : can('prices.change', locationId);

  /// Price levels, prices by location and tax.
  bool get canManagePricing => isOwner;
}

/// A unit's name in the person's language, or as the merchant typed it.
String unitLabel(ProductUnit unit, AppLocalizations l10n) => switch (unit.key) {
  'piece' => l10n.unitPiece,
  'bottle' => l10n.unitBottle,
  'packet' => l10n.unitPacket,
  'carton' => l10n.unitCarton,
  'sack' => l10n.unitSack,
  'kg' => l10n.unitKg,
  'gram' => l10n.unitGram,
  'litre' => l10n.unitLitre,
  'metre' => l10n.unitMetre,
  'dozen' => l10n.unitDozen,
  'bundle' => l10n.unitBundle,
  _ => unit.name ?? '',
};

/// A price level's name in the person's language until the owner renames it.
String levelLabel(PriceLevel level, AppLocalizations l10n) => switch (level.key) {
  'retail' => l10n.levelRetail,
  'wholesale' => l10n.levelWholesale,
  _ => level.name ?? '',
};

/// "15" or "15.5" from basis points, without floating point.
String formatRate(int basisPoints) {
  final whole = basisPoints ~/ 100;
  final fraction = (basisPoints % 100).toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? '$whole' : '$whole.$fraction';
}

/// Basis points from "15" or "15.5"; null when invalid or above 100%.
int? parseRate(String input) {
  final match = RegExp(r'^(\d{1,3})(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  final value = int.parse(match.group(1)!) * 100 + int.parse((match.group(2) ?? '').padRight(2, '0'));
  return value > 10000 ? null : value;
}
