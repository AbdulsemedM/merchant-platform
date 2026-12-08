import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/date_display.dart';

/// Languages offered in the app, with their names written in that language.
const supportedLanguages = <String, String>{
  'am': 'አማርኛ',
  'om': 'Afaan Oromoo',
  'en': 'English',
};

/// Per-user display preferences, stored on the device.
@immutable
class AppSettings {
  const AppSettings({this.languageCode, this.calendarOverride});

  /// Null until the user has picked a language on first launch.
  final String? languageCode;

  /// Null means "use the default for the language".
  final CalendarSystem? calendarOverride;

  bool get hasChosenLanguage => languageCode != null;

  Locale get locale => Locale(languageCode ?? 'am');

  /// Ethiopian calendar by default for Amharic and Afaan Oromoo (D-017).
  CalendarSystem get calendar =>
      calendarOverride ?? (locale.languageCode == 'en' ? CalendarSystem.gregorian : CalendarSystem.ethiopian);

  DateDisplay get dateDisplay => DateDisplay(languageCode: locale.languageCode, calendar: calendar);
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in bootstrap'),
);

final appSettingsProvider = NotifierProvider<AppSettingsController, AppSettings>(AppSettingsController.new);

class AppSettingsController extends Notifier<AppSettings> {
  static const _languageKey = 'settings.language';
  static const _calendarKey = 'settings.calendar';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final language = _prefs.getString(_languageKey);
    final calendarName = _prefs.getString(_calendarKey);
    return AppSettings(
      languageCode: supportedLanguages.containsKey(language) ? language : null,
      calendarOverride: CalendarSystem.values.where((c) => c.name == calendarName).firstOrNull,
    );
  }

  Future<void> setLanguage(String languageCode) async {
    assert(supportedLanguages.containsKey(languageCode));
    state = AppSettings(languageCode: languageCode, calendarOverride: state.calendarOverride);
    await _prefs.setString(_languageKey, languageCode);
  }

  Future<void> setCalendar(CalendarSystem calendar) async {
    state = AppSettings(languageCode: state.languageCode, calendarOverride: calendar);
    await _prefs.setString(_calendarKey, calendar.name);
  }
}
