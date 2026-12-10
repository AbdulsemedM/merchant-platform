import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synclane/synclane.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/sync/business_transport.dart';
import '../../core/sync/classifier.dart';
import '../../core/sync/entities.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';

/// Settings → Sync (slice 2 spec §3.3): the state, when the business last
/// synced, what is waiting, what was not accepted (try again or discard),
/// and Sync now.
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
    final failed = [for (final o in operations) if (o.status.needsAttention) o];
    final waiting = [for (final o in operations) if (!o.status.needsAttention) o];

    final (icon, state) = switch (status) {
      _ when status.isSyncing => (Icons.sync, l10n.syncStateSyncing),
      _ when status.authenticationRequired && waiting.isNotEmpty => (
        Icons.login,
        l10n.syncSignInToSend(waiting.length, business.name),
      ),
      _ when status.isOnline == false => (Icons.cloud_off, l10n.syncStateOffline),
      _ when waiting.isEmpty && failed.isEmpty => (Icons.cloud_done_outlined, l10n.syncStateSynced),
      _ => (Icons.cloud_upload_outlined, l10n.syncWaiting(waiting.length)),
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
          if (failed.isNotEmpty) ...[
            _Header(l10n.syncFailedTitle),
            for (final o in failed) _OperationTile(operation: o, failed: true),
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

/// `10:42` today, else the date in the person's calendar and the time.
String _time(BuildContext context, WidgetRef ref, DateTime t) {
  final now = DateTime.now();
  final clock = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  if (t.year == now.year && t.month == now.month && t.day == now.day) return clock;
  return '${ref.read(appSettingsProvider).dateDisplay.format(t)} $clock';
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
    final reason = failed ? errorText(ApiException(operation.lastError?.httpStatus ?? 0, code ?? 'unknown', ''), l10n) : null;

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
    if (operation.entityName != SyncedEntity.locations) return l10n.syncOtherChange;
    final locations = ref.watch(locationsProvider).value ?? const [];
    final name = (operation.payload['name'] as String?) ??
        locations.where((l) => l.id == operation.entityId).firstOrNull?.name ??
        '';
    return operation.operationType == SyncOperationType.create ? l10n.syncAddLocation(name) : l10n.syncChangeLocation(name);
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
