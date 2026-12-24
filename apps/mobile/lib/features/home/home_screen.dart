import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/app_router.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/models.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/money.dart';
import '../business/business_screens.dart';
import '../../l10n/app_localizations.dart';
import '../review/review_providers.dart';
import '../sales/sales_providers.dart';
import '../stock/stock_providers.dart';
import '../sync/sync_widgets.dart';

/// Home: the selected business, today's date in the chosen calendar, what this
/// phone sold today, and the main action tiles (icon + short label). Tiles
/// of later slices say "coming soon".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final business = ref.watch(selectedBusinessProvider);
    // Checks the person still belongs (and this phone isn't revoked) each time
    // a business opens; if not, the selection clears and the router moves on.
    ref.watch(accessProvider);
    final theme = Theme.of(context);
    // Products below zero and low at the chosen location (slice 4 spec §3.4).
    final flags = ref.watch(stockFlagsProvider).value;
    // What was held back for the owner (slice 5 spec §3.6).
    final toReview = watchHeld(ref)?.value?.total ?? 0;
    final now = DateTime.now();
    final sold = business == null ? null : ref.watch(soldTodayProvider(DateTime(now.year, now.month, now.day))).value;

    // A null route is a later slice: it says "coming soon".
    final actions = <(String, IconData, String, String?)>[
      ('sell', Icons.point_of_sale, l10n.homeSell, Routes.sell),
      ('sales', Icons.receipt_long, l10n.homeSales, Routes.sales),
      ('products', Icons.sell, l10n.homeProducts, Routes.products),
      ('stock', Icons.inventory_2, l10n.homeStock, Routes.stock),
      ('money', Icons.payments, l10n.homeMoney, null),
      ('customers', Icons.people, l10n.homeCustomers, Routes.customers),
    ];

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          key: const ValueKey('home-switch-business'),
          onTap: () => showBusinessSwitcher(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(business?.name ?? l10n.appTitle, key: const ValueKey('home-business-name'))),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('home-lock'),
            icon: const Icon(Icons.lock_outline),
            tooltip: l10n.lockAction,
            onPressed: () => ref.read(accountsProvider.notifier).lock(),
          ),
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
          const SyncIndicator(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.todayLabel} · ${settings.dateDisplay.format(now)}',
                    key: const ValueKey('today-date'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.todaySales, style: theme.textTheme.bodyLarge),
                  Text(
                    key: const ValueKey('sold-today'),
                    l10n.moneyAmount(Money.format(sold ?? 0)),
                    style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          if (toReview > 0) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                key: const ValueKey('home-review'),
                leading: Icon(Icons.rule, color: Colors.orange.shade800),
                title: Text(l10n.homeReview(toReview)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.review),
              ),
            ),
          ],
          if (flags != null && (flags.negative > 0 || flags.low > 0)) ...[
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  if (flags.negative > 0)
                    ListTile(
                      key: const ValueKey('home-stock-negative'),
                      leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
                      title: Text(l10n.homeStockNegative(flags.negative)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.stock, extra: StockFilter.negative),
                    ),
                  if (flags.low > 0)
                    ListTile(
                      key: const ValueKey('home-stock-low'),
                      leading: Icon(Icons.warning_amber, color: Colors.orange.shade800),
                      title: Text(l10n.homeStockLow(flags.low)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.stock, extra: StockFilter.low),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final (key, icon, label, route) in actions)
                Card(
                  key: ValueKey('home-$key'),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: route != null
                        ? () => context.push(route)
                        : () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 48, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        // One line, smaller when a long word and large text need more.
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: theme.textTheme.titleLarge)),
                        ),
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

/// A bottom sheet with the person's businesses; tapping one switches to it.
Future<void> showBusinessSwitcher(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => const _BusinessSwitcher(),
);

class _BusinessSwitcher extends ConsumerWidget {
  const _BusinessSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(selectedBusinessProvider);
    final mine = ref.watch(myBusinessesProvider);

    void pick(BusinessSummary business) {
      Navigator.of(context).pop();
      ref.read(selectedBusinessProvider.notifier).select(business);
    }

    return SafeArea(
      child: mine.when(
        loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        // Offline: switching needs the list; the full business screen explains the error.
        error: (_, _) => ListTile(
          leading: const Icon(Icons.swap_horiz),
          title: Text(l10n.switchBusinessAction),
          onTap: () {
            Navigator.of(context).pop();
            ref.read(selectedBusinessProvider.notifier).clear();
          },
        ),
        data: (data) => ListView(
          shrinkWrap: true,
          children: [
            for (final b in data.businesses)
              ListTile(
                key: ValueKey('switch-to-${b.id}'),
                leading: const Icon(Icons.storefront),
                title: Text(b.name),
                // Work queued for a business sends only while it is selected (slice 2 spec §4.12).
                subtitle: switch (ref.watch(unsentCountProvider(b.id)).value) {
                  final count? when count > 0 => Text(l10n.switcherUnsent(count), key: ValueKey('unsent-${b.id}')),
                  _ => null,
                },
                trailing: b.id == current?.id ? const Icon(Icons.check) : null,
                onTap: () => pick(b),
              ),
            const Divider(),
            ListTile(
              key: const ValueKey('switch-more'),
              leading: const Icon(Icons.add_business),
              title: Text(l10n.switchBusinessAction),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(selectedBusinessProvider.notifier).clear();
              },
            ),
          ],
        ),
      ),
    );
  }
}
