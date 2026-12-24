import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/catalog/catalog.dart';
import '../../core/review/held_command.dart';
import '../../core/sync/entities.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../catalog/catalog_providers.dart';
import '../sales/receipt.dart';
import '../sales/return_card.dart';
import '../sales/sale_screen.dart';
import '../stock/stock_providers.dart';
import '../stock/stock_widgets.dart';
import 'review_providers.dart';

/// One held command, and the owner's decision: Accept records it as it was
/// made, Dismiss doesn't record it (slice 5 spec §3.6, §4.7).
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen(this.held, {super.key});

  final HeldCommand held;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _busy = false;
  Object? _error;

  HeldCommand get _held => widget.held;

  Future<void> _review({required bool accept, String? note}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String message;
    try {
      final returns = await ref.read(apiClientProvider).reviewHeld(ref.read(selectedBusinessProvider)!.id, _held.id, accept: accept, note: note);
      message = [
        accept ? l10n.reviewAccepted : l10n.reviewDismissed,
        if (returns > 0) l10n.reviewReturnsToo(returns),
      ].join(' ');
    } on Object catch (e) {
      if (e is! ApiException || (e.code != 'already_reviewed' && e.code != 'quarantined_command_not_found')) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = e;
          });
        }
        return;
      }
      // On another phone, or here when the answer to the first try was lost.
      message = l10n.reviewAlready;
    }
    if (!mounted) return;
    refreshHeld(ref);
    // The stock it changed comes with the next pull.
    if (accept) unawaited(ref.read(syncServiceProvider).syncNow());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop();
  }

  Future<void> _dismiss(int returns) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _DismissDialog(returns: returns),
    );
    if (note != null && mounted) await _review(accept: false, note: note);
  }

  /// Why a decision wasn't taken, and what the owner can still do.
  String _errorText(Object error, AppLocalizations l10n) {
    if (error is! ApiException || (error.status != 422 && error.status != 409)) return errorText(error, l10n);
    final known = errorText(error, l10n);
    return known == l10n.errorGeneric ? l10n.reviewCantRecord : '$known ${l10n.reviewCanDismiss}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dates = ref.watch(appSettingsProvider).dateDisplay;
    final all = watchHeld(ref)?.value;
    final returns = all?.returnsOf(_held) ?? const [];
    final heldSale = all?.saleOf(_held);

    return Scaffold(
      appBar: AppBar(title: Text(heldTitle(_held, l10n))),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error case final e?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _errorText(e, l10n),
                    key: const ValueKey('review-refused'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('review-dismiss'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      onPressed: _busy ? null : () => _dismiss(returns.length),
                      child: Text(l10n.reviewDismiss),
                    ),
                  ),
                  // A return can't be recorded before its sale (§4.7).
                  if (heldSale == null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: SaveButton(
                        key: const ValueKey('review-accept'),
                        busy: _busy,
                        onPressed: () => _review(accept: true),
                        label: l10n.reviewAccept,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(heldReason(_held, l10n), key: const ValueKey('review-reason'), style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text([dates.format(_held.madeAt), dates.time(_held.madeAt), ?_held.actorName, ?_held.deviceLabel].join(' · ')),
                          if (heldSale != null) ...[
                            const SizedBox(height: 8),
                            Text(l10n.reviewSaleFirst),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...switch (_held.entity) {
                    SyncedEntity.sales => _sale(l10n, theme, returns),
                    SyncedEntity.saleReturns => _return(heldSale),
                    SyncedEntity.stockMovements => [_Movement(_held)],
                    SyncedEntity.stockCounts => [_StockPlace(_held)],
                    _ => const [],
                  },
                ],
              ),
            ),
          ),
          if (_held.entity == SyncedEntity.stockCounts) _CountLines(_held),
        ],
      ),
    );
  }

  List<Widget> _sale(AppLocalizations l10n, ThemeData theme, List<HeldCommand> returns) {
    final sale = _held.sale;
    final business = ref.watch(selectedBusinessProvider);
    if (sale == null || business == null) return const [];
    final location = _locationName(ref, sale.locationId);
    final receipt = Receipt.of(sale, business: business, location: location, l10n: l10n, dates: ref.watch(appSettingsProvider).dateDisplay);
    // What a person without `sales.discount` couldn't have done.
    final changed = [
      for (final l in sale.lines)
        if (l.listPriceSantim case final set? when set != l.priceSantim)
          [l10n.reviewPriceChanged(Money.format(l.priceSantim), l.productName, Money.format(set)), ?l.priceReason].join(' · '),
      if (sale.discountSantim > 0) ['${l10n.discountAction}: ${Money.format(sale.discountSantim)}', ?sale.discountReason].join(' · '),
    ];
    return [
      if (changed.isNotEmpty) ...[
        Card(
          key: const ValueKey('review-changed'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final c in changed) Text(c)],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
      ReceiptView(receipt),
      if (returns.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(l10n.returnsTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final r in returns)
          if (r.saleReturn case final back?) ReturnCard(back, key: ValueKey('held-return-${r.id}'), sale: sale),
      ],
    ];
  }

  List<Widget> _return(HeldCommand? heldSale) {
    final back = _held.saleReturn;
    if (back == null) return const [];
    // From the server, with what other phones gave back of it already.
    final sale = heldSale?.sale ?? (heldSale == null ? ref.watch(serverSaleProvider(back.saleId)).value : null);
    return [
      ReturnCard(back, sale: sale),
      if (sale != null)
        Card(
          child: ListTile(
            key: const ValueKey('review-open-sale'),
            leading: const Icon(Icons.receipt_long),
            title: Text(AppLocalizations.of(context).syncSale(sale.number)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => heldSale == null
                ? Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SaleScreen(saleId: sale.id)))
                // Deciding on the sale decides on this too, so it takes this page's place.
                : Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ReviewScreen(heldSale))),
          ),
        ),
    ];
  }
}

