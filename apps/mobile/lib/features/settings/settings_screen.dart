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
