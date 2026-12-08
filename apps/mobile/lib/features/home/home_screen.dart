import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/app_router.dart';
import '../../app/session/session_providers.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';

/// Placeholder home: the selected business, today's date in the chosen
/// calendar, a sample money figure, and the main action tiles (icon + short
/// label). The tiles are wired up in later slices.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final business = ref.watch(selectedBusinessProvider);
    final theme = Theme.of(context);

    final actions = [
      (Icons.point_of_sale, l10n.homeSell),
      (Icons.inventory_2, l10n.homeStock),
      (Icons.payments, l10n.homeMoney),
      (Icons.people, l10n.homeCustomers),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(business?.name ?? l10n.appTitle, key: const ValueKey('home-business-name')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.todayLabel} · ${settings.dateDisplay.format(DateTime.now())}',
                    key: const ValueKey('today-date'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.todaySales, style: theme.textTheme.bodyLarge),
                  Text(
                    l10n.moneyAmount(Money.format(0)),
                    style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final (icon, label) in actions)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 48, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(label, style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
