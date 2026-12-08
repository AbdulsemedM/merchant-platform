// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appTitle => 'Stock';

  @override
  String get welcomeTitle => 'Baga nagaan dhuftan';

  @override
  String get welcomeSubtitle =>
      'Waan qabdu beeki, waan gurgurtu beeki, maallaqni kee eessa akka deemu beeki.';

  @override
  String get chooseLanguage => 'Afaan kee filadhu';

  @override
  String get continueAction => 'Itti fufi';

  @override
  String get settingsTitle => 'Qindaa\'ina';

  @override
  String get languageLabel => 'Afaan';

  @override
  String get calendarLabel => 'Lakkoofsa guyyaa';

  @override
  String get calendarEthiopian => 'Itoophiyaa';

  @override
  String get calendarGregorian => 'Faranjii';

  @override
  String get todayLabel => 'Har\'a';

  @override
  String get homeSell => 'Gurgurtaa';

  @override
  String get homeStock => 'Meeshaa';

  @override
  String get homeMoney => 'Maallaqa';

  @override
  String get homeCustomers => 'Maamiltoota';

  @override
  String get comingSoon => 'Dhiheenyatti ni dhufa';

  @override
  String get todaySales => 'Gurgurtaa har\'aa';

  @override
  String moneyAmount(String amount) {
    return '$amount Birrii';
  }
}
