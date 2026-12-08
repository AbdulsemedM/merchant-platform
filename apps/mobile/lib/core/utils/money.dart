/// Money is an integer number of santim (1 Birr = 100 santim). See ADR 0002.
///
/// No floating point is used anywhere in formatting or parsing.
abstract final class Money {
  /// Formats santim as `1,234.50`. Negative amounts get a leading `-`.
  static String format(int santim) {
    final negative = santim < 0;
    final abs = santim.abs();
    final birr = abs ~/ 100;
    final cents = (abs % 100).toString().padLeft(2, '0');
    return '${negative ? '-' : ''}${_group(birr)}.$cents';
  }

  /// Parses user input such as `1234`, `1,234.5` or `0.75` into santim.
  /// Returns null for invalid input or more than two decimal places.
  static int? parse(String input) {
    final text = input.trim().replaceAll(',', '').replaceAll(' ', '');
    final match = RegExp(r'^(-?)(\d+)(?:\.(\d{0,2}))?$').firstMatch(text);
    if (match == null) return null;
    final birr = int.parse(match.group(2)!);
    final fraction = (match.group(3) ?? '').padRight(2, '0');
    final value = birr * 100 + int.parse(fraction);
    return match.group(1) == '-' ? -value : value;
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
