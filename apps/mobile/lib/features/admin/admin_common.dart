import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';

/// The selected business's id; the admin screens are only reachable with one.
String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// Fresh from the server and saved; offline, the saved copy (if there is one).
final locationsProvider = FutureProvider.autoDispose<List<Location>>((ref) async {
  final business = ref.watch(selectedBusinessProvider)!;
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final cache = ref.read(identityCacheProvider);
  try {
    final locations = await ref.read(apiClientProvider).locations(business.id);
    if (userId != null) await cache.saveLocations(userId, business, locations);
    return locations;
  } on NetworkException {
    final cached = await cache.locations(business.id);
    if (cached.isEmpty) rethrow;
    return cached;
  }
});

final membersProvider = FutureProvider.autoDispose<List<Member>>(
  (ref) => ref.read(apiClientProvider).members(_businessId(ref)),
);

final devicesProvider = FutureProvider.autoDispose<List<Device>>(
  (ref) => ref.read(apiClientProvider).devices(_businessId(ref)),
);

String roleLabel(Role role, AppLocalizations l10n) => switch (role) {
  Role.owner => l10n.roleOwner,
  Role.manager => l10n.roleManager,
  Role.cashier => l10n.roleCashier,
  Role.storekeeper => l10n.roleStorekeeper,
};

String permissionLabel(String permission, AppLocalizations l10n) => switch (permission) {
  'sales.create' => l10n.permSalesCreate,
  'sales.discount' => l10n.permSalesDiscount,
  'prices.change' => l10n.permPricesChange,
  'costs.view' => l10n.permCostsView,
  'payments.customer_collect' => l10n.permPaymentsCustomerCollect,
  'payments.supplier_pay' => l10n.permPaymentsSupplierPay,
  'expenses.record' => l10n.permExpensesRecord,
  'stock.view' => l10n.permStockView,
  'stock.receive' => l10n.permStockReceive,
  'stock.adjust' => l10n.permStockAdjust,
  'stock.count' => l10n.permStockCount,
  'transfers.approve' => l10n.permTransfersApprove,
  'reports.location' => l10n.permReportsLocation,
  'reports.consolidated' => l10n.permReportsConsolidated,
  'employees.manage' => l10n.permEmployeesManage,
  'locations.manage' => l10n.permLocationsManage,
  'devices.manage' => l10n.permDevicesManage,
  'data.export' => l10n.permDataExport,
  _ => permission,
};

/// Loading spinner, an error with "try again", or [data].
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.onRetry, required this.data});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) => value.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (e, _) => ErrorRetry(error: e, onRetry: onRetry),
    data: data,
  );
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorText(error, l10n), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retryAction)),
          ],
        ),
      ),
    );
  }
}

/// A full-width save button that shows a spinner while [busy].
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.busy, required this.onPressed, required this.label});

  final bool busy;
  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    onPressed: busy ? null : onPressed,
    child: busy ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)) : Text(label),
  );
}

/// Asks before something that can't be undone from this screen.
Future<bool> confirm(BuildContext context, {required String title, required String message, required String action}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelAction)),
        FilledButton(
          key: const ValueKey('confirm-ok'),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}
