import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synclane/synclane.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/catalog/catalog.dart';
import '../../core/sync/business_transport.dart';
import '../../core/sync/classifier.dart';
import '../../core/sync/customer_sync.dart' show changedByBoth;
import '../../core/sync/entities.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';

/// Settings → Sync (slice 2 spec §3.3): the state, when the business last
/// synced, what is waiting, what two people changed (choose which stays),
/// what was not accepted (try again or discard), and Sync now.
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(syncStatusProvider);
    final business = ref.watch(selectedBusinessProvider);
    if (business == null) return Scaffold(appBar: AppBar(title: Text(l10n.syncTitle)));
    final operations = ref.watch(waitingOperationsProvider(business.id)).value ?? const <SyncOperation>[];
    final attention = [for (final o in operations) if (o.status.needsAttention) o];
    final choices = [for (final o in attention) if (_isChoice(o)) o];
    final refused = [for (final o in attention) if (!_isChoice(o)) o];
    final waiting = [for (final o in operations) if (!o.status.needsAttention) o];

    final (icon, state) = switch (status) {
      _ when status.isSyncing => (Icons.sync, l10n.syncStateSyncing),
      _ when status.authenticationRequired && waiting.isNotEmpty => (
        Icons.login,
        l10n.syncSignInToSend(waiting.length, business.name),
      ),
      _ when status.isOnline == false => (Icons.cloud_off, l10n.syncStateOffline),
      _ when waiting.isNotEmpty => (Icons.cloud_upload_outlined, l10n.syncWaiting(waiting.length)),
      _ when attention.isNotEmpty => (Icons.error_outline, l10n.syncAttention(attention.length)),
      _ => (Icons.cloud_done_outlined, l10n.syncStateSynced),
    };
    final last = status.lastCompletedAt?.toLocal();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: Icon(icon, color: theme.colorScheme.primary),
            title: Text(state, key: const ValueKey('sync-state')),
            subtitle: Text(
              last == null ? l10n.syncNever : l10n.syncLastSynced(_time(context, ref, last)),
              key: const ValueKey('sync-last'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FilledButton.icon(
              key: const ValueKey('sync-now'),
              icon: const Icon(Icons.sync),
              label: Text(l10n.syncNowAction),
              onPressed: status.isSyncing ? null : () => ref.read(syncServiceProvider).syncNow(),
            ),
          ),
          if (choices.isNotEmpty) ...[
            _Header(l10n.syncChooseTitle),
            for (final o in choices) _ConflictTile(key: ValueKey('sync-conflict-${o.id}'), operation: o),
          ],
          if (refused.isNotEmpty) ...[
            _Header(l10n.syncFailedTitle),
            for (final o in refused) _OperationTile(operation: o, failed: true),
          ],
          if (waiting.isNotEmpty) ...[
            _Header(l10n.syncWaitingTitle),
            for (final o in waiting) _OperationTile(operation: o, failed: false),
          ],
        ],
      ),
    );
  }
}

/// Only customers are asked about; other records take the server's version by themselves.
bool _isChoice(SyncOperation o) => o.status == SyncOperationStatus.conflict && o.entityName == SyncedEntity.customers;

