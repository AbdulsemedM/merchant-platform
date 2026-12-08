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

  @override
  String get signInTitle => 'ይግቡ';

  @override
  String get signInPrompt => 'ኢሜይልዎን ወይም ስልክ ቁጥርዎን ያስገቡ';

  @override
  String get signInHint => 'name@example.com ወይም 09…';

  @override
  String get signInExplain => 'ባለ 6 አሃዝ ኮድ ወደ ኢሜይልዎ እንልካለን።';

  @override
  String get codeTitle => 'ኮዱን ያስገቡ';

  @override
  String codeSentTo(String identifier) {
    return 'ከ$identifier ጋር ወደተገናኘው ኢሜይል ኮድ ልከናል።';
  }

  @override
  String get codeResend => 'አዲስ ኮድ ላክ';

  @override
  String codeResendIn(int seconds) {
    return 'በ$seconds ሰከንድ ውስጥ አዲስ ኮድ መላክ ይችላሉ';
  }

  @override
  String get codeCheckSpam => 'ካላገኙት የስፓም (spam) ማህደርዎን ይመልከቱ።';

  @override
  String errorCodeInvalid(int count) {
    return 'ኮዱ ትክክል አይደለም። $count ሙከራ ቀርቷል።';
  }

  @override
  String get errorCodeExpired => 'ይህ ኮድ ጊዜው አልፏል። አዲስ ኮድ ይጠይቁ።';

  @override
  String errorTooManyRequests(int seconds) {
    return 'ብዙ ሙከራዎች ተደርገዋል። $seconds ሰከንድ ይጠብቁ።';
  }

  @override
  String get errorInvalidIdentifier => 'ኢሜይል ወይም የኢትዮጵያ ሞባይል ቁጥር ያስገቡ።';

  @override
  String get errorNoConnection =>
      'የኢንተርኔት ግንኙነት የለም። ይገናኙና እንደገና ይሞክሩ። የተቀመጠ ስራዎ አይጠፋም።';

  @override
  String get errorGeneric => 'ችግር ተፈጥሯል። እንደገና ይሞክሩ።';

  @override
  String get errorRequired => 'ያስፈልጋል';

  @override
  String get errorInvalidPhone => 'የኢትዮጵያ ሞባይል ቁጥር ያስገቡ (09… ወይም 07…)።';

  @override
  String get errorPhoneTaken =>
      'ይህ ቁጥር ከሌላ መለያ ጋር ተገናኝቷል። በኢሜይል ይግቡ ወይም ድጋፍ ሰጪን ያነጋግሩ።';

  @override
  String get errorPhoneRequired => 'የንግዱን ስልክ ቁጥር ያስገቡ።';

  @override
  String get retryAction => 'እንደገና ሞክር';

  @override
  String get saveAction => 'አስቀምጥ';

  @override
  String get profileTitle => 'ስለ እርስዎ';

  @override
  String get nameLabel => 'ስምዎ';

  @override
  String get phoneLabel => 'ስልክ ቁጥር';

  @override
  String get phoneHelper => 'በዚህ ቁጥርም መግባት ይችላሉ።';

  @override
  String get businessesTitle => 'የእርስዎ ንግዶች';

  @override
  String get invitationsTitle => 'ግብዣዎች';

  @override
  String invitationFrom(String business) {
    return '$business ጋብዞዎታል';
  }

  @override
  String get acceptAction => 'ተቀበል';

  @override
  String get createBusinessAction => 'ንግድ ይፍጠሩ';

  @override
  String noBusinessYet(String email) {
    return 'እስካሁን የየትኛውም ንግድ አባል አይደሉም። ንግድ ይፍጠሩ፣ ወይም አሰሪዎ $emailን እንዲጋብዝ ይጠይቁ።';
  }

  @override
  String get createBusinessTitle => 'አዲስ ንግድ';

  @override
  String get businessNameLabel => 'የንግድ ስም';

  @override
  String get businessPhoneLabel => 'የንግድ ስልክ';

  @override
  String get businessTypeLabel => 'የንግድ ዓይነት (አማራጭ)';

  @override
  String get businessTypeWholesale => 'ጅምላ';

  @override
  String get businessTypeMiniMarket => 'ሚኒ ማርኬት';

  @override
  String get businessTypeShop => 'ሱቅ';

  @override
  String get businessTypeOther => 'ሌላ';

  @override
  String get firstLocationLabel => 'የመጀመሪያ ሱቅዎ ስም';

  @override
  String get mainShopDefault => 'ዋና ሱቅ';

  @override
  String get signOutAction => 'ውጣ';

  @override
  String get switchBusinessAction => 'ንግድ ቀይር';

  @override
  String get pinSetTitle => 'ፒን ይምረጡ';

  @override
  String get pinConfirmTitle => 'ፒኑን እንደገና ያስገቡ';

  @override
  String get pinSetExplain =>
      'ከ4 እስከ 6 አሃዝ። በዚህ ስልክ መተግበሪያውን ለመክፈት ይጠቀሙበታል፤ ያለ ኢንተርኔትም ይሰራል።';

  @override
  String get pinMismatch => 'ፒኖቹ አይመሳሰሉም። እንደገና ይሞክሩ።';

  @override
  String get pinEnterTitle => 'ፒንዎን ያስገቡ';

  @override
  String get pinWrong => 'ፒኑ ትክክል አይደለም።';

  @override
  String pinLocked(int seconds) {
    return 'ብዙ የተሳሳቱ ሙከራዎች። $seconds ሰከንድ ይጠብቁ።';
  }

  @override
  String get pinDisabled => 'ብዙ የተሳሳቱ ሙከራዎች። በኢሜይል ወይም በስልክ ቁጥርዎ እንደገና ይግቡ።';

  @override
  String get lockTitle => 'መተግበሪያውን ማን እየተጠቀመ ነው?';

  @override
  String get useAnotherAccount => 'ሌላ መለያ ይጠቀሙ';

  @override
  String get forgotPin => 'ፒን ረሱ? እንደገና ይግቡ';

  @override
  String get lockAction => 'ቆልፍ';

  @override
  String noticeAccessRemoved(String business) {
    return 'ወደ $business ያለዎት መዳረሻ ተወግዷል።';
  }

  @override
  String noticeDeviceRevoked(String business) {
    return 'ይህ ስልክ ከ$business ተወግዷል።';
  }
}
