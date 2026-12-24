import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/catalog/catalog.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import 'stock_providers.dart';
import 'stock_widgets.dart';

/// An adjustment in or out with a reason (slice 4 spec §3.2), or with
/// [opening] the product's opening stock at the location (§3.1).
class AdjustScreen extends ConsumerStatefulWidget {
  const AdjustScreen({super.key, required this.product, required this.locationId, this.opening = false});

  final Product product;
  final String locationId;
  final bool opening;

  @override
  ConsumerState<AdjustScreen> createState() => _AdjustScreenState();
}

class _AdjustScreenState extends ConsumerState<AdjustScreen> {
  // Made once: a second tap on Save is the same movement.
  final String _id = const Uuid().v7();
  final _quantity = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  late ProductUnit _unit = widget.product.baseUnit;
  String _direction = 'out';
  String? _reason;
  String? _quantityError;
  String? _reasonError;
  String? _noteError;
  String? _costError;
  bool _busy = false;

  @override
  void dispose() {
    _quantity.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final note = _note.text.trim();
    final costText = _cost.text.trim();
    final cost = costText.isEmpty ? null : Money.parse(costText);
    setState(() {
      _quantityError = quantityError(_quantity.text, _unit, l10n);
      _reasonError = !widget.opening && _reason == null ? l10n.stockReasonRequired : null;
      _noteError = _reason == 'other' && note.isEmpty ? l10n.stockNoteRequired : null;
      _costError = costText.isNotEmpty && cost == null ? l10n.stockCostInvalid : null;
    });
    if (_quantityError != null || _reasonError != null || _noteError != null || _costError != null) return;

    setState(() => _busy = true);
    final sync = ref.read(syncServiceProvider);
    await sync.ready;
    await sync.stock.move(
      ref.read(selectedBusinessProvider)!.id,
      actorId: ref.read(accountsProvider).activeUserId!,
      id: _id,
      locationId: widget.locationId,
      productId: widget.product.id,
      kind: widget.opening ? 'opening' : 'adjustment',
      direction: widget.opening ? null : _direction,
      reason: widget.opening ? null : _reason,
      productUnitId: _unit.id,
      factorMilli: _unit.factorMilli,
      enteredMilli: Quantity.parse(_quantity.text)!,
      unitCostSantim: widget.opening ? cost : null,
      note: note.isEmpty ? null : note,
      occurredAt: DateTime.now(),
    );
    unawaited(sync.syncNow());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;
    final canCost = access?.can('prices.change', widget.locationId) ?? false;
    final line = ref.watch(stockLineProvider((locationId: widget.locationId, productId: widget.product.id))).value;
    final reasons = _direction == 'in' ? reasonsIn : reasonsOut;

    return Scaffold(
      appBar: AppBar(title: Text(widget.opening ? l10n.stockOpeningTitle : l10n.stockAdjustTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.product.name, style: theme.textTheme.titleLarge),
          if (line != null) Text(l10n.stockOnHandNow(baseQuantity(line.quantityMilli, widget.product, l10n))),
          const SizedBox(height: 16),
          if (!widget.opening) ...[
            SegmentedButton<String>(
              key: const ValueKey('adjust-direction'),
              segments: [
                ButtonSegment(value: 'out', icon: const Icon(Icons.remove), label: Text(l10n.stockOut)),
                ButtonSegment(value: 'in', icon: const Icon(Icons.add), label: Text(l10n.stockIn)),
              ],
              selected: {_direction},
              onSelectionChanged: (s) => setState(() {
                _direction = s.single;
                if (_reason != null && !(_direction == 'in' ? reasonsIn : reasonsOut).contains(_reason)) _reason = null;
              }),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('adjust-quantity'),
                  controller: _quantity,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l10n.stockQuantityLabel, errorText: _quantityError),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: UnitDropdown(
                  dropdownKey: const ValueKey('adjust-unit'),
                  product: widget.product,
                  value: _unit,
                  onChanged: (u) => setState(() => _unit = u),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!widget.opening)
            DropdownButtonFormField<String>(
              key: ValueKey('adjust-reason-$_direction'),
              initialValue: _reason,
              decoration: InputDecoration(labelText: l10n.stockReasonLabel, errorText: _reasonError),
              items: [for (final r in reasons) DropdownMenuItem(value: r, child: Text(reasonLabel(r, l10n)))],
              onChanged: (v) => setState(() => _reason = v),
            ),
          if (widget.opening && canCost)
            TextField(
              key: const ValueKey('adjust-cost'),
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.stockCostLabel(unitLabel(_unit, l10n)), errorText: _costError),
            ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('adjust-note'),
            controller: _note,
            maxLength: 500,
            decoration: InputDecoration(labelText: l10n.stockNoteLabel, errorText: _noteError),
          ),
          const SizedBox(height: 16),
          FilledButton(key: const ValueKey('adjust-save'), onPressed: _busy ? null : _save, child: Text(l10n.saveAction)),
        ],
      ),
    );
  }
}
