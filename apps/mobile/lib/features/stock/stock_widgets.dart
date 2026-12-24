import 'package:flutter/material.dart';

import '../../core/catalog/catalog.dart';
import '../../core/stock/stock.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_providers.dart';

/// "30 bottle".
String baseQuantity(int milli, Product product, AppLocalizations l10n) => '${Quantity.format(milli)} ${unitLabel(product.baseUnit, l10n)}';

/// "2 carton 6 bottle" when a larger unit fits, else null (spec §2).
String? splitQuantity(int milli, Product product, AppLocalizations l10n) {
  final parts = splitIntoUnits(milli, product);
  if (parts == null) return null;
  return [for (final (unit, q) in parts) '${Quantity.format(q)} ${unitLabel(unit, l10n)}'].join(' ');
}

/// The stock of a line, red below zero and amber when low.
class StockQuantity extends StatelessWidget {
  const StockQuantity(this.line, {super.key, this.style});

  final StockLine line;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = line.isNegative
        ? theme.colorScheme.error
        : line.isLow
        ? Colors.orange.shade800
        : null;
    return Text(
      baseQuantity(line.quantityMilli, line.product, l10n),
      style: (style ?? theme.textTheme.titleMedium)?.copyWith(color: color, fontWeight: FontWeight.w600),
    );
  }
}

/// A label for a line's flag: below zero, low, or none.
String? stockFlag(StockLine line, AppLocalizations l10n) => line.isNegative
    ? l10n.stockBelowZero
    : line.isLow
    ? l10n.stockLow
    : null;

/// The quantity and cost boxes of a list's rows: narrow, so the label stays
/// small above the number, where it isn't cut.
InputDecoration rowFieldDecoration(String label, {String? error}) => InputDecoration(
  labelText: label,
  errorText: error,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
);

/// The active units of [product], the base unit first.
class UnitDropdown extends StatelessWidget {
  const UnitDropdown({
    super.key,
    required this.product,
    required this.value,
    required this.onChanged,
    this.dropdownKey,
  });

  final Product product;
  final ProductUnit value;
  final ValueChanged<ProductUnit> onChanged;

  /// For tests: the key of the dropdown itself.
  final Key? dropdownKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final units = product.activeUnits;
    return DropdownButton<String>(
      key: dropdownKey,
      value: value.id,
      underline: const SizedBox.shrink(),
      items: [
        for (final u in units)
          DropdownMenuItem(
            value: u.id,
            child: Text(u.isBase ? unitLabel(u, l10n) : '${unitLabel(u, l10n)} (${Quantity.format(u.factorMilli)})'),
          ),
      ],
      onChanged: units.length < 2 ? null : (id) => onChanged(units.firstWhere((u) => u.id == id)),
    );
  }
}

/// Why [text] isn't a quantity of [unit], or null when it is. [allowZero]
/// for counts, where nothing left is an answer.
String? quantityError(String text, ProductUnit unit, AppLocalizations l10n, {bool allowZero = false}) {
  final milli = Quantity.parse(text);
  if (milli == null) return l10n.stockQuantityInvalid;
  if (milli == 0 && !allowZero) return l10n.stockQuantityRequired;
  if (toBaseMilli(milli, unit.factorMilli) == null) return l10n.stockQuantityPrecision;
  return null;
}

/// "5 min ago", "2 h ago", or the date.
String agoText(DateTime at, AppLocalizations l10n) {
  final minutes = DateTime.now().difference(at).inMinutes;
  if (minutes < 1) return l10n.stockJustNow;
  if (minutes < 60) return l10n.stockMinutesAgo(minutes);
  if (minutes < 24 * 60) return l10n.stockHoursAgo(minutes ~/ 60);
  return l10n.stockDaysAgo(minutes ~/ (24 * 60));
}