/// `10:42` today, else the date in the person's calendar and the time.
String _time(BuildContext context, WidgetRef ref, DateTime t) {
  final now = DateTime.now();
  final dates = ref.read(appSettingsProvider).dateDisplay;
  if (t.year == now.year && t.month == now.month && t.day == now.day) return dates.time(t);
  return '${dates.format(t)} ${dates.time(t)}';
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _OperationTile extends ConsumerWidget {
  const _OperationTile({required this.operation, required this.failed});

  final SyncOperation operation;
  final bool failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sync = ref.read(syncServiceProvider);
    final actor = operation.payload[actorKey];
    final person = ref.watch(accountsProvider).sessions[actor]?.user.name ?? l10n.syncSomeoneSignedOut;
    final made = l10n.syncMadeBy(person, _time(context, ref, operation.createdAt.toLocal()));
    final code = apiErrorCode(operation.lastError);
    final reason = failed
        ? refusalText(ApiException(operation.lastError?.httpStatus ?? 0, code ?? 'unknown', ''), operation.entityName, l10n)
        : null;

    return Card(
      key: ValueKey('sync-op-${operation.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text(_describe(ref, l10n)),
              subtitle: Text([made, ?reason].join('\n')),
              isThreeLine: reason != null,
              leading: Icon(
                failed ? Icons.error_outline : Icons.schedule,
                color: failed ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (failed)
              OverflowBar(
                alignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: ValueKey('sync-discard-${operation.id}'),
                    onPressed: () async {
                      if (await _confirmDiscard(context, l10n)) await sync.discard(operation);
                    },
                    child: Text(l10n.syncDiscardAction),
                  ),
                  if (operation.status == SyncOperationStatus.rejected)
                    TextButton(
                      key: ValueKey('sync-retry-${operation.id}'),
                      onPressed: () => sync.retry(operation.id),
                      child: Text(l10n.retryAction),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// "Add location Merkato shop", in plain words.
  String _describe(WidgetRef ref, AppLocalizations l10n) {
    final create = operation.operationType == SyncOperationType.create;
    final typed = operation.payload['name'] as String?;
    switch (operation.entityName) {
      case SyncedEntity.locations:
        final locations = ref.watch(locationsProvider).value ?? const [];
        final name = typed ?? locations.where((l) => l.id == operation.entityId).firstOrNull?.name ?? '';
        return create ? l10n.syncAddLocation(name) : l10n.syncChangeLocation(name);
      case SyncedEntity.products:
        final name = typed ?? ref.watch(_catalogNameProvider((SyncedEntity.products, operation.entityId))).value?.name ?? '';
        return create ? l10n.syncAddProduct(name) : l10n.syncChangeProduct(name);
      case SyncedEntity.categories:
        final name = typed ?? ref.watch(_catalogNameProvider((SyncedEntity.categories, operation.entityId))).value?.name ?? '';
        return create ? l10n.syncAddCategory(name) : l10n.syncChangeCategory(name);
      case SyncedEntity.priceLevels:
        final level = ref.watch(_catalogNameProvider((SyncedEntity.priceLevels, operation.entityId))).value?.level;
        final name = typed ?? (level == null ? '' : levelLabel(level, l10n));
        return create ? l10n.syncAddPriceLevel(name) : l10n.syncChangePriceLevel(name);
      case SyncedEntity.prices:
        final productId = operation.payload[productKey] as String?;
        final name = productId == null ? '' : ref.watch(_catalogNameProvider((SyncedEntity.products, productId))).value?.name ?? '';
        return l10n.syncSetPrice(name);
      case SyncedEntity.stockMovements:
        final productId = operation.payload['productId'] as String?;
        final name = productId == null ? '' : ref.watch(_catalogNameProvider((SyncedEntity.products, productId))).value?.name ?? '';
        return operation.payload['kind'] == 'opening' ? l10n.syncStockOpening(name) : l10n.syncStockAdjust(name);
      case SyncedEntity.stockCounts:
        return l10n.syncStockCount(((operation.payload['lines'] as List<Object?>?) ?? const []).length);
      case SyncedEntity.sales:
        return l10n.syncSale(operation.payload['number'] as String? ?? '');
      case SyncedEntity.saleReturns:
        return l10n.syncSaleReturn(operation.payload['number'] as String? ?? '');
      case SyncedEntity.customers:
        final name = typed ?? ref.watch(_catalogNameProvider((SyncedEntity.customers, operation.entityId))).value?.name ?? '';
        return create ? l10n.syncAddCustomer(name) : l10n.syncChangeCustomer(name);
      case SyncedEntity.customerPayments:
        return l10n.customerPaymentNumber(operation.payload['number'] as String? ?? '');
      case SyncedEntity.customerEntries:
        final name = ref.watch(_catalogNameProvider((SyncedEntity.customers, operation.payload['customerId'] as String? ?? ''))).value?.name ?? '';
        return operation.payload['kind'] == 'opening' ? l10n.syncDebtOpening(name) : l10n.syncDebtCorrect(name);
      default:
        return l10n.syncOtherChange;
    }
  }

  Future<bool> _confirmDiscard(BuildContext context, AppLocalizations l10n) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l10n.syncDiscardConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
            TextButton(
              key: const ValueKey('sync-discard-confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.syncDiscardAction),
            ),
          ],
        ),
      ) ??
      false;
}

/// The server's version a waiting change ran into.
final _conflictProvider = FutureProvider.autoDispose.family<SyncConflict?, String>(
  (ref, operationId) => ref.read(syncServiceProvider).conflict(operationId),
);

/// Two people changed the same detail of a customer (slice 6 spec §3.7):
/// shows both, and asks which stays.
class _ConflictTile extends ConsumerStatefulWidget {
  const _ConflictTile({super.key, required this.operation});

  final SyncOperation operation;

  @override
  ConsumerState<_ConflictTile> createState() => _ConflictTileState();
}

class _ConflictTileState extends ConsumerState<_ConflictTile> {
  bool _busy = false;

  Future<void> _settle({required bool keepMine}) async {
    setState(() => _busy = true);
    await ref.read(syncServiceProvider).settle(widget.operation, keepMine: keepMine);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final conflict = ref.watch(_conflictProvider(widget.operation.id)).value;
    if (conflict == null) return const SizedBox.shrink();
    String shown(String field, Object? value) => switch (value) {
      null => l10n.conflictNothing,
      final int santim when field == 'creditLimitSantim' => l10n.moneyAmount(Money.format(santim)),
      _ => '$value',
    };
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.conflictAsk(conflict.remoteData?['name'] as String? ?? ''), style: theme.textTheme.titleMedium),
            for (final MapEntry(key: field, value: change) in changedByBoth(widget.operation, conflict).entries) ...[
              const SizedBox(height: 12),
              Text(switch (field) {
                'phone' => l10n.conflictPhone,
                'note' => l10n.conflictNote,
                'creditLimitSantim' => l10n.conflictLimit,
                _ => l10n.customerNameLabel,
              }, style: theme.textTheme.titleSmall),
              Text(l10n.conflictMine(shown(field, change.mine))),
              Text(l10n.conflictTheirs(shown(field, change.theirs))),
            ],
            const SizedBox(height: 8),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  key: const ValueKey('conflict-theirs'),
                  onPressed: _busy ? null : () => _settle(keepMine: false),
                  child: Text(l10n.conflictKeepTheirs),
                ),
                TextButton(
                  key: const ValueKey('conflict-mine'),
                  onPressed: _busy ? null : () => _settle(keepMine: true),
                  child: Text(l10n.conflictKeepMine),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The name of a catalog record or customer on this phone, for describing a waiting change.
final _catalogNameProvider = FutureProvider.autoDispose.family<({String? name, PriceLevel? level}), (String, String)>((ref, key) async {
  final db = ref.watch(appDatabaseProvider);
  final (entity, id) = key;
  switch (entity) {
    case SyncedEntity.products:
      final row = await (db.select(db.cachedProducts)..where((p) => p.id.equals(id))).getSingleOrNull();
      return (name: row?.name, level: null);
    case SyncedEntity.categories:
      final row = await (db.select(db.cachedCategories)..where((c) => c.id.equals(id))).getSingleOrNull();
      return (name: row?.name, level: null);
    case SyncedEntity.priceLevels:
      final row = await (db.select(db.cachedPriceLevels)..where((l) => l.id.equals(id))).getSingleOrNull();
      return (name: row?.name, level: row == null ? null : PriceLevel(id: row.id, key: row.levelKey, name: row.name, version: row.version));
    case SyncedEntity.customers:
      final row = await (db.select(db.cachedCustomers)..where((c) => c.id.equals(id))).getSingleOrNull();
      return (name: row?.name, level: null);
    default:
      return (name: null, level: null);
  }
});
