/// Ethiopian (Ge'ez) calendar date, converted through the Julian Day Number.
///
/// The Ethiopian year has 12 months of 30 days and a 13th month, Pagume,
/// of 5 days (6 in a leap year). A year is leap when `year % 4 == 3`.
/// Era: Amete Mihret (the era in everyday use in Ethiopia).
class EthiopianDate {
  const EthiopianDate(this.year, this.month, this.day)
      : assert(month >= 1 && month <= 13),
        assert(day >= 1 && day <= 30);

  final int year;

  /// 1 = Meskerem … 12 = Nehase, 13 = Pagume.
  final int month;
  final int day;

  /// Julian Day Number of the day before Meskerem 1, year 1 (Amete Mihret),
  /// minus 365 — the constant used by the standard conversion formulas.
  static const int _jdEpochOffset = 1723856;

  /// Julian Day Number of 1970-01-01.
  static const int _unixEpochJdn = 2440588;

  static bool isLeapYear(int year) => year % 4 == 3;

  static int daysInMonth(int year, int month) {
    if (month < 13) return 30;
    return isLeapYear(year) ? 6 : 5;
  }

  /// Converts a calendar date (time of day and time zone are ignored; pass a
  /// date already in the user's local zone).
  factory EthiopianDate.fromGregorian(DateTime date) =>
      EthiopianDate.fromJdn(_gregorianToJdn(date));

  factory EthiopianDate.fromJdn(int jdn) {
    final r = _mod(jdn - _jdEpochOffset, 1461);
    final n = _mod(r, 365) + 365 * (r ~/ 1460);
    final year = 4 * _floorDiv(jdn - _jdEpochOffset, 1461) + r ~/ 365 - r ~/ 1460;
    final month = n ~/ 30 + 1;
    final day = _mod(n, 30) + 1;
    return EthiopianDate(year, month, day);
  }

  int toJdn() =>
      (_jdEpochOffset + 365) + 365 * (year - 1) + _floorDiv(year, 4) + 30 * month + day - 31;

  /// Gregorian date at midnight UTC of the same day.
  DateTime toGregorian() =>
      DateTime.fromMillisecondsSinceEpoch((toJdn() - _unixEpochJdn) * Duration.millisecondsPerDay, isUtc: true);

  static int _gregorianToJdn(DateTime date) {
    final utcMidnight = DateTime.utc(date.year, date.month, date.day);
    return _floorDiv(utcMidnight.millisecondsSinceEpoch, Duration.millisecondsPerDay) + _unixEpochJdn;
  }

  static int _floorDiv(int a, int b) => (a - _mod(a, b)) ~/ b;
  static int _mod(int a, int b) => ((a % b) + b) % b;

  @override
  bool operator ==(Object other) =>
      other is EthiopianDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'EthiopianDate($year-$month-$day)';
}
