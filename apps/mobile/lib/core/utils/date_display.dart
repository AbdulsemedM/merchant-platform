import 'ethiopian_date.dart';

enum CalendarSystem { ethiopian, gregorian }

/// Formats dates for display in the user's language and calendar.
///
/// Month names are kept here rather than taken from `intl`, because `intl`
/// has no Afaan Oromoo data and no Ethiopian calendar. Names need review by
/// native speakers (spec §4.2).
class DateDisplay {
  const DateDisplay({required this.languageCode, required this.calendar});

  final String languageCode;
  final CalendarSystem calendar;

  String format(DateTime date) {
    final local = date.toLocal();
    switch (calendar) {
      case CalendarSystem.ethiopian:
        final e = EthiopianDate.fromGregorian(local);
        return '${e.day} ${_ethiopianMonths[_lang]![e.month - 1]} ${e.year}';
      case CalendarSystem.gregorian:
        return '${local.day} ${_gregorianMonths[_lang]![local.month - 1]} ${local.year}';
    }
  }

  /// Local midnight at the start of [date]'s month in this calendar, or of
  /// the month [ago] months before it. Pagume is a month too.
  DateTime monthStart(DateTime date, {int ago = 0}) {
    final local = date.toLocal();
    switch (calendar) {
      case CalendarSystem.ethiopian:
        final e = EthiopianDate.fromGregorian(local);
        final month = e.year * 13 + e.month - 1 - ago;
        final first = EthiopianDate(month ~/ 13, month % 13 + 1, 1).toGregorian();
        return DateTime(first.year, first.month, first.day);
      case CalendarSystem.gregorian:
        return DateTime(local.year, local.month - ago);
    }
  }

  /// `14:05`.
  String time(DateTime at) {
    final local = at.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String get _lang => _ethiopianMonths.containsKey(languageCode) ? languageCode : 'en';

  static const Map<String, List<String>> _ethiopianMonths = {
    'en': [
      'Meskerem', 'Tikimt', 'Hidar', 'Tahsas', 'Tir', 'Yekatit', 'Megabit',
      'Miyazia', 'Ginbot', 'Sene', 'Hamle', 'Nehase', 'Pagume',
    ],
    'am': [
      'መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ', 'ጥር', 'የካቲት', 'መጋቢት',
      'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜን',
    ],
    'om': [
      'Fulbaana', 'Onkoloolessa', 'Sadaasa', 'Muddee', 'Amajjii', 'Guraandhala', 'Bitootessa',
      'Ebla', 'Caamsaa', 'Waxabajjii', 'Adoolessa', 'Hagayya', 'Qaammee',
    ],
  };

  static const Map<String, List<String>> _gregorianMonths = {
    'en': [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ],
    'am': [
      'ጃንዩወሪ', 'ፌብሩወሪ', 'ማርች', 'ኤፕሪል', 'ሜይ', 'ጁን',
      'ጁላይ', 'ኦገስት', 'ሴፕቴምበር', 'ኦክቶበር', 'ኖቬምበር', 'ዲሴምበር',
    ],
    'om': [
      'Amajjii', 'Guraandhala', 'Bitootessa', 'Ebla', 'Caamsaa', 'Waxabajjii',
      'Adoolessa', 'Hagayya', 'Fulbaana', 'Onkoloolessa', 'Sadaasa', 'Muddee',
    ],
  };
}
