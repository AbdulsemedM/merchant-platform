import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/models.dart';
import '../../core/customers/customers.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../sales/sales_providers.dart';

/// Customers of the selected business, read from the phone's copy (slice 6 spec §8).
final customerStoreProvider = Provider<CustomerStore>((ref) => CustomerStore(ref.watch(appDatabaseProvider)));

String _businessId(Ref ref) => ref.watch(selectedBusinessProvider)!.id;

/// What the person may do with customers (§5).
extension CustomerPermissions on BusinessAccess {
  /// Any of the three, anywhere. The phone may hold customers for someone else who uses it.
  bool get canSeeCustomers => can('sales.credit') || can('payments.customer_collect') || canManageCustomers;
  bool get canManageCustomers => can('customers.manage');
  bool canCredit(String locationId) => can('sales.credit', locationId);
  bool canCollect([String? locationId]) => can('payments.customer_collect', locationId);
}

typedef CustomerQuery = ({String text, CustomerFilter filter, int limit});

final customersProvider = StreamProvider.autoDispose.family<List<Customer>, CustomerQuery>(
  (ref, q) => ref.read(customerStoreProvider).watch(_businessId(ref), query: q.text, filter: q.filter, limit: q.limit),
);

const customerPage = 100;

/// A customer list that reads the next page as the person nears its end, as products do.
mixin CustomerPaging<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int _limit = customerPage;
  Object? _key;
  List<Customer>? _shown;

  AsyncValue<List<Customer>> pagedCustomers({required String text, required CustomerFilter filter}) {
    final key = (text, filter);
    if (key != _key) {
      _key = key;
      _limit = customerPage;
    }
    final value = ref.watch(customersProvider((text: text, filter: filter, limit: _limit)));
    if (value.hasValue) _shown = value.value;
    return value.isLoading && _shown != null ? AsyncData(_shown!) : value;
  }

  /// From the list's item builder: near the end of a full page, asks for the next.
  void showingCustomer(int index, int length) {
    if (length < _limit || index < length - 20) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && length >= _limit) setState(() => _limit = length + customerPage);
    });
  }
}

final totalOwedProvider = StreamProvider.autoDispose<int>((ref) => ref.read(customerStoreProvider).watchTotalOwed(_businessId(ref)));

final customerProvider = StreamProvider.autoDispose.family<Customer?, String>(
  (ref, id) => ref.read(customerStoreProvider).watchOne(_businessId(ref), id),
);

/// This phone's entries not in the pulled balance yet, and those held for the owner.
final customerWaitingProvider = StreamProvider.autoDispose.family<List<CustomerEntry>, String>(
  (ref, id) => ref.read(customerStoreProvider).watchWaiting(id),
);

/// Where the person may record money received, in the business's order; null while it loads.
final collectLocationsProvider = Provider.autoDispose<List<Location>?>((ref) {
  final access = ref.watch(knownAccessProvider);
  final locations = ref.watch(locationsProvider).value;
  if (access == null || locations == null) return null;
  return [
    for (final l in locations)
      if (l.active && access.canCollect(l.id)) l,
  ];
});

/// At first where the person last sold.
final collectLocationProvider = NotifierProvider.autoDispose<CollectLocation, String?>(CollectLocation.new);

class CollectLocation extends SellLocation {
  @override
  bool allows(Set<String> permissions) => permissions.contains('payments.customer_collect');
}

/// Where the person may correct debts, in the business's order; null while it loads.
final manageLocationsProvider = Provider.autoDispose<List<Location>?>((ref) {
  final access = ref.watch(knownAccessProvider);
  final locations = ref.watch(locationsProvider).value;
  if (access == null || locations == null) return null;
  return [
    for (final l in locations)
      if (l.active && access.can('customers.manage', l.id)) l,
  ];
});

final manageLocationProvider = NotifierProvider.autoDispose<ManageLocation, String?>(ManageLocation.new);

class ManageLocation extends SellLocation {
  @override
  bool allows(Set<String> permissions) => permissions.contains('customers.manage');
}

/// "Owes 500.00 Birr", or that they paid ahead: never a minus sign (§4.2).
String owedText(int santim, AppLocalizations l10n) {
  final amount = l10n.moneyAmount(Money.format(santim.abs()));
  return santim > 0
      ? l10n.customerOwes(amount)
      : santim < 0
      ? l10n.customerPaidAhead(amount)
      : l10n.customerOwesNothing;
}

/// What an entry was, with its number.
String entryLabel(CustomerEntry entry, AppLocalizations l10n) => switch (entry.kind) {
  'opening' => l10n.customerEntryOpening,
  'sale' => l10n.syncSale(entry.number ?? ''),
  'return' => l10n.syncSaleReturn(entry.number ?? ''),
  'payment' => l10n.customerPaymentNumber(entry.number ?? ''),
  'payment_cancelled' => l10n.customerEntryCancelled(entry.number ?? ''),
  _ => switch (entry.reason) {
    'wont_be_paid' => l10n.customerEntryWontBePaid,
    'mistake' => l10n.customerEntryMistake,
    _ => l10n.customerEntryCorrection,
  },
};
