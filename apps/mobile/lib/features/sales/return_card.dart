import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import 'sales_providers.dart';
import 'sales_screen.dart';

/// One return: what came back of [sale], why, and how the money went back.
/// Without the sale its lines have no names, so they aren't listed.
class ReturnCard extends ConsumerWidget {
  const ReturnCard(this.back, {super.key, required this.sale});

  final SaleReturn back;
  final Sale? sale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final units = {for (final l in sale?.lines ?? const <SaleLine>[]) l.id: l};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(back.number, style: theme.textTheme.titleMedium)),
                Text(Money.format(-back.totalSantim), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            Text(['${dates.format(back.occurredAt)} ${dates.time(back.occurredAt)}', ?back.actorName].join(' · ')),
            if (saleStatusText(back.status, l10n) case final status?) Text(status, style: TextStyle(color: Colors.orange.shade900)),
            const SizedBox(height: 8),
            for (final l in back.lines)
              if (units[l.saleLineId] case final sold?)
                Text(
                  [
                    '${sold.productName}: ${Quantity.format(l.quantityMilli)} ${unitLabel(sold.unit, l10n)}',
                    if (!l.restock) l10n.returnNotRestocked,
                  ].join(', '),
                ),
            const SizedBox(height: 8),
            Text('${l10n.returnReason}: ${back.reason}'),
            if (back.creditSantim > 0) Text('${l10n.returnOffDebtDone}: ${Money.format(back.creditSantim)}'),
            for (final p in back.payments) Text('${[paymentLabel(p.method, l10n), ?p.reference].join(' · ')}: ${Money.format(p.amountSantim)}'),
          ],
        ),
      ),
    );
  }
}
