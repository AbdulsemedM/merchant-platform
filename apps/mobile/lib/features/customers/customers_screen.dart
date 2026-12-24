import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/customers/customers.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../stock/stock_widgets.dart';
import 'customer_form_screen.dart';
import 'customer_providers.dart';
import 'customer_screen.dart';

/// Customers (slice 6 spec §3.3): who owes, largest first, with the total;
/// everyone else under **All**.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> with CustomerPaging {
  final _search = TextEditingController();
  CustomerFilter _filter = CustomerFilter.owing;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(String id) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomerScreen(customerId: id)));

  Future<void> _add() async {
    final id = await Navigator.of(context).push(MaterialPageRoute<String>(builder: (_) => CustomerFormScreen(suggestion: _search.text)));
    if (id != null && mounted) _open(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(knownAccessProvider);
    if (access == null || !access.canSeeCustomers) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.homeCustomers)),
        body: Center(
          child: access == null
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.customersNotAllowed, key: const ValueKey('customers-not-allowed'), textAlign: TextAlign.center),
                ),
        ),
      );
    }
    final text = _search.text.trim();
    final customers = pagedCustomers(text: text, filter: _filter);
    final total = ref.watch(totalOwedProvider).value ?? 0;
    final pulledAt = ref.watch(customersPulledAtProvider(ref.watch(selectedBusinessProvider)!.id));
    final filters = [
      (CustomerFilter.owing, l10n.customersOwing),
      (CustomerFilter.all, l10n.categoryAll),
      if (access.canManageCustomers) (CustomerFilter.archived, l10n.productsShowArchived),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeCustomers)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('customer-add'),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l10n.customerAdd),
        onPressed: _add,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                Text(l10n.customersTotalOwed, style: theme.textTheme.bodyLarge),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.moneyAmount(Money.format(total)),
                    key: const ValueKey('customers-total'),
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  pulledAt == null ? l10n.stockNeverSynced : l10n.stockUpdatedAt(agoText(pulledAt, l10n)),
                  key: const ValueKey('customers-freshness'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: CustomerSearchField(controller: _search, onChanged: () => setState(() {})),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (filter, label) in filters)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      key: ValueKey('customers-${filter.name}'),
                      label: Text(label),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: customers,
              onRetry: () => ref.invalidate(customersProvider),
              data: (list) => list.isEmpty
                  ? Center(
                      child: Text(
                        text.isNotEmpty
                            ? l10n.customersNoMatch
                            : _filter == CustomerFilter.owing
                            ? l10n.customersNoneOwe
                            : l10n.customersEmpty,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.read(syncServiceProvider).syncNow(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          showingCustomer(i, list.length);
                          return CustomerTile(list[i], onTap: () => _open(list[i].id));
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Finds a customer by name or phone number.
class CustomerSearchField extends StatelessWidget {
  const CustomerSearchField({super.key, required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: const ValueKey('customers-search'),
      controller: controller,
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: l10n.customersSearchHint,
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                tooltip: l10n.searchClear,
                onPressed: () {
                  controller.clear();
                  onChanged();
                },
              ),
      ),
    );
  }
}

/// A customer in a list: name, phone, what they owe and when they last paid.
class CustomerTile extends ConsumerWidget {
  const CustomerTile(this.customer, {super.key, required this.onTap});

  final Customer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final c = customer;
    return Card(
      child: ListTile(
        key: ValueKey('customer-${c.id}'),
        title: Text(c.name, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(owedText(c.owedSantim, l10n), style: owedStyle(theme.textTheme.titleSmall, c.owedSantim, theme)),
            Text(
              [
                ?c.phone,
                if (c.lastPaidAt case final at?) l10n.customerLastPaid(dates.format(at)) else if (c.owedSantim > 0) l10n.customerNeverPaid,
                if (c.archived) l10n.productsShowArchived,
              ].join(' · '),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// A debt stands out; paid ahead or nothing doesn't.
TextStyle? owedStyle(TextStyle? style, int santim, ThemeData theme) =>
    style?.copyWith(fontWeight: FontWeight.w700, color: santim > 0 ? theme.colorScheme.error : theme.colorScheme.primary);
