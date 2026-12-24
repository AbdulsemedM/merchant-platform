import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';

/// Syncs while the app's widgets are on screen (slice 2 spec §4.10).
class SyncLifecycle extends ConsumerStatefulWidget {
  const SyncLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SyncLifecycle> createState() => _SyncLifecycleState();
}

class _SyncLifecycleState extends ConsumerState<SyncLifecycle> {
  late final _sync = ref.read(syncServiceProvider);

  @override
  void initState() {
    super.initState();
    _sync.start();
  }

  @override
  void dispose() {
    _sync.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows what sync wants the person to know (slice 2 spec §9), wherever they are.
class SyncNotices extends ConsumerWidget {
  const SyncNotices({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(syncNoticeProvider, (_, notice) {
      if (notice == null) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          key: const ValueKey('sync-notice'),
          content: Text(switch (notice) {
            SyncNotice(:final unit?, :final level?) =>
              l10n.syncPriceConflictNotice(notice.name, unitLabel(unit, l10n), levelLabel(level, l10n)),
            SyncNotice(:final level?) => l10n.syncConflictNotice(levelLabel(level, l10n)),
            _ => l10n.syncConflictNotice(notice.name),
          }),
          duration: const Duration(seconds: 8),
        ),
      );
      ref.read(syncNoticeProvider.notifier).dismiss();
    });
    return child;
  }
}

/// Home's sync indicator (slice 2 spec §8): nothing when everything is sent,
/// how many changes are waiting, or a warning when one needs the person
/// (refused, or changed by someone else too) or nobody can send them. Opens the sync screen.
class SyncIndicator extends ConsumerWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(syncStatusProvider);
    final failed = status.failedOperations;
    final waiting = status.pendingOperations;
    if (failed == 0 && waiting == 0) return const SizedBox.shrink();

    final business = ref.watch(selectedBusinessProvider)?.name ?? '';
    final (icon, text, color) = switch (status) {
      _ when failed > 0 => (Icons.error_outline, l10n.syncAttention(failed), theme.colorScheme.error),
      _ when status.authenticationRequired => (Icons.login, l10n.syncSignInToSend(waiting, business), theme.colorScheme.error),
      _ => (Icons.cloud_upload_outlined, l10n.syncWaiting(waiting), theme.colorScheme.primary),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: ListTile(
          key: const ValueKey('sync-indicator'),
          leading: Icon(icon, color: color),
          title: Text(text),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Routes.sync),
        ),
      ),
    );
  }
}

/// Signs the person using the app out, after the warning about unsent work.
Future<void> signOutAfterWarning(BuildContext context, WidgetRef ref) async {
  final userId = ref.read(accountsProvider).activeUserId;
  if (userId == null) return;
  if (await confirmUnsentWork(context, ref, userId)) await ref.read(accountsProvider.notifier).signOut();
}

/// Before [userId] leaves this phone (signing out, forgot PIN): says how
/// many changes made here for their businesses haven't been sent, and asks
/// first (slice 2 spec §3.5). True when there are none or the person goes on.
Future<bool> confirmUnsentWork(BuildContext context, WidgetRef ref, String userId) async {
  final businesses = await ref.read(identityCacheProvider).businesses(userId);
  final sync = ref.read(syncServiceProvider);
  var count = 0;
  final names = <String>[];
  for (final b in businesses) {
    final unsent = await sync.unsent(b.id);
    if (unsent == 0) continue;
    count += unsent;
    names.add(b.name);
  }
  if (count == 0) return true;
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.unsentWarningTitle),
      content: Text(l10n.unsentWarning(count, names.join(', ')), key: const ValueKey('unsent-warning')),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
        TextButton(
          key: const ValueKey('unsent-continue'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.continueAction),
        ),
      ],
    ),
  );
  return go ?? false;
}
