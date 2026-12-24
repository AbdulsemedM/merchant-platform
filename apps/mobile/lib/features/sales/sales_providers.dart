import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/chosen_location.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/models.dart';
import '../../core/catalog/catalog.dart';
import '../../core/sales/cart.dart';
import '../../core/sales/sales.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';

final cartStoreProvider = Provider<CartStore>((ref) => CartStore(ref.watch(appDatabaseProvider), ref.watch(catalogStoreProvider)));

final salesStoreProvider = Provider<SalesStore>((ref) => SalesStore(ref.watch(appDatabaseProvider)));

String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// What the person may do with sales where (slice 5 spec §5).
extension SalesPermissions on BusinessAccess {
  bool canSell(String locationId) => can('sales.create', locationId);
  bool canDiscount(String locationId) => can('sales.discount', locationId);
  bool canReturn(String locationId) => can('sales.return', locationId);

  /// Everyone's sales there, not only one's own.
  bool seesAllSales(String locationId) => can('reports.location', locationId);
}

/// Where the person may sell now (D-029), in the business's order; null while it loads.
final sellLocationsProvider = Provider.autoDispose<List<Location>?>((ref) {
  final access = ref.watch(knownAccessProvider);
  final locations = ref.watch(locationsProvider).value;
  if (access == null || locations == null) return null;
  return [
    for (final l in locations)
      if (l.active && l.canSell && access.canSell(l.id)) l,
  ];
});

final sellLocationProvider = NotifierProvider.autoDispose<SellLocation, String?>(SellLocation.new);

class SellLocation extends ChosenLocation {
  @override
  String get name => 'sell';
  @override
  bool allows(Set<String> permissions) => permissions.contains('sales.create');
}

/// Where the person may see sales, their own at least (§5), in the business's
/// order; null while it loads. Also where nothing is sold any more.
final salesLocationsProvider = Provider.autoDispose<List<Location>?>((ref) {
  final access = ref.watch(knownAccessProvider);
  final locations = ref.watch(locationsProvider).value;
  if (access == null || locations == null) return null;
  return [
    for (final l in locations)
      if (access.canSell(l.id) || access.seesAllSales(l.id)) l,
  ];
});

/// The location whose sales are listed: at first the one last sold at.
final salesLocationProvider = NotifierProvider.autoDispose<SalesLocation, String?>(SalesLocation.new);

class SalesLocation extends SellLocation {
  @override
  bool allows(Set<String> permissions) => permissions.contains('sales.create') || permissions.contains('reports.location');
}

/// The price level last used on this phone in this business, if any.
final sellLevelProvider = NotifierProvider.autoDispose<SellLevel, String?>(SellLevel.new);

class SellLevel extends Notifier<String?> {
  static String _key(String businessId) => 'sell.level.$businessId';

  @override
  String? build() => ref.read(sharedPreferencesProvider).getString(_key(_businessId(ref)));

  void choose(String levelId) {
    state = levelId;
    unawaited(ref.read(sharedPreferencesProvider).setString(_key(ref.read(selectedBusinessProvider)!.id), levelId));
  }
}

/// The active person's unfinished cart at a location, or null.
final cartProvider = StreamProvider.autoDispose.family<Cart?, String>((ref, locationId) {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  return userId == null ? Stream.value(null) : ref.read(cartStoreProvider).watch(locationId, userId);
});

/// The cart at today's prices and tax; null without one, or while they load.
final pricedCartProvider = Provider.autoDispose.family<PricedCart?, String>((ref, locationId) {
  final cart = ref.watch(cartProvider(locationId)).value;
  final prices = ref.watch(priceBookProvider).value;
  final settings = ref.watch(catalogSettingsProvider).value;
  if (cart == null || prices == null || settings == null) return null;
  return priceCart(cart, prices: prices, tax: settings.tax, locationId: locationId);
});

/// Sold on this phone since the start of a day (Home): everyone's for people
/// who may see the shop's sales, else one's own (§5).
final soldTodayProvider = StreamProvider.autoDispose.family<int, DateTime>((ref, day) {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final all = ref.watch(knownAccessProvider.select((a) => a?.can('reports.location') ?? false));
  return ref.read(salesStoreProvider).watchSoldSince(_businessId(ref), day, actorId: all ? null : userId ?? '');
});

/// Which unit a tap on [product] adds: its first with a price at [levelId], else its first.
ProductUnit tapUnit(Product product, PriceBook prices, String levelId, String locationId) {
  final units = product.activeUnits;
  return units.where((u) => prices.applies(u.id, levelId, locationId) != null).firstOrNull ?? units.firstOrNull ?? product.baseUnit;
}

String paymentLabel(String method, AppLocalizations l10n) => switch (method) {
  'cash' => l10n.payCash,
  'telebirr' => l10n.payTelebirr,
  'cbe_birr' => l10n.payCbeBirr,
  'bank' => l10n.payBank,
  _ => l10n.payOther,
};

/// Why a cart can't be paid, for the person.
String problemText(CartProblem problem, AppLocalizations l10n) => switch (problem) {
  CartProblem.empty => l10n.cartEmpty,
  CartProblem.missingPrice => l10n.priceEnter,
  CartProblem.discountTooLarge => l10n.discountTooLarge,
  CartProblem.amountTooLarge => l10n.amountTooLarge,
  CartProblem.notAllowed => l10n.discountNotAllowed,
};
