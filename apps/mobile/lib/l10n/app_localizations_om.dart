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

  @override
  String get signInTitle => 'Seeni';

  @override
  String get signInPrompt => 'Imeelii ykn lakkoofsa bilbilaa kee galchi';

  @override
  String get signInHint => 'name@example.com ykn 09…';

  @override
  String get signInExplain =>
      'Koodii lakkoofsa 6 qabu imeelii keetti siif ergina.';

  @override
  String get codeTitle => 'Koodii galchi';

  @override
  String codeSentTo(String identifier) {
    return 'Imeelii $identifier waliin walqabatetti koodii ergineerra.';
  }

  @override
  String get codeResend => 'Koodii haaraa ergi';

  @override
  String codeResendIn(int seconds) {
    return 'Sekondii $seconds booda koodii haaraa erguu dandeessa';
  }

  @override
  String get codeCheckSpam => 'Yoo hin argatin, kuusaa spam kee ilaali.';

  @override
  String errorCodeInvalid(int count) {
    return 'Koodiin sirrii miti. Yaalii $count hafeera.';
  }

  @override
  String get errorCodeExpired =>
      'Koodiin kun yeroon isaa darbeera. Koodii haaraa gaafadhu.';

  @override
  String errorTooManyRequests(int seconds) {
    return 'Yaaliin baay\'ee ta\'eera. Sekondii $seconds eegi.';
  }

  @override
  String get errorInvalidIdentifier =>
      'Imeelii ykn lakkoofsa moobaayilii Itoophiyaa galchi.';

  @override
  String get errorNoConnection =>
      'Interneetiin hin jiru. Walqabadhuu irra deebi\'ii yaali. Hojiin kee olkaa\'ame hin badu.';

  @override
  String get errorGeneric => 'Rakkoon uumameera. Irra deebi\'ii yaali.';

  @override
  String get errorRequired => 'Barbaachisaa dha';

  @override
  String get errorInvalidPhone =>
      'Lakkoofsa moobaayilii Itoophiyaa galchi (09… ykn 07…).';

  @override
  String get errorPhoneTaken =>
      'Lakkoofsi kun herrega biraa waliin walqabateera. Imeeliin seeni ykn deeggarsa qunnami.';

  @override
  String get errorPhoneRequired => 'Lakkoofsa bilbila daldalaa galchi.';

  @override
  String get retryAction => 'Irra deebi\'ii yaali';

  @override
  String get saveAction => 'Olkaa\'i';

  @override
  String get profileTitle => 'Waa\'ee kee';

  @override
  String get nameLabel => 'Maqaa kee';

  @override
  String get phoneLabel => 'Lakkoofsa bilbilaa';

  @override
  String get phoneHelper => 'Lakkoofsa kanaanis seenuu dandeessa.';

  @override
  String get businessesTitle => 'Daldaloota kee';

  @override
  String get invitationsTitle => 'Affeerraawwan';

  @override
  String invitationFrom(String business) {
    return '$business si affeereera';
  }

  @override
  String get acceptAction => 'Fudhadhu';

  @override
  String get createBusinessAction => 'Daldala uumi';

  @override
  String noBusinessYet(String email) {
    return 'Ammaaf miseensa daldala kamiyyuu miti. Daldala uumi, ykn hojjechiisaan kee $email akka affeeru gaafadhu.';
  }

  @override
  String get createBusinessTitle => 'Daldala haaraa';

  @override
  String get businessNameLabel => 'Maqaa daldalaa';

  @override
  String get businessPhoneLabel => 'Bilbila daldalaa';

  @override
  String get businessTypeLabel => 'Gosa daldalaa (filannoo)';

  @override
  String get businessTypeWholesale => 'Jumlaa';

  @override
  String get businessTypeMiniMarket => 'Mini-maarkeetii';

  @override
  String get businessTypeShop => 'Suuqii';

  @override
  String get businessTypeOther => 'Kan biraa';

  @override
  String get firstLocationLabel => 'Maqaa suuqii kee isa jalqabaa';

  @override
  String get mainShopDefault => 'Suuqii guddaa';

  @override
  String get signOutAction => 'Ba\'i';

  @override
  String get switchBusinessAction => 'Daldala jijjiiri';

  @override
  String get pinSetTitle => 'PIN filadhu';

  @override
  String get pinConfirmTitle => 'PIN irra deebi\'ii galchi';

  @override
  String get pinSetExplain =>
      'Lakkoofsa 4 hanga 6. Bilbila kana irratti appii banuuf itti fayyadamta, interneetii malees.';

  @override
  String get pinMismatch => 'PIN-oonni wal hin simne. Irra deebi\'ii yaali.';

  @override
  String get pinEnterTitle => 'PIN kee galchi';

  @override
  String get pinWrong => 'PIN dogoggora.';

  @override
  String pinLocked(int seconds) {
    return 'Yaaliin dogoggoraa baay\'ate. Sekondii $seconds eegi.';
  }

  @override
  String get pinDisabled =>
      'Yaaliin dogoggoraa baay\'ate. Imeelii ykn bilbilaan irra deebi\'ii seeni.';

  @override
  String get lockTitle => 'Appii kan fayyadamaa jiru eenyu?';

  @override
  String get useAnotherAccount => 'Herrega biraa fayyadami';

  @override
  String get forgotPin => 'PIN irraanfatte? Irra deebi\'ii seeni';

  @override
  String get lockAction => 'Cufi';

  @override
  String noticeAccessRemoved(String business) {
    return 'Seensi kee gara $business haqameera.';
  }

  @override
  String noticeDeviceRevoked(String business) {
    return 'Bilbilli kun $business irraa haqameera.';
  }
}
