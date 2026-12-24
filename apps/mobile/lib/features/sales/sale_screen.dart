import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import 'receipt.dart';
import 'receipt_screen.dart';
import 'return_screen.dart';
import 'sales_providers.dart';
import 'sales_screen.dart';

final _returnsHereProvider = StreamProvider.autoDispose.family<List<SaleReturn>, String>(
  (ref, id) => ref.read(salesStoreProvider).watchReturnsOf(id),
);

/// The server's copy of a sale, with every phone's returns.
final serverSaleProvider = FutureProvider.autoDispose.family<Sale, String>(
  (ref, id) => ref.read(apiClientProvider).sale(ref.watch(selectedBusinessProvider)!.id, id),
);

/// A sale's receipt, payments and returns (slice 5 spec §3.5): from this
/// phone at once, completed by the server when connected.
class SaleScreen extends ConsumerStatefulWidget {
  const SaleScreen({super.key, required this.saleId});

  final String saleId;

  @override
  ConsumerState<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends ConsumerState<SaleScreen> {
  final _picture = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final id = widget.saleId;
    final here = ref.watch(localSaleProvider(id));
    final returnsHere = ref.watch(_returnsHereProvider(id));
    final server = ref.watch(serverSaleProvider(id));
    final business = ref.watch(selectedBusinessProvider);
    final sale = here.isLoading || returnsHere.isLoading ? null : mergeSale(here.value, returnsHere.value ?? const [], server.value);

    if (sale == null || business == null) {
      final error = server.error;
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: error == null || here.isLoading || server.isLoading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error is NetworkException ? l10n.saleNotHere : errorText(error, l10n), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      TextButton(onPressed: () => ref.invalidate(serverSaleProvider(id)), child: Text(l10n.retryAction)),
                    ],
                  ),
                ),
        ),
      );
    }
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final Location? location = ref.watch(locationsProvider).value?.where((l) => l.id == sale.locationId).firstOrNull;
    final receipt = Receipt.of(sale, business: business, location: location?.name ?? '', l10n: l10n, dates: dates);
    final mayReturn = ref.watch(knownAccessProvider)?.canReturn(sale.locationId) ?? false;
    final left = sale.lines.any((l) => sale.returnedOf(l.id).quantityMilli < l.quantityMilli);
    final units = {for (final l in sale.lines) l.id: l};

    return Scaffold(
      appBar: AppBar(title: Text(sale.number)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('sale-share'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.shareAction),
                  onPressed: () => shareReceipt(context, ref, receipt, sale.number, _picture),
                ),
              ),
              if (mayReturn && left && location != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('sale-return'),
                    onPressed: () {
                      // The last return's message would cover the next one's fields.
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReturnScreen(sale: sale, location: location)));
                    },
                    child: Text(l10n.returnAction),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (saleStatusText(sale.status, l10n) case final status?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  status,
                  key: const ValueKey('sale-status'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.orange.shade900),
                ),
              ),
            RepaintBoundary(key: _picture, child: ReceiptView(receipt)),
            if (sale.returns.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(l10n.returnsTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final r in sale.returns)
                Card(
                  key: ValueKey('return-${r.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(r.number, style: theme.textTheme.titleMedium)),
                            Text(Money.format(-r.totalSantim), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        Text(['${dates.format(r.occurredAt)} ${dates.time(r.occurredAt)}', ?r.actorName].join(' · ')),
                        if (saleStatusText(r.status, l10n) case final status?)
                          Text(status, style: TextStyle(color: Colors.orange.shade900)),
                        const SizedBox(height: 8),
                        for (final l in r.lines)
                          if (units[l.saleLineId] case final sold?)
                            Text(
                              [
                                '${sold.productName}: ${Quantity.format(l.quantityMilli)} ${unitLabel(sold.unit, l10n)}',
                                if (!l.restock) l10n.returnNotRestocked,
                              ].join(', '),
                            ),
                        const SizedBox(height: 8),
                        Text('${l10n.returnReason}: ${r.reason}'),
                        for (final p in r.payments)
                          Text('${[paymentLabel(p.method, l10n), ?p.reference].join(' · ')}: ${Money.format(p.amountSantim)}'),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
