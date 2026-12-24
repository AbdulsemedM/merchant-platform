import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/review/held_command.dart';
import '../../core/sync/entities.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import '../customers/customer_providers.dart';

/// Per person and business, so nobody sees what was read for someone else.
final _heldProvider = FutureProvider.autoDispose.family<HeldCommands, ({String userId, String businessId})>((ref, k) {
  // Read again after each sync: that is when this phone's own arrive, and
  // when the connection is back. Listened to, not watched: Home is paused
  // under other screens, and replaying a watched change as it comes back
  // would mark widgets while they build.
  final status = ref.read(syncServiceProvider).status;
  final last = status.value.lastCompletedAt;
  void update() {
    if (status.value.lastCompletedAt != last) ref.invalidateSelf();
  }

  status.addListener(update);
  ref.onDispose(() => status.removeListener(update));
  return ref.read(apiClientProvider).heldCommands(k.businessId);
});

/// What waits for the owner's decision (slice 5 spec §3.6), online only;
/// null for everyone else. For a widget's build.
AsyncValue<HeldCommands>? watchHeld(WidgetRef ref) {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final businessId = ref.watch(selectedBusinessProvider.select((b) => b?.id));
  final owner = ref.watch(knownAccessProvider.select((a) => a?.isOwner ?? false));
  if (userId == null || businessId == null || !owner) return null;
  return ref.watch(_heldProvider((userId: userId, businessId: businessId)));
}

/// Reads what waits again.
void refreshHeld(WidgetRef ref) => ref.invalidate(_heldProvider);

/// A product as this phone has it, archived or not.
final reviewProductProvider = FutureProvider.autoDispose.family<Product?, String>((ref, id) => ref.read(catalogStoreProvider).product(id));

/// "Sale ME-D02-000014".
String heldTitle(HeldCommand held, AppLocalizations l10n) => switch (held.entity) {
  SyncedEntity.sales => l10n.syncSale(held.body['number'] as String? ?? ''),
  SyncedEntity.saleReturns => l10n.syncSaleReturn(held.body['number'] as String? ?? ''),
  SyncedEntity.stockCounts => l10n.syncStockCount((held.body['lines'] as List? ?? const []).length),
  SyncedEntity.stockMovements when held.body['kind'] == 'opening' => l10n.stockKindOpening,
  SyncedEntity.stockMovements => l10n.stockKindAdjustment,
  SyncedEntity.customerPayments => l10n.customerPaymentNumber(held.body['number'] as String? ?? ''),
  SyncedEntity.customerEntries => switch (held.customerEntry) {
    final entry? => entryLabel(entry, l10n),
    null => l10n.syncOtherChange,
  },
  _ => l10n.syncOtherChange,
};

/// Why the server didn't record it, for the owner.
String heldReason(HeldCommand held, AppLocalizations l10n) {
  final person = held.actorName ?? l10n.syncSomeoneSignedOut;
  return switch (held.reason) {
    'actor_deactivated' => l10n.reviewDeactivated(person),
    'permission_denied' when held.missingPermission == 'sales.discount' => l10n.reviewNoDiscount(person),
    'permission_denied' when held.missingPermission == 'sales.credit' => l10n.reviewNoCredit(person),
    'permission_denied' => l10n.reviewNoPermission(person),
    'return_exceeds_sale' => l10n.reviewExceeds,
    'sale_quarantined' => l10n.reviewSaleHeld,
    _ => l10n.reviewOtherReason,
  };
}
