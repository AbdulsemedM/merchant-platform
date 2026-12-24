import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/models.dart';
import '../../core/stock/stock.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';

/// Stock of the selected business, read from the phone's copy (slice 4 spec §8).
final stockStoreProvider = Provider<StockStore>((ref) => StockStore(ref.watch(appDatabaseProvider), ref.watch(catalogStoreProvider)));

String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// What the person may do with stock where (spec §5).
extension StockPermissions on BusinessAccess {
  bool canViewStock(String locationId) => can('stock.view', locationId);
  bool canAdjustStock(String locationId) => can('stock.adjust', locationId);
  bool canCountStock(String locationId) => can('stock.count', locationId);
}

/// Active locations whose stock the person may see, in the business's order.
final stockLocationsProvider = Provider.autoDispose<List<Location>>((ref) {
  final access = ref.watch(accessProvider).value;
  if (access == null) return const [];
  return [
    for (final l in ref.watch(locationsProvider).value ?? const <Location>[])
      if (l.active && access.canViewStock(l.id)) l,
  ];
});

/// The location whose stock is shown: the one last chosen in this business,
/// remembered on the phone, else the first the person may see. It depends
/// on the person's access only, not on the location list, which changes
/// with every rename: Home watches it (spec §3.4).
final stockLocationProvider = NotifierProvider.autoDispose<StockLocation, String?>(StockLocation.new);

class StockLocation extends Notifier<String?> {
  String _key(String businessId) => 'stock.location.$businessId';

  @override
  String? build() {
    final business = ref.watch(selectedBusinessProvider);
    final visible = ref.watch(
      accessProvider.select(
        (a) => [
          for (final e in (a.value?.permissionsByLocation ?? const <String, Set<String>>{}).entries)
            if (e.value.contains('stock.view')) e.key,
        ].join(','),
      ),
    );
    if (business == null || visible.isEmpty) return null;
    final ids = visible.split(',');
    final saved = ref.read(sharedPreferencesProvider).getString(_key(business.id));
    return ids.contains(saved) ? saved : ids.first;
  }

  void choose(String locationId) {
    state = locationId;
    final business = ref.read(selectedBusinessProvider);
    if (business != null) unawaited(ref.read(sharedPreferencesProvider).setString(_key(business.id), locationId));
  }
}

/// What the Stock list shows at a location.
typedef StockQuery = ({String locationId, String text, String? categoryId, StockFilter filter, bool withoutStock, int limit});

final stockLinesProvider = StreamProvider.autoDispose.family<List<StockLine>, StockQuery>(
  (ref, q) => ref
      .read(stockStoreProvider)
      .watchLines(
        _businessId(ref),
        q.locationId,
        query: q.text,
        categoryId: q.categoryId,
        filter: q.filter,
        withoutStock: q.withoutStock,
        limit: q.limit,
      ),
);

/// A stock list that reads the next page as the person nears its end, as
/// products do (spec §8: 5,000 products at a location).
mixin StockPaging<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int _limit = productPage;
  Object? _key;
  List<StockLine>? _shown;

  AsyncValue<List<StockLine>> pagedLines({
    required String locationId,
    String text = '',
    String? categoryId,
    StockFilter filter = StockFilter.all,
    bool withoutStock = false,
  }) {
    final key = (locationId, text, categoryId, filter, withoutStock);
    if (key != _key) {
      _key = key;
      _limit = productPage;
    }
    final value = ref.watch(
      stockLinesProvider((
        locationId: locationId,
        text: text,
        categoryId: categoryId,
        filter: filter,
        withoutStock: withoutStock,
        limit: _limit,
      )),
    );
    if (value.hasValue) _shown = value.value;
    return value.isLoading && _shown != null ? AsyncData(_shown!) : value;
  }

  /// From the list's item builder: near the end of a full page, asks for the next.
  void showingLine(int index, int length) {
    if (length < _limit || index < length - 20) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && length >= _limit) setState(() => _limit = length + productPage);
    });
  }
}

/// One product's stock at a location.
final stockLineProvider = StreamProvider.autoDispose.family<StockLine?, ({String locationId, String productId})>(
  (ref, k) => ref.read(stockStoreProvider).watchLine(_businessId(ref), k.locationId, k.productId),
);

/// This phone's movements not in the pulled balance yet.
final stockWaitingProvider = StreamProvider.autoDispose.family<List<StockMove>, ({String locationId, String productId})>(
  (ref, k) => ref.read(stockStoreProvider).watchWaiting(k.locationId, k.productId),
);

/// Products below zero and low at the chosen location, for Home (§3.4).
final stockFlagsProvider = StreamProvider.autoDispose<({int negative, int low})?>((ref) {
  final locationId = ref.watch(stockLocationProvider);
  if (locationId == null) return Stream.value(null);
  return ref.read(stockStoreProvider).watchFlags(_businessId(ref), locationId);
});

/// An adjustment reason in the person's language.
String reasonLabel(String reason, AppLocalizations l10n) => switch (reason) {
  'damaged' => l10n.reasonDamaged,
  'expired' => l10n.reasonExpired,
  'lost' => l10n.reasonLost,
  'own_use' => l10n.reasonOwnUse,
  'correction' => l10n.reasonCorrection,
  'found' => l10n.reasonFound,
  _ => l10n.reasonOther,
};

/// A movement's kind, and its reason for an adjustment.
String moveLabel(StockMove move, AppLocalizations l10n) => switch (move.kind) {
  'opening' => l10n.stockKindOpening,
  'count' => l10n.stockKindCount,
  'sale' => l10n.stockKindSale,
  'return' => l10n.stockKindReturn,
  _ => move.reason == null ? l10n.stockKindAdjustment : reasonLabel(move.reason!, l10n),
};
