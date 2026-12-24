import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/utils/date_display.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import '../sync/sync_widgets.dart';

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
                (access.can('locations.manage') ||
                    access.can('employees.manage') ||
                    access.can('devices.manage') ||
                    access.canManageProducts ||
                    access.canManagePricing)) ...[
              const Divider(),
              _SectionHeader(ref.watch(selectedBusinessProvider)?.name ?? ''),
              if (access.isOwner)
                _Link(
                  key: const ValueKey('settings-business'),
                  icon: Icons.badge_outlined,
                  label: l10n.businessDetailsTitle,
                  route: Routes.businessDetails,
                ),
              if (access.can('locations.manage'))
                _Link(key: const ValueKey('settings-locations'), icon: Icons.storefront, label: l10n.locationsTitle, route: Routes.locations),
              if (access.can('employees.manage'))
                _Link(key: const ValueKey('settings-employees'), icon: Icons.people, label: l10n.employeesTitle, route: Routes.employees),
              if (access.can('devices.manage'))
                _Link(key: const ValueKey('settings-devices'), icon: Icons.smartphone, label: l10n.devicesTitle, route: Routes.devices),
              if (access.canManageProducts)
                _Link(key: const ValueKey('settings-categories'), icon: Icons.category, label: l10n.categoriesTitle, route: Routes.categories),
              if (access.canManagePricing) ...[
                _Link(key: const ValueKey('settings-price-levels'), icon: Icons.layers, label: l10n.priceLevelsTitle, route: Routes.priceLevels),
                _Link(key: const ValueKey('settings-prices-tax'), icon: Icons.percent, label: l10n.pricesTaxTitle, route: Routes.pricesTax),
              ],
              if (access.isOwner) _LockAfterTile(minutes: access.lockAfterMinutes),
            ],
            const Divider(),
            _Link(key: const ValueKey('settings-sync'), icon: Icons.sync, label: l10n.settingsSync, route: Routes.sync),
            _Link(key: const ValueKey('settings-change-pin'), icon: Icons.pin, label: l10n.changePinAction, route: Routes.changePin),
            _Link(
              key: const ValueKey('settings-change-password'),
              icon: Icons.password,
              label: l10n.changePasswordAction,
              route: Routes.changePassword,
            ),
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
              onTap: () => signOutAfterWarning(context, ref),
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

/// The business's lock time, for owners (slice 1 spec §3.3). Changing it
/// needs a connection; every phone picks it up the next time it opens the
/// business online.
class _LockAfterTile extends ConsumerStatefulWidget {
  const _LockAfterTile({required this.minutes});

  final int minutes;

  @override
  ConsumerState<_LockAfterTile> createState() => _LockAfterTileState();
}

class _LockAfterTileState extends ConsumerState<_LockAfterTile> {
  static const _choices = [1, 2, 5, 10, 15, 30];
  bool _busy = false;

  Future<void> _choose() async {
    final l10n = AppLocalizations.of(context);
    final choices = {..._choices, widget.minutes}.toList()..sort();
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.lockAfterLabel),
        children: [
          RadioGroup<int>(
            groupValue: widget.minutes,
            onChanged: (m) => Navigator.of(context).pop(m),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final m in choices)
                  RadioListTile<int>(key: ValueKey('lock-after-$m'), value: m, title: Text(l10n.lockAfterMinutes(m))),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null || picked == widget.minutes || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).setLockAfter(ref.read(selectedBusinessProvider)!.id, picked);
      // Reloads access, which carries the new time to the auto-lock and the cache.
      ref.invalidate(accessProvider);
    } on Exception catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const ValueKey('settings-lock-after'),
      leading: const Icon(Icons.timer_outlined),
      title: Text(l10n.lockAfterLabel),
      subtitle: Text(l10n.lockAfterMinutes(widget.minutes)),
      trailing: _busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
      onTap: _busy ? null : _choose,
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
