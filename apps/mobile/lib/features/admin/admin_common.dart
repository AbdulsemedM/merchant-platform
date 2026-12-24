import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';

/// The selected business's id; the admin screens are only reachable with one.
String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// The selected business's locations on this phone: the synced copy, with
/// changes made here shown at once, before they are sent (slice 2 spec §3.1).
final locationsProvider = StreamProvider.autoDispose<List<Location>>(
  (ref) => ref.read(identityCacheProvider).watchLocations(_businessId(ref)),
);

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
  'sales.return' => l10n.permSalesReturn,
  'sales.credit' => l10n.permSalesCredit,
  'prices.change' => l10n.permPricesChange,
  'products.manage' => l10n.permProductsManage,
  'costs.view' => l10n.permCostsView,
  'payments.customer_collect' => l10n.permPaymentsCustomerCollect,
  'customers.manage' => l10n.permCustomersManage,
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

/// An amount at the end of a list row. Millions in large text get smaller
/// rather than push the row's text out.
class TileAmount extends StatelessWidget {
  const TileAmount(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.35),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    ),
  );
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

/// Asks why, before something is done for good. Answers the reason, or null
/// when the person changes their mind ([keep], or Cancel).
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String message,
  required String missing,
  required String action,
  required Key actionKey,
  String? keep,
}) => showDialog<String>(
  context: context,
  builder: (_) => _ReasonDialog(title: title, message: message, missing: missing, action: action, actionKey: actionKey, keep: keep),
);

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.message,
    required this.missing,
    required this.action,
    required this.actionKey,
    required this.keep,
  });

  final String title;
  final String message;

  /// Said when no reason is given.
  final String missing;
  final String action;
  final Key actionKey;
  final String? keep;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = widget.missing);
    } else {
      Navigator.of(context).pop(reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('reason-field'),
            controller: _reason,
            autofocus: true,
            maxLength: 500,
            maxLines: null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(labelText: l10n.returnReason, errorText: _error, counterText: ''),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(widget.keep ?? l10n.cancelAction)),
        FilledButton(key: widget.actionKey, onPressed: _save, child: Text(widget.action)),
      ],
    );
  }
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
