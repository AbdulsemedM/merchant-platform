import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';
import 'admin_common.dart';

/// Phones used in this business: when each was last used, by whom, and
/// removing one (slice 1 spec §3.5, §4.10).
class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  String? _removing;

  Future<void> _revoke(Device device) async {
    final l10n = AppLocalizations.of(context);
    final business = ref.read(selectedBusinessProvider)!;
    final ok = await confirm(
      context,
      title: l10n.removeDeviceTitle(device.code),
      message: l10n.removeDeviceConfirm(business.name),
      action: l10n.removeDeviceAction,
    );
    if (!ok || !mounted) return;
    setState(() => _removing = device.deviceId);
    try {
      await ref.read(apiClientProvider).revokeDevice(business.id, device.deviceId);
      ref.invalidate(devicesProvider);
    } on Exception catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final thisPhone = ref.watch(deviceIdProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.devicesTitle)),
      body: AsyncBody(
        value: ref.watch(devicesProvider),
        onRetry: () => ref.invalidate(devicesProvider),
        data: (devices) => RefreshIndicator(
          onRefresh: () => ref.refresh(devicesProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final d in devices)
                Card(
                  key: ValueKey('device-${d.deviceId}'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                      children: [
                        Icon(Icons.smartphone, color: d.revoked ? theme.disabledColor : theme.colorScheme.primary),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${d.code} · ${d.model ?? l10n.deviceUnknownModel}',
                                style: theme.textTheme.titleMedium?.copyWith(color: d.revoked ? theme.disabledColor : null),
                              ),
                              if (d.deviceId == thisPhone)
                                Text(l10n.deviceThisPhone, style: TextStyle(color: theme.colorScheme.primary)),
                              Text(
                                d.revokedAt != null
                                    ? l10n.deviceRemovedOn(dates.format(d.revokedAt!.toLocal()))
                                    : l10n.deviceLastUsed(dates.format(d.lastSeenAt.toLocal())),
                              ),
                              if (d.userNames.isNotEmpty) Text(l10n.deviceUsedBy(d.userNames.join(', '))),
                            ],
                          ),
                        ),
                        // Removing the phone in your hand would sign you out mid-task: do it from another phone.
                        if (!d.revoked && d.deviceId != thisPhone)
                          TextButton(
                            key: ValueKey('device-revoke-${d.deviceId}'),
                            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error, minimumSize: const Size(64, 48)),
                            onPressed: _removing == null ? () => _revoke(d) : null,
                            child: _removing == d.deviceId
                                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : Text(l10n.removeDeviceAction),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
