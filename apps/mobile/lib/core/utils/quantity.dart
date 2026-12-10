/// Quantities and unit factors are integer thousandths of a product's base
/// unit (ADR 0002): 1 is `1000`, 0.5 is `500`, a carton of 12 is `12000`.
///
/// No floating point is used anywhere in formatting or parsing.
abstract final class Quantity {
  /// Formats thousandths as `12`, `0.5` or `1,250.125`: no trailing zeros.
  static String format(int milli) {
    final negative = milli < 0;
    final abs = milli.abs();
    final whole = abs ~/ 1000;
    final fraction = (abs % 1000).toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');
    final grouped = _group(whole);
    return '${negative ? '-' : ''}$grouped${fraction.isEmpty ? '' : '.$fraction'}';
  }

  /// Parses user input such as `12`, `0.5` or `1,250.125` into thousandths.
  /// Returns null for invalid or negative input, or more than three decimals.
  static int? parse(String input) {
    final text = input.trim().replaceAll(',', '').replaceAll(' ', '');
    final match = RegExp(r'^(\d+)(?:\.(\d{0,3}))?$').firstMatch(text);
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(3, '0');
    return whole * 1000 + int.parse(fraction);
  }

  static String _group(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
