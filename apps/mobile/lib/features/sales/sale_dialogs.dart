import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/catalog/catalog.dart';
import '../../core/sales/sale_math.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';
import '../stock/stock_widgets.dart';

/// Digits enough for the largest amount and quantity the server takes, and no more.
final moneyInput = [LengthLimitingTextInputFormatter(11)];
final quantityInput = [LengthLimitingTextInputFormatter(9)];

const _decimal = TextInputType.numberWithOptions(decimal: true);

/// An amount of zero or more, or null.
int? parseAmount(String text) {
  final value = Money.parse(text);
  return value == null || value < 0 ? null : value;
}

/// A price for one [unit]; a null [santim] means the price that is set.
typedef PriceAnswer = ({int? santim, String? reason});

/// Asks for the price of one [unit] of [product] for this sale (slice 5
/// spec §3.1, §3.3). [setPrice] is the one that is set, if any; changing it
/// may have a reason. With [canType] off, only going back to it is offered.
Future<PriceAnswer?> askPrice(
  BuildContext context, {
  required Product product,
  required ProductUnit unit,
  int? current,
  int? setPrice,
  String? reason,
  bool canType = true,
}) => showDialog<PriceAnswer>(
  context: context,
  builder: (_) => _PriceDialog(product: product, unit: unit, current: current, setPrice: setPrice, reason: reason, canType: canType),
);

class _PriceDialog extends StatefulWidget {
  const _PriceDialog({
    required this.product,
    required this.unit,
    required this.current,
    required this.setPrice,
    required this.reason,
    required this.canType,
  });

  final Product product;
  final ProductUnit unit;
  final int? current;
  final int? setPrice;
  final String? reason;
  final bool canType;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _price = _selected(widget.current == null ? '' : Money.format(widget.current!).replaceAll(',', ''));
  late final _reason = TextEditingController(text: widget.reason);
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    final value = parseAmount(_price.text);
    if (value == null) {
      setState(() => _error = AppLocalizations.of(context).priceInvalid);
      return;
    }
    final reason = _reason.text.trim();
    Navigator.of(context).pop((santim: value == widget.setPrice ? null : value, reason: reason.isEmpty ? null : reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final set = widget.setPrice;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.product.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.canType)
            TextField(
              key: const ValueKey('sale-price'),
              controller: _price,
              autofocus: true,
              keyboardType: _decimal,
              inputFormatters: moneyInput,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(labelText: l10n.priceForOne(unitLabel(widget.unit, l10n)), errorText: _error),
            ),
          if (widget.canType && set != null) ...[
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('sale-price-reason'),
              controller: _reason,
              maxLength: 200,
              decoration: InputDecoration(labelText: l10n.reasonOptional, counterText: ''),
            ),
          ],
          if (set != null && widget.current != set) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('sale-price-set'),
              onPressed: () => Navigator.of(context).pop((santim: null, reason: null)),
              child: Text(l10n.priceUseSet(Money.format(set))),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        if (widget.canType) FilledButton(key: const ValueKey('sale-price-save'), style: _dialogButton, onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}

/// Asks how many [unit]s; null when cancelled.
Future<int?> askQuantity(BuildContext context, {required Product product, required ProductUnit unit, required int current}) =>
    showDialog<int>(context: context, builder: (_) => _QuantityDialog(product: product, unit: unit, current: current));

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.product, required this.unit, required this.current});

  final Product product;
  final ProductUnit unit;
  final int current;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final _quantity = _selected(Quantity.format(widget.current).replaceAll(',', ''));
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _save() {
    final error = quantityError(_quantity.text, widget.unit, AppLocalizations.of(context));
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(Quantity.parse(_quantity.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.product.name),
      content: TextField(
        key: const ValueKey('sale-quantity'),
        controller: _quantity,
        autofocus: true,
        keyboardType: _decimal,
        inputFormatters: quantityInput,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(labelText: l10n.stockQuantityLabel, suffixText: unitLabel(widget.unit, l10n), errorText: _error, errorMaxLines: 3),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        FilledButton(key: const ValueKey('sale-quantity-save'), style: _dialogButton, onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}

typedef DiscountAnswer = ({int santim, String? reason});

/// Asks for a discount off [amountSantim], the lines' sum, as an amount or a
/// percentage of it; a percentage becomes an amount here (§4.2).
Future<DiscountAnswer?> askDiscount(BuildContext context, {required int amountSantim, required int current, String? reason}) =>
    showDialog<DiscountAnswer>(
      context: context,
      builder: (_) => _DiscountDialog(amountSantim: amountSantim, current: current, reason: reason),
    );

class _DiscountDialog extends StatefulWidget {
  const _DiscountDialog({required this.amountSantim, required this.current, required this.reason});

  final int amountSantim;
  final int current;
  final String? reason;

  @override
  State<_DiscountDialog> createState() => _DiscountDialogState();
}

class _DiscountDialogState extends State<_DiscountDialog> {
  late final _input = _selected(widget.current == 0 ? '' : Money.format(widget.current).replaceAll(',', ''));
  late final _reason = TextEditingController(text: widget.reason);
  bool _percent = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// What was typed, in santim; null when it's not a number.
  int? get _santim {
    if (!_percent) return parseAmount(_input.text);
    final rate = parseRate(_input.text);
    return rate == null ? null : shareOf(widget.amountSantim, rate);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final santim = _santim;
    final error = santim == null
        ? (_percent ? l10n.taxRateInvalid : l10n.priceInvalid)
        : santim > widget.amountSantim
        ? l10n.discountTooLarge
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final reason = _reason.text.trim();
    Navigator.of(context).pop((santim: santim!, reason: reason.isEmpty ? null : reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final santim = _santim;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.discountAction),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.discountAmount)),
              ButtonSegment(value: true, label: Text(l10n.discountPercent, key: const ValueKey('discount-percent'))),
            ],
            selected: {_percent},
            onSelectionChanged: (v) => setState(() {
              _percent = v.single;
              _input.clear();
              _error = null;
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('discount-input'),
            controller: _input,
            autofocus: true,
            keyboardType: _decimal,
            inputFormatters: moneyInput,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: _percent ? l10n.discountPercent : l10n.discountAmount,
              suffixText: _percent ? '%' : null,
              helperText: _percent && santim != null ? l10n.moneyAmount(Money.format(santim)) : null,
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('discount-reason'),
            controller: _reason,
            maxLength: 200,
            decoration: InputDecoration(labelText: l10n.reasonOptional, counterText: ''),
          ),
          if (widget.current > 0) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('discount-remove'),
              onPressed: () => Navigator.of(context).pop((santim: 0, reason: null)),
              child: Text(l10n.discountRemove),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        FilledButton(key: const ValueKey('discount-save'), style: _dialogButton, onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}

/// The theme's filled buttons are full width; a dialog's are not.
final _dialogButton = FilledButton.styleFrom(minimumSize: const Size(88, 48));

/// [text] selected, so typing replaces it.
TextEditingController _selected(String text) =>
    TextEditingController.fromValue(TextEditingValue(text: text, selection: TextSelection(baseOffset: 0, extentOffset: text.length)));
