// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'Stock';

  @override
  String get welcomeTitle => 'እንኳን ደህና መጡ';

  @override
  String get welcomeSubtitle => 'ያለዎትን ይወቁ፣ የሚሸጡትን ይወቁ፣ ገንዘብዎ የት እንደሚሄድ ይወቁ።';

  @override
  String get chooseLanguage => 'ቋንቋ ይምረጡ';

  @override
  String get continueAction => 'ቀጥል';

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get languageLabel => 'ቋንቋ';

  @override
  String get calendarLabel => 'የቀን አቆጣጠር';

  @override
  String get calendarEthiopian => 'የኢትዮጵያ';

  @override
  String get calendarGregorian => 'የፈረንጅ';

  @override
  String get todayLabel => 'ዛሬ';

  @override
  String get homeSell => 'ሽያጭ';

  @override
  String get homeStock => 'ዕቃ';

  @override
  String get homeMoney => 'ገንዘብ';

  @override
  String get homeCustomers => 'ደንበኞች';

  @override
  String get comingSoon => 'በቅርቡ ይመጣል';

  @override
  String get todaySales => 'የዛሬ ሽያጭ';

  @override
  String moneyAmount(String amount) {
    return '$amount ብር';
  }
}