String _locationName(WidgetRef ref, String? id) => ref.watch(locationsProvider).value?.where((l) => l.id == id).firstOrNull?.name ?? '';

/// "3 carton", in the unit it was typed in; the unit is left out when this phone doesn't have it.
String _typed(Map<String, dynamic> body, Product? product, AppLocalizations l10n) {
  final unit = product?.units.where((u) => u.id == body['productUnitId']).firstOrNull;
  return [Quantity.format(body['enteredMilli'] as int), if (unit != null) unitLabel(unit, l10n)].join(' ');
}

/// A held opening stock or adjustment.
class _Movement extends ConsumerWidget {
  const _Movement(this.held);

  final HeldCommand held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final body = held.body;
    final product = ref.watch(reviewProductProvider(body['productId'] as String)).value;
    final cost = body['unitCostSantim'] as int?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product?.name ?? '', style: theme.textTheme.titleMedium),
            Text(
              '${body['direction'] == 'out' ? '−' : '+'}${_typed(body, product, l10n)}',
              key: const ValueKey('review-quantity'),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (body['reason'] case final String reason) Text('${l10n.stockReasonLabel}: ${reasonLabel(reason, l10n)}'),
            if (cost != null) Text('${l10n.stockCostShort}: ${Money.format(cost)}'),
            if (body['note'] case final String note) Text(note),
            Text('${l10n.stockLocationLabel}: ${_locationName(ref, body['locationId'] as String?)}'),
          ],
        ),
      ),
    );
  }
}

/// Where a held count was made, and its note.
class _StockPlace extends ConsumerWidget {
  const _StockPlace(this.held);

  final HeldCommand held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${l10n.stockLocationLabel}: ${_locationName(ref, held.body['locationId'] as String?)}'),
        if (held.body['note'] case final String note) Text(note),
      ],
    );
  }
}

/// What was counted: up to 5,000 products, so only those on screen are built.
class _CountLines extends StatelessWidget {
  const _CountLines(this.held);

  final HeldCommand held;

  @override
  Widget build(BuildContext context) {
    final lines = (held.body['lines'] as List).cast<Map<String, dynamic>>();
    return SliverList.builder(itemCount: lines.length, itemBuilder: (_, i) => _CountLine(lines[i]));
  }
}

class _CountLine extends ConsumerWidget {
  const _CountLine(this.line);

  final Map<String, dynamic> line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(reviewProductProvider(line['productId'] as String)).value;
    final expected = line['expectedMilli'] as int;
    return ListTile(
      title: Text(product?.name ?? ''),
      subtitle: Text(
        l10n.reviewCountLine(_typed(line, product, l10n), product == null ? Quantity.format(expected) : baseQuantity(expected, product, l10n)),
      ),
    );
  }
}

/// Asks why, before something is dismissed for good. Answers the reason.
class _DismissDialog extends StatefulWidget {
  const _DismissDialog({required this.returns});

  /// Returns of the sale that are dismissed with it.
  final int returns;

  @override
  State<_DismissDialog> createState() => _DismissDialogState();
}

class _DismissDialogState extends State<_DismissDialog> {
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).reviewWhyRequired);
    } else {
      Navigator.of(context).pop(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.reviewDismissTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([l10n.reviewDismissMessage, if (widget.returns > 0) l10n.reviewDismissReturns(widget.returns)].join(' ')),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('review-note'),
            controller: _note,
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
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        FilledButton(key: const ValueKey('review-dismiss-confirm'), onPressed: _save, child: Text(l10n.reviewDismiss)),
      ],
    );
  }
}
