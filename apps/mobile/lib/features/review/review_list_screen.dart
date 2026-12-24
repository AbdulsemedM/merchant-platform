import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/review/held_command.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../customers/customer_providers.dart';
import '../customers/statement.dart' show entryAmount;
import 'review_providers.dart';
import 'review_screen.dart';

/// What waits for the owner's decision, oldest first (slice 5 spec §3.6).
class ReviewListScreen extends ConsumerWidget {
  const ReviewListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final held = watchHeld(ref);
    final all = held?.value;
    final error = held?.error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewTitle)),
      body: RefreshIndicator(
        onRefresh: () async => refreshHeld(ref),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Text(
                      error is NetworkException ? l10n.reviewOffline : errorText(error, l10n),
                      key: const ValueKey('review-error'),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(key: const ValueKey('review-again'), onPressed: () => refreshHeld(ref), child: Text(l10n.retryAction)),
                  ],
                ),
              ),
            if (all == null && error == null && held != null)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (held == null || (all != null && all.commands.isEmpty))
              Padding(
                padding: const EdgeInsets.all(48),
                child: Text(l10n.reviewNone, textAlign: TextAlign.center),
              ),
            if (all != null) ...[
              for (final c in all.commands) _HeldTile(c),
              if (all.total > all.commands.length)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.reviewMore(all.commands.length, all.total), textAlign: TextAlign.center),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeldTile extends ConsumerWidget {
  const _HeldTile(this.held);

  final HeldCommand held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final amount = switch ((held.sale, held.saleReturn, held.payment(''), held.customerEntry)) {
      (final sale?, _, _, _) => Money.format(sale.totalSantim),
      (_, final back?, _, _) => Money.format(-back.totalSantim),
      (_, _, final payment?, _) => Money.format(payment.totalSantim),
      (_, _, _, final entry?) => entryAmount(entry, l10n),
      _ => null,
    };
    final customerId = held.customerId;
    final customer = customerId == null ? null : ref.watch(customerProvider(customerId)).value?.name;
    final productId = held.body['productId'] as String?;
    final product = productId == null ? null : ref.watch(reviewProductProvider(productId)).value?.name;
    return Card(
      child: ListTile(
        key: ValueKey('held-${held.id}'),
        title: Text([heldTitle(held, l10n), ?product, ?customer].join(' · ')),
        subtitle: Text(
          [
            [dates.format(held.madeAt), dates.time(held.madeAt), ?held.actorName, ?held.deviceLabel].join(' · '),
            heldReason(held, l10n),
          ].join('\n'),
        ),
        isThreeLine: true,
        trailing: amount == null
            ? const Icon(Icons.chevron_right)
            : TileAmount(amount),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReviewScreen(held))),
      ),
    );
  }
}
