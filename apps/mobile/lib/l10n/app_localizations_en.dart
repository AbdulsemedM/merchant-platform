// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Stock';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeSubtitle =>
      'Know what you have, know what you sell, and know where your money goes.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueAction => 'Continue';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get calendarLabel => 'Calendar';

  @override
  String get calendarEthiopian => 'Ethiopian';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get todayLabel => 'Today';

  @override
  String get homeSell => 'Sell';

  @override
  String get homeStock => 'Stock';

  @override
  String get homeMoney => 'Money';

  @override
  String get homeCustomers => 'Customers';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get todaySales => 'Today\'s sales';

  @override
  String moneyAmount(String amount) {
    return '$amount Birr';
  }
}
