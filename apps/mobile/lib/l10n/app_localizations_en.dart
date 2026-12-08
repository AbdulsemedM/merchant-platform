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

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInPrompt => 'Enter your email or phone number';

  @override
  String get signInHint => 'name@example.com or 09…';

  @override
  String get signInExplain => 'We\'ll send a 6-digit code to your email.';

  @override
  String get codeTitle => 'Enter the code';

  @override
  String codeSentTo(String identifier) {
    return 'We sent a code to the email linked to $identifier.';
  }

  @override
  String get codeResend => 'Send a new code';

  @override
  String codeResendIn(int seconds) {
    return 'Send a new code in $seconds s';
  }

  @override
  String get codeCheckSpam => 'Can\'t find it? Check your spam folder.';

  @override
  String errorCodeInvalid(int count) {
    return 'The code is not correct. $count tries left.';
  }

  @override
  String get errorCodeExpired => 'This code has expired. Request a new one.';

  @override
  String errorTooManyRequests(int seconds) {
    return 'Too many tries. Wait $seconds seconds.';
  }

  @override
  String get errorInvalidIdentifier =>
      'Enter an email address or an Ethiopian mobile number.';

  @override
  String get errorNoConnection =>
      'No internet connection. Connect and try again. Your saved work is safe.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get errorRequired => 'Required';

  @override
  String get errorInvalidPhone =>
      'Enter an Ethiopian mobile number (09… or 07…).';

  @override
  String get errorPhoneTaken =>
      'This number is linked to another account. Sign in with email or contact support.';

  @override
  String get errorPhoneRequired => 'Enter the business phone number.';

  @override
  String get retryAction => 'Try again';

  @override
  String get saveAction => 'Save';

  @override
  String get profileTitle => 'About you';

  @override
  String get nameLabel => 'Your name';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHelper => 'You can also sign in with this number.';

  @override
  String get businessesTitle => 'Your businesses';

  @override
  String get invitationsTitle => 'Invitations';

  @override
  String invitationFrom(String business) {
    return '$business invited you';
  }

  @override
  String get acceptAction => 'Accept';

  @override
  String get createBusinessAction => 'Create a business';

  @override
  String noBusinessYet(String email) {
    return 'You don\'t belong to a business yet. Create one, or ask your employer to invite $email.';
  }

  @override
  String get createBusinessTitle => 'New business';

  @override
  String get businessNameLabel => 'Business name';

  @override
  String get businessPhoneLabel => 'Business phone';

  @override
  String get businessTypeLabel => 'Type of business (optional)';

  @override
  String get businessTypeWholesale => 'Wholesale';

  @override
  String get businessTypeMiniMarket => 'Mini-market';

  @override
  String get businessTypeShop => 'Shop';

  @override
  String get businessTypeOther => 'Other';

  @override
  String get firstLocationLabel => 'Name of your first shop';

  @override
  String get mainShopDefault => 'Main shop';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get switchBusinessAction => 'Switch business';

  @override
  String get pinSetTitle => 'Choose a PIN';

  @override
  String get pinConfirmTitle => 'Enter the PIN again';

  @override
  String get pinSetExplain =>
      '4 to 6 digits. You\'ll use it to open the app on this phone, even without internet.';

  @override
  String get pinMismatch => 'The PINs don\'t match. Try again.';

  @override
  String get pinEnterTitle => 'Enter your PIN';

  @override
  String get pinWrong => 'Wrong PIN.';

  @override
  String pinLocked(int seconds) {
    return 'Too many wrong tries. Wait $seconds s.';
  }

  @override
  String get pinDisabled =>
      'Too many wrong tries. Sign in with your email or phone again.';

  @override
  String get lockTitle => 'Who is using the app?';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get forgotPin => 'Forgot PIN? Sign in again';

  @override
  String get lockAction => 'Lock';

  @override
  String noticeAccessRemoved(String business) {
    return 'Your access to $business was removed.';
  }

  @override
  String noticeDeviceRevoked(String business) {
    return 'This phone was removed from $business.';
  }
}
