import 'package:flutter/foundation.dart';

// The arithmetic of a sale (slice 5 spec §4.2, §4.6): integer santim and
// thousandths, each amount rounded half-up once (ADR 0002). The server
// follows the same rules; both are tested against
// `packages/sale-math/cases.json`.

final _thousand = BigInt.from(1000);
final _wholeRate = BigInt.from(10000);

/// `n / d` rounded half-up, for `n >= 0` and `d > 0`.
BigInt _halfUp(BigInt n, BigInt d) => (BigInt.two * n + d) ~/ (BigInt.two * d);

/// A line to work out: [priceSantim] per unit sold, [quantityMilli]
/// thousandths of that unit, [taxRateBp] in basis points (0: no tax).
typedef SaleLineInput = ({int priceSantim, int quantityMilli, int taxRateBp});

@immutable
class LineAmounts {
  const LineAmounts({required this.amountSantim, required this.discountSantim, required this.taxSantim, required this.totalSantim});

  /// Price × quantity.
  final int amountSantim;

  /// This line's part of the sale's discount.
  final int discountSantim;
  final int taxSantim;

  /// What the customer pays for the line.
  final int totalSantim;

  @override
  bool operator ==(Object other) =>
      other is LineAmounts &&
      other.amountSantim == amountSantim &&
      other.discountSantim == discountSantim &&
      other.taxSantim == taxSantim &&
      other.totalSantim == totalSantim;

  @override
  int get hashCode => Object.hash(amountSantim, discountSantim, taxSantim, totalSantim);

  @override
  String toString() => '($amountSantim − $discountSantim, tax $taxSantim, total $totalSantim)';
}

@immutable
class SaleAmounts {
  const SaleAmounts({required this.lines, required this.taxSantim, required this.totalSantim});

  final List<LineAmounts> lines;
  final int taxSantim;
  final int totalSantim;

  /// The lines before discount and added tax.
  int get amountSantim => lines.fold(0, (sum, l) => sum + l.amountSantim);
}

/// Price × quantity in santim.
int lineAmount(int priceSantim, int quantityMilli) => _halfUp(BigInt.from(priceSantim) * BigInt.from(quantityMilli), _thousand).toInt();

/// [bp] basis points of [amountSantim]: what a discount typed as a percentage comes to.
int shareOf(int amountSantim, int bp) => _halfUp(BigInt.from(amountSantim) * BigInt.from(bp), _wholeRate).toInt();

/// [discount] over [amounts] in proportion, rounded down; the santim left
/// over go one each to the largest remainders, the earlier line first when equal.
List<BigInt> _spread(List<BigInt> amounts, BigInt discount) {
  final sum = amounts.fold(BigInt.zero, (a, b) => a + b);
  if (sum == BigInt.zero || discount == BigInt.zero) return [for (final _ in amounts) BigInt.zero];
  final parts = [for (final a in amounts) a * discount ~/ sum];
  final remainders = [for (final (i, a) in amounts.indexed) (i: i, rest: a * discount % sum)]
    ..sort((a, b) => a.rest == b.rest ? a.i.compareTo(b.i) : b.rest.compareTo(a.rest));
  final left = (discount - parts.fold(BigInt.zero, (a, b) => a + b)).toInt();
  for (final r in remainders.take(left)) {
    parts[r.i] += BigInt.one;
  }
  return parts;
}

/// What each line and the sale come to; null when the discount is more than the lines.
SaleAmounts? saleAmounts({required List<SaleLineInput> lines, required int discountSantim, required bool taxIncluded}) {
  final amounts = [for (final l in lines) _halfUp(BigInt.from(l.priceSantim) * BigInt.from(l.quantityMilli), _thousand)];
  final discount = BigInt.from(discountSantim);
  if (discount > amounts.fold(BigInt.zero, (a, b) => a + b)) return null;
  final discounts = _spread(amounts, discount);
  var tax = BigInt.zero;
  var total = BigInt.zero;
  final result = <LineAmounts>[];
  for (final (i, l) in lines.indexed) {
    final net = amounts[i] - discounts[i];
    final rate = BigInt.from(l.taxRateBp);
    final lineTax = _halfUp(net * rate, taxIncluded ? _wholeRate + rate : _wholeRate);
    final lineTotal = taxIncluded ? net : net + lineTax;
    tax += lineTax;
    total += lineTotal;
    result.add(
      LineAmounts(
        amountSantim: amounts[i].toInt(),
        discountSantim: discounts[i].toInt(),
        taxSantim: lineTax.toInt(),
        totalSantim: lineTotal.toInt(),
      ),
    );
  }
  return SaleAmounts(lines: result, taxSantim: tax.toInt(), totalSantim: total.toInt());
}

/// What was sold on a line, or given back of it: a quantity, its money and the tax in it.
typedef ReturnPart = ({int quantityMilli, int totalSantim, int taxSantim});

const nothingReturned = (quantityMilli: 0, totalSantim: 0, taxSantim: 0);

/// What returning [quantityMilli] of a line gives back (§4.6), after
/// [returned]: its share, never more than is left; the last part is exactly
/// what is left.
({int totalSantim, int taxSantim}) returnAmounts(ReturnPart sold, ReturnPart returned, int quantityMilli) {
  final last = returned.quantityMilli + quantityMilli >= sold.quantityMilli;
  int share(int whole, int before) {
    final left = whole - before;
    if (last) return left;
    final part = _halfUp(BigInt.from(whole) * BigInt.from(quantityMilli), BigInt.from(sold.quantityMilli)).toInt();
    return part < left ? part : left;
  }

  return (totalSantim: share(sold.totalSantim, returned.totalSantim), taxSantim: share(sold.taxSantim, returned.taxSantim));
}
