import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../core/utils/date_display.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _SectionHeader(l10n.languageLabel),
          RadioGroup<String>(
            groupValue: settings.locale.languageCode,
            onChanged: (code) => code == null ? null : controller.setLanguage(code),
            child: Column(
              children: [
                for (final entry in supportedLanguages.entries)
                  RadioListTile<String>(value: entry.key, title: Text(entry.value)),
              ],
            ),
          ),
          const Divider(),
          _SectionHeader(l10n.calendarLabel),
          RadioGroup<CalendarSystem>(
            groupValue: settings.calendar,
            onChanged: (c) => c == null ? null : controller.setCalendar(c),
            child: Column(
              children: [
                RadioListTile(
                  key: const ValueKey('calendar-ethiopian'),
                  value: CalendarSystem.ethiopian,
                  title: Text(l10n.calendarEthiopian),
                ),
                RadioListTile(
                  key: const ValueKey('calendar-gregorian'),
                  value: CalendarSystem.gregorian,
                  title: Text(l10n.calendarGregorian),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${l10n.todayLabel}: ${settings.dateDisplay.format(DateTime.now())}',
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (ref.watch(sessionProvider) != null) ...[
            // Each link shows only to people the server would let in (spec §5).
            if (access != null &&
                (access.can('locations.manage') || access.can('employees.manage') || access.can('devices.manage'))) ...[
              const Divider(),
              _SectionHeader(ref.watch(selectedBusinessProvider)?.name ?? ''),
              if (access.can('locations.manage'))
                _Link(key: const ValueKey('settings-locations'), icon: Icons.storefront, label: l10n.locationsTitle, route: Routes.locations),
              if (access.can('employees.manage'))
                _Link(key: const ValueKey('settings-employees'), icon: Icons.people, label: l10n.employeesTitle, route: Routes.employees),
              if (access.can('devices.manage'))
                _Link(key: const ValueKey('settings-devices'), icon: Icons.smartphone, label: l10n.devicesTitle, route: Routes.devices),
            ],
            const Divider(),
            _Link(key: const ValueKey('settings-change-pin'), icon: Icons.pin, label: l10n.changePinAction, route: Routes.changePin),
            const _BiometricSwitch(),
            ListTile(
              key: const ValueKey('switch-business'),
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.switchBusinessAction),
              // Clearing the selection sends the router to the business list.
              onTap: () => ref.read(selectedBusinessProvider.notifier).clear(),
            ),
            ListTile(
              key: const ValueKey('sign-out'),
              leading: const Icon(Icons.logout),
              title: Text(l10n.signOutAction),
              onTap: () => ref.read(accountsProvider.notifier).signOut(),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Unlock with fingerprint" for the person using the app. Only for owners
/// of a business on this phone, and hidden when the phone has no biometric saved. Turning it on warns that every fingerprint
/// saved on the phone will open this account, then needs a matching one.
class _BiometricSwitch extends ConsumerStatefulWidget {
  const _BiometricSwitch();

  @override
  ConsumerState<_BiometricSwitch> createState() => _BiometricSwitchState();
}

class _BiometricSwitchState extends ConsumerState<_BiometricSwitch> {
  bool? _available;
  bool _enabled = false;
  bool _busy = false;

  String get _userId => ref.read(accountsProvider).activeUserId!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Owners only (see LockScreen): fingerprints are the phone's, not the person's.
    final owner = await ref.read(identityCacheProvider).isOwnerAnywhere(_userId);
    final available = owner && await ref.read(biometricsProvider).available();
    final enabled = await ref.read(pinVaultProvider).biometricEnabled(_userId);
    if (!mounted) return;
    setState(() {
      _available = available;
      _enabled = enabled;
    });
  }

  Future<void> _toggle(bool on) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (on) {
        final agreed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.biometricWarningTitle),
            content: Text(l10n.biometricWarning),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
              FilledButton(
                key: const ValueKey('biometric-confirm'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.turnOnAction),
              ),
            ],
          ),
        );
        if (agreed != true || !mounted) return;
        final user = ref.read(sessionProvider)!.user;
        final name = user.name ?? user.email;
        if (!await ref.read(biometricsProvider).authenticate(l10n.biometricReason(name))) return;
      }
      await ref.read(pinVaultProvider).setBiometric(_userId, enabled: on);
      if (mounted) setState(() => _enabled = on);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_available != true) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return SwitchListTile(
      key: const ValueKey('settings-biometric'),
      secondary: const Icon(Icons.fingerprint),
      title: Text(l10n.biometricUnlockLabel),
      subtitle: Text(l10n.biometricUnlockHelper),
      value: _enabled,
      onChanged: _busy ? null : _toggle,
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({super.key, required this.icon, required this.label, required this.route});

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.push(route),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
