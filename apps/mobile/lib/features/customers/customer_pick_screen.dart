import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/customers/customers.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'customer_form_screen.dart';
import 'customer_providers.dart';
import 'customers_screen.dart';

/// Chooses who is buying (slice 6 spec §3.1): search, with **Add customer**
/// at the top. Closes with the customer's id.
class CustomerPickScreen extends ConsumerStatefulWidget {
  const CustomerPickScreen({super.key});

  @override
  ConsumerState<CustomerPickScreen> createState() => _CustomerPickScreenState();
}

class _CustomerPickScreenState extends ConsumerState<CustomerPickScreen> with CustomerPaging {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final navigator = Navigator.of(context);
    final id = await navigator.push(MaterialPageRoute<String>(builder: (_) => CustomerFormScreen(suggestion: _search.text)));
    if (id != null && mounted) navigator.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = _search.text.trim();
    final customers = pagedCustomers(text: text, filter: CustomerFilter.all);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.payChooseCustomer)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: CustomerSearchField(controller: _search, onChanged: () => setState(() {})),
          ),
          Expanded(
            child: AsyncBody(
              value: customers,
              onRetry: () => ref.invalidate(customersProvider),
              data: (list) => ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: list.isEmpty ? 2 : list.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Card(
                      child: ListTile(
                        key: const ValueKey('pick-add'),
                        leading: const Icon(Icons.person_add_alt),
                        title: Text(l10n.customerAdd),
                        onTap: _add,
                      ),
                    );
                  }
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(text.isEmpty ? l10n.customersEmpty : l10n.customersNoMatch, textAlign: TextAlign.center),
                    );
                  }
                  final customer = list[i - 1];
                  showingCustomer(i - 1, list.length);
                  return CustomerTile(customer, onTap: () => Navigator.of(context).pop(customer.id));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
