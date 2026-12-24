import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
  ];

  /// The product's name. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Vexon'**
  String get appTitle;

  /// The brand tagline, under the name on the first screens.
  ///
  /// In en, this message translates to:
  /// **'Everything your business needs.'**
  String get appTagline;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Know what you have, know what you sell, and know where your money goes.'**
  String get welcomeSubtitle;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @calendarLabel.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarLabel;

  /// No description provided for @calendarEthiopian.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian'**
  String get calendarEthiopian;

  /// No description provided for @calendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarGregorian;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @homeSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get homeSell;

  /// No description provided for @homeStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get homeStock;

  /// No description provided for @homeMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get homeMoney;

  /// No description provided for @homeCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get homeCustomers;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @todaySales.
  ///
  /// In en, this message translates to:
  /// **'Sold today on this phone'**
  String get todaySales;

  /// An amount of money in Ethiopian Birr. amount is already formatted, e.g. 1,234.50
  ///
  /// In en, this message translates to:
  /// **'{amount} Birr'**
  String moneyAmount(String amount);

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone number'**
  String get signInPrompt;

  /// No description provided for @signInHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com or 09…'**
  String get signInHint;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to the email linked to {identifier}.'**
  String codeSentTo(String identifier);

  /// No description provided for @codeResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get codeResend;

  /// No description provided for @codeResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {seconds} s'**
  String codeResendIn(int seconds);

  /// No description provided for @codeCheckSpam.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Check your spam folder.'**
  String get codeCheckSpam;

  /// No description provided for @errorCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is not correct. {count} tries left.'**
  String errorCodeInvalid(int count);

  /// No description provided for @errorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one.'**
  String get errorCodeExpired;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait {seconds} seconds.'**
  String errorTooManyRequests(int seconds);

  /// No description provided for @errorInvalidIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address or an Ethiopian mobile number.'**
  String get errorInvalidIdentifier;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Connect and try again. Your saved work is safe.'**
  String get errorNoConnection;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get errorRequired;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter an Ethiopian mobile number (09… or 07…).'**
  String get errorInvalidPhone;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This number is linked to another account. Sign in with email or contact support.'**
  String get errorPhoneTaken;

  /// No description provided for @errorPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the business phone number.'**
  String get errorPhoneRequired;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get profileTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phoneHelper.
  ///
  /// In en, this message translates to:
  /// **'You can also sign in with this number.'**
  String get phoneHelper;

  /// No description provided for @businessesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your businesses'**
  String get businessesTitle;

  /// No description provided for @invitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitationsTitle;

  /// No description provided for @invitationFrom.
  ///
  /// In en, this message translates to:
  /// **'{business} invited you'**
  String invitationFrom(String business);

  /// No description provided for @acceptAction.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptAction;

  /// No description provided for @createBusinessAction.
  ///
  /// In en, this message translates to:
  /// **'Create a business'**
  String get createBusinessAction;

  /// No description provided for @noBusinessYet.
  ///
  /// In en, this message translates to:
  /// **'You don\'t belong to a business yet. Create one, or ask your employer to invite {email}.'**
  String noBusinessYet(String email);

  /// No description provided for @createBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'New business'**
  String get createBusinessTitle;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameLabel;

  /// No description provided for @businessPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Business phone'**
  String get businessPhoneLabel;

  /// No description provided for @businessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type of business (optional)'**
  String get businessTypeLabel;

  /// No description provided for @businessTypeWholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get businessTypeWholesale;

  /// No description provided for @businessTypeMiniMarket.
  ///
  /// In en, this message translates to:
  /// **'Mini-market'**
  String get businessTypeMiniMarket;

  /// No description provided for @businessTypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get businessTypeShop;

  /// No description provided for @businessTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get businessTypeOther;

  /// No description provided for @firstLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Name of your first shop'**
  String get firstLocationLabel;

  /// No description provided for @mainShopDefault.
  ///
  /// In en, this message translates to:
  /// **'Main shop'**
  String get mainShopDefault;

  /// No description provided for @signOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutAction;

  /// No description provided for @switchBusinessAction.
  ///
  /// In en, this message translates to:
  /// **'Switch business'**
  String get switchBusinessAction;

  /// No description provided for @pinSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get pinSetTitle;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get pinConfirmTitle;

  /// No description provided for @pinSetExplain.
  ///
  /// In en, this message translates to:
  /// **'4 to 6 digits. You\'ll use it to open the app on this phone, even without internet.'**
  String get pinSetExplain;

  /// No description provided for @pinDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete the last digit'**
  String get pinDeleteDigit;

  /// No description provided for @pinConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm the PIN'**
  String get pinConfirmAction;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match. Try again.'**
  String get pinMismatch;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN.'**
  String get pinWrong;

  /// No description provided for @pinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Wait {seconds} s.'**
  String pinLocked(int seconds);

  /// No description provided for @pinDisabled.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Sign in with your email or phone again.'**
  String get pinDisabled;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is using the app?'**
  String get lockTitle;

  /// No description provided for @useAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get useAnotherAccount;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Sign in again'**
  String get forgotPin;

  /// No description provided for @lockAction.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockAction;

  /// No description provided for @noticeAccessRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your access to {business} was removed.'**
  String noticeAccessRemoved(String business);

  /// No description provided for @noticeDeviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'This phone was removed from {business}.'**
  String noticeDeviceRevoked(String business);

  /// No description provided for @errorVersionConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this. Go back and try again.'**
  String get errorVersionConflict;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errorPermissionDenied;

  /// No description provided for @errorLastOwner.
  ///
  /// In en, this message translates to:
  /// **'A business needs at least one owner.'**
  String get errorLastOwner;

  /// No description provided for @errorMemberExists.
  ///
  /// In en, this message translates to:
  /// **'This email is already a member or has been invited.'**
  String get errorMemberExists;

  /// No description provided for @errorNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'This person hasn\'t accepted the invitation yet.'**
  String get errorNotAccepted;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Choose a role for the whole business or for at least one location.'**
  String get errorNeedsAccess;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @locationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locationsTitle;

  /// No description provided for @addLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocationAction;

  /// No description provided for @newLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'New location'**
  String get newLocationTitle;

  /// No description provided for @editLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit location'**
  String get editLocationTitle;

  /// No description provided for @locationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get locationNameLabel;

  /// No description provided for @locationKindShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get locationKindShop;

  /// No description provided for @locationKindWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get locationKindWarehouse;

  /// No description provided for @locationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Short code'**
  String get locationCodeLabel;

  /// No description provided for @locationCodeHelperNew.
  ///
  /// In en, this message translates to:
  /// **'2 to 4 letters or digits, used in receipt numbers. Leave it empty and we\'ll choose one.'**
  String get locationCodeHelperNew;

  /// No description provided for @locationCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'2 to 4 letters or digits, used in receipt numbers.'**
  String get locationCodeHelper;

  /// No description provided for @locationCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 2 to 4 letters or digits.'**
  String get locationCodeInvalid;

  /// No description provided for @locationCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'Another location uses this code. Try {suggestion}.'**
  String locationCodeTaken(String suggestion);

  /// No description provided for @locationCanSell.
  ///
  /// In en, this message translates to:
  /// **'Sales happen here'**
  String get locationCanSell;

  /// No description provided for @locationCanSellShort.
  ///
  /// In en, this message translates to:
  /// **'Sells'**
  String get locationCanSellShort;

  /// No description provided for @locationActive.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get locationActive;

  /// No description provided for @locationActiveHelper.
  ///
  /// In en, this message translates to:
  /// **'Turn off to stop using it. Its history is kept.'**
  String get locationActiveHelper;

  /// No description provided for @locationInactive.
  ///
  /// In en, this message translates to:
  /// **'Not in use'**
  String get locationInactive;

  /// No description provided for @employeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesTitle;

  /// No description provided for @inviteEmployeeAction.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get inviteEmployeeAction;

  /// No description provided for @inviteEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get inviteEmployeeTitle;

  /// No description provided for @editEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get editEmployeeTitle;

  /// No description provided for @employeeEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Their email'**
  String get employeeEmailLabel;

  /// No description provided for @employeeEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'They sign in with this email to accept.'**
  String get employeeEmailHelper;

  /// No description provided for @employeeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get employeeNameLabel;

  /// No description provided for @sendInvitationAction.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get sendInvitationAction;

  /// No description provided for @inviteSentTo.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}.'**
  String inviteSentTo(String email);

  /// No description provided for @accessLabel.
  ///
  /// In en, this message translates to:
  /// **'What they can do'**
  String get accessLabel;

  /// No description provided for @accessChosenLocations.
  ///
  /// In en, this message translates to:
  /// **'Chosen locations'**
  String get accessChosenLocations;

  /// No description provided for @accessWholeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Whole business'**
  String get accessWholeBusiness;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleStorekeeper.
  ///
  /// In en, this message translates to:
  /// **'Storekeeper'**
  String get roleStorekeeper;

  /// No description provided for @roleNone.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get roleNone;

  /// No description provided for @permissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Change permissions for this person'**
  String get permissionsLabel;

  /// No description provided for @permissionsExplain.
  ///
  /// In en, this message translates to:
  /// **'Changes apply at every location they work at.'**
  String get permissionsExplain;

  /// No description provided for @permissionDefault.
  ///
  /// In en, this message translates to:
  /// **'As their role'**
  String get permissionDefault;

  /// No description provided for @permissionAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permissionAllowed;

  /// No description provided for @permissionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get permissionRemoved;

  /// No description provided for @permSalesCreate.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get permSalesCreate;

  /// No description provided for @permSalesDiscount.
  ///
  /// In en, this message translates to:
  /// **'Give discounts'**
  String get permSalesDiscount;

  /// No description provided for @permPricesChange.
  ///
  /// In en, this message translates to:
  /// **'Change prices'**
  String get permPricesChange;

  /// No description provided for @permCostsView.
  ///
  /// In en, this message translates to:
  /// **'See cost price and profit'**
  String get permCostsView;

  /// No description provided for @permPaymentsCustomerCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect from customers'**
  String get permPaymentsCustomerCollect;

  /// No description provided for @permPaymentsSupplierPay.
  ///
  /// In en, this message translates to:
  /// **'Pay suppliers'**
  String get permPaymentsSupplierPay;

  /// No description provided for @permExpensesRecord.
  ///
  /// In en, this message translates to:
  /// **'Record expenses'**
  String get permExpensesRecord;

  /// No description provided for @permStockView.
  ///
  /// In en, this message translates to:
  /// **'See stock'**
  String get permStockView;

  /// No description provided for @permStockReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive stock'**
  String get permStockReceive;

  /// No description provided for @permStockAdjust.
  ///
  /// In en, this message translates to:
  /// **'Correct stock'**
  String get permStockAdjust;

  /// No description provided for @permStockCount.
  ///
  /// In en, this message translates to:
  /// **'Count stock'**
  String get permStockCount;

  /// No description provided for @permTransfersApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve transfers'**
  String get permTransfersApprove;

  /// No description provided for @permReportsLocation.
  ///
  /// In en, this message translates to:
  /// **'Reports for their locations'**
  String get permReportsLocation;

  /// No description provided for @permReportsConsolidated.
  ///
  /// In en, this message translates to:
  /// **'Reports for the whole business'**
  String get permReportsConsolidated;

  /// No description provided for @permEmployeesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage employees'**
  String get permEmployeesManage;

  /// No description provided for @permLocationsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage locations'**
  String get permLocationsManage;

  /// No description provided for @permDevicesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage phones'**
  String get permDevicesManage;

  /// No description provided for @permDataExport.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get permDataExport;

  /// No description provided for @statusInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited, not accepted yet'**
  String get statusInvited;

  /// No description provided for @statusDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get statusDeactivated;

  /// No description provided for @deactivateAction.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateAction;

  /// No description provided for @reactivateAction.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivateAction;

  /// No description provided for @cancelInvitationAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get cancelInvitationAction;

  /// No description provided for @deactivateConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to {business} right away. Their history is kept.'**
  String deactivateConfirm(String name, String business);

  /// No description provided for @cancelInvitationConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be able to join with this invitation.'**
  String cancelInvitationConfirm(String name);

  /// No description provided for @employeeReadOnlySelf.
  ///
  /// In en, this message translates to:
  /// **'Ask an owner to change your own access.'**
  String get employeeReadOnlySelf;

  /// No description provided for @employeeReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Only an owner can change this person\'s access.'**
  String get employeeReadOnly;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get devicesTitle;

  /// No description provided for @deviceThisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get deviceThisPhone;

  /// No description provided for @deviceUnknownModel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get deviceUnknownModel;

  /// No description provided for @deviceLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String deviceLastUsed(String date);

  /// No description provided for @deviceRemovedOn.
  ///
  /// In en, this message translates to:
  /// **'Removed {date}'**
  String deviceRemovedOn(String date);

  /// No description provided for @deviceUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by {names}'**
  String deviceUsedBy(String names);

  /// No description provided for @removeDeviceAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeDeviceAction;

  /// No description provided for @removeDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {code}?'**
  String removeDeviceTitle(String code);

  /// No description provided for @removeDeviceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Everyone on this phone is signed out of {business}. Work on it that hasn\'t been sent yet will be lost.'**
  String removeDeviceConfirm(String business);

  /// No description provided for @changePinAction.
  ///
  /// In en, this message translates to:
  /// **'Change my PIN'**
  String get changePinAction;

  /// No description provided for @pinCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get pinCurrentTitle;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'Your PIN was changed.'**
  String get pinChanged;

  /// No description provided for @biometricUnlockLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get biometricUnlockLabel;

  /// No description provided for @biometricUnlockHelper.
  ///
  /// In en, this message translates to:
  /// **'Instead of typing your PIN on this phone. Your PIN still works.'**
  String get biometricUnlockHelper;

  /// No description provided for @biometricWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on fingerprint unlock?'**
  String get biometricWarningTitle;

  /// No description provided for @biometricWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone whose fingerprint is saved on this phone will be able to open your account. Turn this on only if the phone\'s fingerprints are all yours.'**
  String get biometricWarning;

  /// No description provided for @turnOnAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOnAction;

  /// No description provided for @useFingerprintAction.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useFingerprintAction;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s {name}'**
  String biometricReason(String name);

  /// No description provided for @lockAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfterLabel;

  /// No description provided for @lockAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'After {count} min without a touch'**
  String lockAfterMinutes(int count);

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncStateSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes sent'**
  String get syncStateSynced;

  /// No description provided for @syncStateSyncing.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get syncStateSyncing;

  /// No description provided for @syncStateOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline. Changes are sent when the phone is back online.'**
  String get syncStateOffline;

  /// No description provided for @syncSignInToSend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sign in to send the change waiting for {business}} other{Sign in to send the {count} changes waiting for {business}}}'**
  String syncSignInToSend(int count, String business);

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastSynced(String time);

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to be sent} other{{count} changes waiting to be sent}}'**
  String syncWaiting(int count);

  /// No description provided for @syncAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change needs your attention} other{{count} changes need your attention}}'**
  String syncAttention(int count);

  /// No description provided for @syncWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get syncWaitingTitle;

  /// No description provided for @syncChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which stays'**
  String get syncChooseTitle;

  /// No description provided for @syncFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get syncFailedTitle;

  /// No description provided for @syncNowAction.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNowAction;

  /// No description provided for @syncDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscardAction;

  /// No description provided for @syncDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard this change? It will not be sent, and it is undone on this phone.'**
  String get syncDiscardConfirm;

  /// No description provided for @syncAddLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location {name}'**
  String syncAddLocation(String name);

  /// No description provided for @syncChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change location {name}'**
  String syncChangeLocation(String name);

  /// No description provided for @syncOtherChange.
  ///
  /// In en, this message translates to:
  /// **'A change'**
  String get syncOtherChange;

  /// No description provided for @syncMadeBy.
  ///
  /// In en, this message translates to:
  /// **'{person} · {time}'**
  String syncMadeBy(String person, String time);

  /// No description provided for @syncSomeoneSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Someone who signed out'**
  String get syncSomeoneSignedOut;

  /// No description provided for @syncConflictNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} was changed on another phone. Your change was not saved.'**
  String syncConflictNotice(String name);

  /// No description provided for @unsentWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes not sent yet'**
  String get unsentWarningTitle;

  /// No description provided for @unsentWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change made on this phone hasn\'t been sent yet. If you continue, it will still be sent when someone from {business} signs in.} other{{count} changes made on this phone haven\'t been sent yet. If you continue, they will still be sent when someone from {business} signs in.}}'**
  String unsentWarning(int count, String business);

  /// No description provided for @switcherUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 not sent} other{{count} not sent}}'**
  String switcherUnsent(int count);

  /// No description provided for @errorAccessRemoved.
  ///
  /// In en, this message translates to:
  /// **'This person no longer has access to this business.'**
  String get errorAccessRemoved;

  /// No description provided for @errorActorNotOnDevice.
  ///
  /// In en, this message translates to:
  /// **'The person who made this change has not signed in on this phone.'**
  String get errorActorNotOnDevice;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get settingsSync;

  /// No description provided for @locationCodeInUse.
  ///
  /// In en, this message translates to:
  /// **'Another location uses this code.'**
  String get locationCodeInUse;

  /// No description provided for @homeProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get homeProducts;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @productsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code'**
  String get productsSearchHint;

  /// No description provided for @productsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet.'**
  String get productsEmpty;

  /// No description provided for @productsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No product matches.'**
  String get productsNoMatch;

  /// No description provided for @productsShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get productsShowArchived;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @addProductAction.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProductAction;

  /// No description provided for @newProductTitle.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProductTitle;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get editProductTitle;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productNameLabel;

  /// No description provided for @productCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productCategoryLabel;

  /// No description provided for @productNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get productNoCategory;

  /// No description provided for @productCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code (optional)'**
  String get productCodeLabel;

  /// No description provided for @productCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Up to 20 letters, digits or dashes.'**
  String get productCodeInvalid;

  /// No description provided for @productCodeInUse.
  ///
  /// In en, this message translates to:
  /// **'Another product uses this code.'**
  String get productCodeInUse;

  /// No description provided for @productTaxExempt.
  ///
  /// In en, this message translates to:
  /// **'Tax exempt'**
  String get productTaxExempt;

  /// No description provided for @productSameName.
  ///
  /// In en, this message translates to:
  /// **'There is already a product called {name}.'**
  String productSameName(String name);

  /// No description provided for @saveAnywayAction.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnywayAction;

  /// No description provided for @saveAndAddAction.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get saveAndAddAction;

  /// No description provided for @archiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveAction;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @archivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedLabel;

  /// No description provided for @unitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsLabel;

  /// No description provided for @baseUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Base unit'**
  String get baseUnitLabel;

  /// No description provided for @baseUnitHelper.
  ///
  /// In en, this message translates to:
  /// **'Stock is counted in this unit. It can\'t be changed later.'**
  String get baseUnitHelper;

  /// No description provided for @addUnitAction.
  ///
  /// In en, this message translates to:
  /// **'Add unit'**
  String get addUnitAction;

  /// No description provided for @unitOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get unitOther;

  /// No description provided for @unitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit name'**
  String get unitNameLabel;

  /// No description provided for @unitFactorLabel.
  ///
  /// In en, this message translates to:
  /// **'How many {base} in one?'**
  String unitFactorLabel(String base);

  /// No description provided for @unitFactorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0, with up to 3 decimals.'**
  String get unitFactorInvalid;

  /// No description provided for @unitEquation.
  ///
  /// In en, this message translates to:
  /// **'1 {unit} = {factor} {base}'**
  String unitEquation(String unit, String factor, String base);

  /// No description provided for @unitDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This product already has this unit.'**
  String get unitDuplicate;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitBottle.
  ///
  /// In en, this message translates to:
  /// **'bottle'**
  String get unitBottle;

  /// No description provided for @unitPacket.
  ///
  /// In en, this message translates to:
  /// **'packet'**
  String get unitPacket;

  /// No description provided for @unitCarton.
  ///
  /// In en, this message translates to:
  /// **'carton'**
  String get unitCarton;

  /// No description provided for @unitSack.
  ///
  /// In en, this message translates to:
  /// **'sack'**
  String get unitSack;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'gram'**
  String get unitGram;

  /// No description provided for @unitLitre.
  ///
  /// In en, this message translates to:
  /// **'litre'**
  String get unitLitre;

  /// No description provided for @unitMetre.
  ///
  /// In en, this message translates to:
  /// **'metre'**
  String get unitMetre;

  /// No description provided for @unitDozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get unitDozen;

  /// No description provided for @unitBundle.
  ///
  /// In en, this message translates to:
  /// **'bundle'**
  String get unitBundle;

  /// No description provided for @pricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get pricesTitle;

  /// No description provided for @priceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, with up to 2 decimals.'**
  String get priceInvalid;

  /// No description provided for @priceNone.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get priceNone;

  /// No description provided for @priceTaxIncluded.
  ///
  /// In en, this message translates to:
  /// **'incl. {tax}'**
  String priceTaxIncluded(String tax);

  /// No description provided for @priceTaxAdded.
  ///
  /// In en, this message translates to:
  /// **'+ {tax}'**
  String priceTaxAdded(String tax);

  /// No description provided for @levelRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get levelRetail;

  /// No description provided for @levelWholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get levelWholesale;

  /// No description provided for @pricesAllLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get pricesAllLocations;

  /// No description provided for @pricesLocationHelper.
  ///
  /// In en, this message translates to:
  /// **'Where a location has no price of its own, the price for all locations applies (in grey).'**
  String get pricesLocationHelper;

  /// No description provided for @priceDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'{product} · {unit} · {level}'**
  String priceDialogTitle(String product, String unit, String level);

  /// No description provided for @clearPriceAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearPriceAction;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @addCategoryAction.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategoryAction;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameLabel;

  /// No description provided for @priceLevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Price levels'**
  String get priceLevelsTitle;

  /// No description provided for @addPriceLevelAction.
  ///
  /// In en, this message translates to:
  /// **'Add price level'**
  String get addPriceLevelAction;

  /// No description provided for @priceLevelNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Price level name'**
  String get priceLevelNameLabel;

  /// No description provided for @priceLevelLimit.
  ///
  /// In en, this message translates to:
  /// **'At most {max} price levels can be in use.'**
  String priceLevelLimit(int max);

  /// No description provided for @errorLastPriceLevel.
  ///
  /// In en, this message translates to:
  /// **'A business keeps at least one price level.'**
  String get errorLastPriceLevel;

  /// No description provided for @errorUnitRules.
  ///
  /// In en, this message translates to:
  /// **'These units break a rule. Check the base unit and that no unit is twice.'**
  String get errorUnitRules;

  /// No description provided for @pricesTaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Prices and tax'**
  String get pricesTaxTitle;

  /// No description provided for @pricesPerLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Prices differ by location'**
  String get pricesPerLocationLabel;

  /// No description provided for @pricesPerLocationHelper.
  ///
  /// In en, this message translates to:
  /// **'Each shop or warehouse can have its own prices. Where it has none, the price for all locations applies.'**
  String get pricesPerLocationHelper;

  /// No description provided for @taxLabel.
  ///
  /// In en, this message translates to:
  /// **'Sales tax'**
  String get taxLabel;

  /// No description provided for @taxOff.
  ///
  /// In en, this message translates to:
  /// **'No tax'**
  String get taxOff;

  /// No description provided for @taxNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax name, as on receipts'**
  String get taxNameLabel;

  /// No description provided for @taxRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate (%)'**
  String get taxRateLabel;

  /// No description provided for @taxRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate from 0 to 100, with up to 2 decimals.'**
  String get taxRateInvalid;

  /// No description provided for @taxIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Prices include the tax'**
  String get taxIncludedLabel;

  /// No description provided for @taxIncludedHelper.
  ///
  /// In en, this message translates to:
  /// **'Off: the tax is added on top at the sale.'**
  String get taxIncludedHelper;

  /// No description provided for @taxSummary.
  ///
  /// In en, this message translates to:
  /// **'{name} {rate}%'**
  String taxSummary(String name, String rate);

  /// No description provided for @syncAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product {name}'**
  String syncAddProduct(String name);

  /// No description provided for @syncChangeProduct.
  ///
  /// In en, this message translates to:
  /// **'Change product {name}'**
  String syncChangeProduct(String name);

  /// No description provided for @syncSetPrice.
  ///
  /// In en, this message translates to:
  /// **'Price of {name}'**
  String syncSetPrice(String name);

  /// No description provided for @syncAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category {name}'**
  String syncAddCategory(String name);

  /// No description provided for @syncChangeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change category {name}'**
  String syncChangeCategory(String name);

  /// No description provided for @syncAddPriceLevel.
  ///
  /// In en, this message translates to:
  /// **'Add price level {name}'**
  String syncAddPriceLevel(String name);

  /// No description provided for @syncChangePriceLevel.
  ///
  /// In en, this message translates to:
  /// **'Change price level {name}'**
  String syncChangePriceLevel(String name);

  /// No description provided for @syncPriceConflictNotice.
  ///
  /// In en, this message translates to:
  /// **'The price of {product} ({unit}, {level}) was changed on another phone. Your change was not saved.'**
  String syncPriceConflictNotice(String product, String unit, String level);

  /// No description provided for @permProductsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage products'**
  String get permProductsManage;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInAction;

  /// No description provided for @forgotPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordAction;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'New to Vexon?'**
  String get noAccountYet;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountAction;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get createAccountPrompt;

  /// No description provided for @createAccountHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get createAccountHint;

  /// No description provided for @createAccountExplain.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to it, to check that it\'s yours. If you were invited, use the email the invitation came to.'**
  String get createAccountExplain;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordExplain.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to the account\'s email. Then you choose a new password.'**
  String get forgotPasswordExplain;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the password again'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters.'**
  String get passwordHelper;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get setPasswordTitle;

  /// No description provided for @setPasswordExplain.
  ///
  /// In en, this message translates to:
  /// **'You\'ll sign in with your email or phone number and this password. No code needed.'**
  String get setPasswordExplain;

  /// No description provided for @changePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordAction;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get errorPasswordTooShort;

  /// No description provided for @errorPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 128 characters.'**
  String get errorPasswordTooLong;

  /// No description provided for @errorPasswordTooCommon.
  ///
  /// In en, this message translates to:
  /// **'This password is too easy to guess.'**
  String get errorPasswordTooCommon;

  /// No description provided for @errorPasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get errorPasswordsDiffer;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email, phone or password is not correct.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorCurrentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is not correct.'**
  String get errorCurrentPasswordWrong;

  /// No description provided for @errorTooManyPasswordTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {minutes} min, or use Forgot password?'**
  String errorTooManyPasswordTries(int minutes);

  /// No description provided for @errorPasswordTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'This step has expired. Start again: request a new code.'**
  String get errorPasswordTokenInvalid;

  /// No description provided for @stockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTitle;

  /// No description provided for @stockNoLocation.
  ///
  /// In en, this message translates to:
  /// **'You can’t see stock at any location. Ask the owner.'**
  String get stockNoLocation;

  /// No description provided for @stockLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stockLocationLabel;

  /// No description provided for @stockFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get stockFilterAll;

  /// No description provided for @stockBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Below zero'**
  String get stockBelowZero;

  /// No description provided for @stockLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get stockLow;

  /// No description provided for @stockNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get stockNeverSynced;

  /// No description provided for @stockUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {when}'**
  String stockUpdatedAt(String when);

  /// No description provided for @stockJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get stockJustNow;

  /// No description provided for @stockMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min ago} other{{count} min ago}}'**
  String stockMinutesAgo(int count);

  /// No description provided for @stockHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 h ago} other{{count} h ago}}'**
  String stockHoursAgo(int count);

  /// No description provided for @stockDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String stockDaysAgo(int count);

  /// No description provided for @stockOpeningAction.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get stockOpeningAction;

  /// No description provided for @stockOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get stockOpeningTitle;

  /// No description provided for @stockOpeningHint.
  ///
  /// In en, this message translates to:
  /// **'Products with no stock here yet. Type what you have now.'**
  String get stockOpeningHint;

  /// No description provided for @stockOpeningNone.
  ///
  /// In en, this message translates to:
  /// **'Every product already has stock here. Use Adjust to change it.'**
  String get stockOpeningNone;

  /// No description provided for @stockOpeningNothing.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity for at least one product.'**
  String get stockOpeningNothing;

  /// No description provided for @stockOpeningSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Opening stock saved for 1 product} other{Opening stock saved for {count} products}}'**
  String stockOpeningSaved(int count);

  /// No description provided for @stockOpeningExists.
  ///
  /// In en, this message translates to:
  /// **'This product already has opening stock here. Use Adjust.'**
  String get stockOpeningExists;

  /// No description provided for @stockProductArchived.
  ///
  /// In en, this message translates to:
  /// **'This product is archived: it can’t get opening stock.'**
  String get stockProductArchived;

  /// No description provided for @stockAdjustAction.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get stockAdjustAction;

  /// No description provided for @stockAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get stockAdjustTitle;

  /// No description provided for @stockOnHand.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get stockOnHand;

  /// No description provided for @stockOnHandNow.
  ///
  /// In en, this message translates to:
  /// **'In stock now: {quantity}'**
  String stockOnHandNow(String quantity);

  /// No description provided for @stockLowLevel.
  ///
  /// In en, this message translates to:
  /// **'Low at {quantity}'**
  String stockLowLevel(String quantity);

  /// No description provided for @stockIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get stockIn;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get stockOut;

  /// No description provided for @stockQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get stockQuantityLabel;

  /// No description provided for @stockCountedLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get stockCountedLabel;

  /// No description provided for @stockQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get stockQuantityRequired;

  /// No description provided for @stockQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, with up to 3 decimals.'**
  String get stockQuantityInvalid;

  /// No description provided for @stockQuantityPrecision.
  ///
  /// In en, this message translates to:
  /// **'Too small for this unit: use a larger quantity or the base unit.'**
  String get stockQuantityPrecision;

  /// No description provided for @stockReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get stockReasonLabel;

  /// No description provided for @stockReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason.'**
  String get stockReasonRequired;

  /// No description provided for @stockNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get stockNoteLabel;

  /// No description provided for @stockNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a note for Other.'**
  String get stockNoteRequired;

  /// No description provided for @stockCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost per {unit} (optional)'**
  String stockCostLabel(String unit);

  /// No description provided for @stockCostShort.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get stockCostShort;

  /// No description provided for @stockCostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount in Birr.'**
  String get stockCostInvalid;

  /// No description provided for @reasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get reasonDamaged;

  /// No description provided for @reasonExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get reasonExpired;

  /// No description provided for @reasonLost.
  ///
  /// In en, this message translates to:
  /// **'Lost or stolen'**
  String get reasonLost;

  /// No description provided for @reasonOwnUse.
  ///
  /// In en, this message translates to:
  /// **'Own use'**
  String get reasonOwnUse;

  /// No description provided for @reasonCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get reasonCorrection;

  /// No description provided for @reasonFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get reasonFound;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @stockKindOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get stockKindOpening;

  /// No description provided for @stockKindAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get stockKindAdjustment;

  /// No description provided for @stockKindCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get stockKindCount;

  /// No description provided for @stockHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get stockHistoryTitle;

  /// No description provided for @stockHistoryMore.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get stockHistoryMore;

  /// No description provided for @stockHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No movements yet.'**
  String get stockHistoryEmpty;

  /// No description provided for @stockHistoryOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to see the full history.'**
  String get stockHistoryOffline;

  /// No description provided for @stockWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get stockWaiting;

  /// No description provided for @stockBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Left: {quantity}'**
  String stockBalanceAfter(String quantity);

  /// No description provided for @stockCountAction.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get stockCountAction;

  /// No description provided for @stockCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock count'**
  String get stockCountTitle;

  /// No description provided for @stockCountHint.
  ///
  /// In en, this message translates to:
  /// **'Type what you count. The expected quantity shows when you finish.'**
  String get stockCountHint;

  /// No description provided for @stockCountFinish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Finish count} =1{Finish (1 product)} other{Finish ({count} products)}}'**
  String stockCountFinish(int count);

  /// No description provided for @stockCountNothing.
  ///
  /// In en, this message translates to:
  /// **'Count at least one product.'**
  String get stockCountNothing;

  /// No description provided for @stockCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{counted} counted, {differing} differ'**
  String stockCountSummary(int counted, int differing);

  /// No description provided for @stockCountLine.
  ///
  /// In en, this message translates to:
  /// **'Counted {counted} · expected {expected}'**
  String stockCountLine(String counted, String expected);

  /// No description provided for @stockCountSame.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get stockCountSame;

  /// No description provided for @stockCountMore.
  ///
  /// In en, this message translates to:
  /// **'+{quantity} more'**
  String stockCountMore(String quantity);

  /// No description provided for @stockCountLess.
  ///
  /// In en, this message translates to:
  /// **'−{quantity} less'**
  String stockCountLess(String quantity);

  /// No description provided for @stockCountBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get stockCountBack;

  /// No description provided for @stockCountRecord.
  ///
  /// In en, this message translates to:
  /// **'Record count'**
  String get stockCountRecord;

  /// No description provided for @stockCountSaved.
  ///
  /// In en, this message translates to:
  /// **'Count recorded.'**
  String get stockCountSaved;

  /// No description provided for @stockCountStale.
  ///
  /// In en, this message translates to:
  /// **'This phone last synced {minutes} min ago. Other phones’ sales may be missing. Sync first?'**
  String stockCountStale(int minutes);

  /// No description provided for @stockCountNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'This phone hasn’t synced stock yet. Other phones’ sales may be missing. Sync first?'**
  String get stockCountNeverSynced;

  /// No description provided for @stockCountAnyway.
  ///
  /// In en, this message translates to:
  /// **'Count anyway'**
  String get stockCountAnyway;

  /// No description provided for @homeStockNegative.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product below zero} other{{count} products below zero}}'**
  String homeStockNegative(int count);

  /// No description provided for @homeStockLow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product low} other{{count} products low}}'**
  String homeStockLow(int count);

  /// No description provided for @productLowStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Low stock at ({unit}, optional)'**
  String productLowStockLabel(String unit);

  /// No description provided for @productLowStockHint.
  ///
  /// In en, this message translates to:
  /// **'Flagged as low at or below this, at every location.'**
  String get productLowStockHint;

  /// No description provided for @productLowStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, with up to 3 decimals.'**
  String get productLowStockInvalid;

  /// No description provided for @syncStockOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening stock of {name}'**
  String syncStockOpening(String name);

  /// No description provided for @syncStockAdjust.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustment of {name}'**
  String syncStockAdjust(String name);

  /// No description provided for @syncStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Stock count of 1 product} other{Stock count of {count} products}}'**
  String syncStockCount(int count);

  /// No description provided for @permSalesReturn.
  ///
  /// In en, this message translates to:
  /// **'Take returns'**
  String get permSalesReturn;

  /// No description provided for @syncSale.
  ///
  /// In en, this message translates to:
  /// **'Sale {number}'**
  String syncSale(String number);

  /// No description provided for @syncSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Return {number}'**
  String syncSaleReturn(String number);

  /// No description provided for @stockKindSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get stockKindSale;

  /// No description provided for @stockKindReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get stockKindReturn;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @sellNoLocation.
  ///
  /// In en, this message translates to:
  /// **'You can’t sell at any location. Ask the owner.'**
  String get sellNoLocation;

  /// No description provided for @sellNoCode.
  ///
  /// In en, this message translates to:
  /// **'{location} has no code yet. Connect to the internet once, then sell.'**
  String sellNoCode(String location);

  /// No description provided for @sellPriceLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Price level'**
  String get sellPriceLevelLabel;

  /// No description provided for @sellInCart.
  ///
  /// In en, this message translates to:
  /// **'{quantity} in the cart'**
  String sellInCart(String quantity);

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @cartItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cartItems(int count);

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the cart yet.'**
  String get cartEmpty;

  /// No description provided for @cartClearAction.
  ///
  /// In en, this message translates to:
  /// **'Empty the cart'**
  String get cartClearAction;

  /// No description provided for @cartClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove everything from the cart?'**
  String get cartClearConfirm;

  /// No description provided for @cartStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{quantity} left here'**
  String cartStockLeft(String quantity);

  /// No description provided for @cartStockNone.
  ///
  /// In en, this message translates to:
  /// **'None left here'**
  String get cartStockNone;

  /// No description provided for @cartPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The price of {product} is now {price} (was {before})'**
  String cartPriceChanged(String before, String price, String product);

  /// No description provided for @cartPriceKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep {before}'**
  String cartPriceKeep(String before);

  /// No description provided for @cartPriceSeen.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get cartPriceSeen;

  /// No description provided for @cartMore.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get cartMore;

  /// No description provided for @cartLess.
  ///
  /// In en, this message translates to:
  /// **'Take one off'**
  String get cartLess;

  /// No description provided for @cartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRemove;

  /// No description provided for @discountAction.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountAction;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get discountAmount;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get discountPercent;

  /// No description provided for @discountRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove discount'**
  String get discountRemove;

  /// No description provided for @discountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than the total.'**
  String get discountTooLarge;

  /// No description provided for @discountNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can’t change prices or give discounts. Take them out, or ask a manager.'**
  String get discountNotAllowed;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @priceEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter a price'**
  String get priceEnter;

  /// No description provided for @priceForOne.
  ///
  /// In en, this message translates to:
  /// **'Price of 1 {unit}'**
  String priceForOne(String unit);

  /// No description provided for @priceUseSet.
  ///
  /// In en, this message translates to:
  /// **'Use the set price ({price})'**
  String priceUseSet(String price);

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'An amount is too large.'**
  String get amountTooLarge;

  /// No description provided for @saleSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get saleSubtotal;

  /// No description provided for @saleTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get saleTotal;

  /// No description provided for @payAction.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payAction;

  /// No description provided for @payDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get payDue;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payTelebirr.
  ///
  /// In en, this message translates to:
  /// **'telebirr'**
  String get payTelebirr;

  /// No description provided for @payCbeBirr.
  ///
  /// In en, this message translates to:
  /// **'CBE Birr'**
  String get payCbeBirr;

  /// No description provided for @payBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payBank;

  /// No description provided for @payOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get payOther;

  /// No description provided for @payGiven.
  ///
  /// In en, this message translates to:
  /// **'Given by the customer'**
  String get payGiven;

  /// No description provided for @payChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get payChange;

  /// No description provided for @payReference.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get payReference;

  /// No description provided for @payAdd.
  ///
  /// In en, this message translates to:
  /// **'Add payment'**
  String get payAdd;

  /// No description provided for @payRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove payment'**
  String get payRemove;

  /// No description provided for @payStillDue.
  ///
  /// In en, this message translates to:
  /// **'Still due: {amount}'**
  String payStillDue(String amount);

  /// No description provided for @payTooMuch.
  ///
  /// In en, this message translates to:
  /// **'{amount} too much'**
  String payTooMuch(String amount);

  /// No description provided for @payComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get payComplete;

  /// No description provided for @saleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The sale wasn’t saved. Try again.'**
  String get saleNotSaved;

  /// No description provided for @saleDone.
  ///
  /// In en, this message translates to:
  /// **'Sale recorded'**
  String get saleDone;

  /// No description provided for @newSaleAction.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSaleAction;

  /// No description provided for @receiptNotFiscal.
  ///
  /// In en, this message translates to:
  /// **'This is not a fiscal (tax) receipt.'**
  String get receiptNotFiscal;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'As an image'**
  String get shareImage;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'As text'**
  String get shareText;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'The receipt couldn’t be shared.'**
  String get shareFailed;

  /// No description provided for @priceSetIs.
  ///
  /// In en, this message translates to:
  /// **'Set price: {price}'**
  String priceSetIs(String price);

  /// No description provided for @homeSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get homeSales;

  /// No description provided for @salesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by number'**
  String get salesSearchHint;

  /// No description provided for @salesAllDays.
  ///
  /// In en, this message translates to:
  /// **'All days'**
  String get salesAllDays;

  /// No description provided for @salesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get salesToday;

  /// No description provided for @salesChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get salesChooseDay;

  /// No description provided for @salesNone.
  ///
  /// In en, this message translates to:
  /// **'No sales here.'**
  String get salesNone;

  /// No description provided for @salesOffline.
  ///
  /// In en, this message translates to:
  /// **'These are this phone’s sales. Connect to see the others.'**
  String get salesOffline;

  /// No description provided for @salesMore.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get salesMore;

  /// No description provided for @saleWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get saleWaiting;

  /// No description provided for @saleHeld.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the owner'**
  String get saleHeld;

  /// No description provided for @saleReturned.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back'**
  String saleReturned(String amount);

  /// No description provided for @saleNotHere.
  ///
  /// In en, this message translates to:
  /// **'Connect to find this sale.'**
  String get saleNotHere;

  /// No description provided for @returnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returnsTitle;

  /// No description provided for @returnAction.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnAction;

  /// No description provided for @returnAll.
  ///
  /// In en, this message translates to:
  /// **'Return everything'**
  String get returnAll;

  /// No description provided for @returnLeft.
  ///
  /// In en, this message translates to:
  /// **'{quantity} can be returned'**
  String returnLeft(String quantity);

  /// No description provided for @returnNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'All returned'**
  String get returnNoneLeft;

  /// No description provided for @returnTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Only {quantity} of this line can still be returned.'**
  String returnTooMuch(String quantity);

  /// No description provided for @returnRestock.
  ///
  /// In en, this message translates to:
  /// **'Put back in stock'**
  String get returnRestock;

  /// No description provided for @returnNotRestocked.
  ///
  /// In en, this message translates to:
  /// **'not put back in stock'**
  String get returnNotRestocked;

  /// No description provided for @returnReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get returnReason;

  /// No description provided for @returnReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Say why it was returned.'**
  String get returnReasonRequired;

  /// No description provided for @returnNothing.
  ///
  /// In en, this message translates to:
  /// **'Choose what is returned.'**
  String get returnNothing;

  /// No description provided for @returnGiveBack.
  ///
  /// In en, this message translates to:
  /// **'To give back'**
  String get returnGiveBack;

  /// No description provided for @returnSaved.
  ///
  /// In en, this message translates to:
  /// **'Return recorded.'**
  String get returnSaved;

  /// No description provided for @returnNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The return wasn’t saved. Try again.'**
  String get returnNotSaved;

  /// No description provided for @homeReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record for you to review} other{{count} records for you to review}}'**
  String homeReview(int count);

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get reviewTitle;

  /// No description provided for @reviewNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review.'**
  String get reviewNone;

  /// No description provided for @reviewOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to review these.'**
  String get reviewOffline;

  /// No description provided for @reviewMore.
  ///
  /// In en, this message translates to:
  /// **'The first {shown} of {total}. The others show once these are reviewed.'**
  String reviewMore(int shown, int total);

  /// No description provided for @reviewDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{person} no longer had access to the business when this arrived.'**
  String reviewDeactivated(String person);

  /// No description provided for @reviewNoPermission.
  ///
  /// In en, this message translates to:
  /// **'{person} didn’t have permission for this when it arrived.'**
  String reviewNoPermission(String person);

  /// No description provided for @reviewNoDiscount.
  ///
  /// In en, this message translates to:
  /// **'{person} didn’t have permission to change a price or give a discount when this arrived.'**
  String reviewNoDiscount(String person);

  /// No description provided for @reviewExceeds.
  ///
  /// In en, this message translates to:
  /// **'This gives back more than was left of the sale.'**
  String get reviewExceeds;

  /// No description provided for @reviewSaleHeld.
  ///
  /// In en, this message translates to:
  /// **'Its sale is held for review too.'**
  String get reviewSaleHeld;

  /// No description provided for @reviewSaleFirst.
  ///
  /// In en, this message translates to:
  /// **'Review the sale first: this return is recorded with it.'**
  String get reviewSaleFirst;

  /// No description provided for @reviewOtherReason.
  ///
  /// In en, this message translates to:
  /// **'This was held back for you to decide.'**
  String get reviewOtherReason;

  /// No description provided for @reviewPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'{product}: sold at {price}, the set price is {set}'**
  String reviewPriceChanged(String price, String product, String set);

  /// No description provided for @reviewCountLine.
  ///
  /// In en, this message translates to:
  /// **'{counted} counted, {expected} expected'**
  String reviewCountLine(String counted, String expected);

  /// No description provided for @reviewAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get reviewAccept;

  /// No description provided for @reviewDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get reviewDismiss;

  /// No description provided for @reviewAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted and recorded.'**
  String get reviewAccepted;

  /// No description provided for @reviewDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed. It stays in the log.'**
  String get reviewDismissed;

  /// No description provided for @reviewReturnsToo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its return too.} other{Its {count} returns too.}}'**
  String reviewReturnsToo(int count);

  /// No description provided for @reviewAlready.
  ///
  /// In en, this message translates to:
  /// **'This was already reviewed.'**
  String get reviewAlready;

  /// No description provided for @reviewCantRecord.
  ///
  /// In en, this message translates to:
  /// **'This can’t be recorded any more. You can dismiss it.'**
  String get reviewCantRecord;

  /// No description provided for @reviewCanDismiss.
  ///
  /// In en, this message translates to:
  /// **'You can dismiss this.'**
  String get reviewCanDismiss;

  /// No description provided for @reviewDismissTitle.
  ///
  /// In en, this message translates to:
  /// **'Dismiss this?'**
  String get reviewDismissTitle;

  /// No description provided for @reviewDismissMessage.
  ///
  /// In en, this message translates to:
  /// **'It won’t be recorded, and this can’t be undone.'**
  String get reviewDismissMessage;

  /// No description provided for @reviewDismissReturns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its return is dismissed too.} other{Its {count} returns are dismissed too.}}'**
  String reviewDismissReturns(int count);

  /// No description provided for @reviewWhyRequired.
  ///
  /// In en, this message translates to:
  /// **'Say why it is dismissed.'**
  String get reviewWhyRequired;

  /// No description provided for @businessDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get businessDetailsTitle;

  /// No description provided for @businessDetailsHelp.
  ///
  /// In en, this message translates to:
  /// **'These are on the receipts you share.'**
  String get businessDetailsHelp;

  /// No description provided for @businessCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City (optional)'**
  String get businessCityLabel;

  /// No description provided for @businessAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get businessAddressLabel;

  /// No description provided for @businessTinField.
  ///
  /// In en, this message translates to:
  /// **'TIN (optional)'**
  String get businessTinField;

  /// No description provided for @businessTinLabel.
  ///
  /// In en, this message translates to:
  /// **'TIN'**
  String get businessTinLabel;

  /// No description provided for @businessDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. New receipts show it.'**
  String get businessDetailsSaved;

  /// No description provided for @permSalesCredit.
  ///
  /// In en, this message translates to:
  /// **'Sell on credit'**
  String get permSalesCredit;

  /// No description provided for @permCustomersManage.
  ///
  /// In en, this message translates to:
  /// **'Manage customers'**
  String get permCustomersManage;

  /// No description provided for @customersOwing.
  ///
  /// In en, this message translates to:
  /// **'Who owes'**
  String get customersOwing;

  /// No description provided for @customersTotalOwed.
  ///
  /// In en, this message translates to:
  /// **'Customers owe you'**
  String get customersTotalOwed;

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or phone number'**
  String get customersSearchHint;

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get customersEmpty;

  /// No description provided for @customersNoneOwe.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you anything.'**
  String get customersNoneOwe;

  /// No description provided for @customersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No customer found.'**
  String get customersNoMatch;

  /// No description provided for @customersNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can’t see customers. Ask the owner.'**
  String get customersNotAllowed;

  /// No description provided for @customerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get customerAdd;

  /// No description provided for @customerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerNameLabel;

  /// No description provided for @customerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get customerPhoneLabel;

  /// No description provided for @customerLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit limit (optional)'**
  String get customerLimitLabel;

  /// No description provided for @customerLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'The most they may owe. 0 for no credit.'**
  String get customerLimitHelp;

  /// No description provided for @customerLimitIs.
  ///
  /// In en, this message translates to:
  /// **'Credit limit: {amount}'**
  String customerLimitIs(String amount);

  /// No description provided for @customerSameName.
  ///
  /// In en, this message translates to:
  /// **'There is already a customer called {name}.'**
  String customerSameName(String name);

  /// No description provided for @customerSamePhone.
  ///
  /// In en, this message translates to:
  /// **'{name} already has this phone number.'**
  String customerSamePhone(String name);

  /// No description provided for @customerOpenExisting.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String customerOpenExisting(String name);

  /// No description provided for @customerSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get customerSaveAnyway;

  /// No description provided for @customerArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get customerArchive;

  /// No description provided for @customerNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The customer wasn’t saved. Try again.'**
  String get customerNotSaved;

  /// No description provided for @customerOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String customerOwes(String amount);

  /// No description provided for @customerPaidAhead.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} ahead'**
  String customerPaidAhead(String amount);

  /// No description provided for @customerOwesNothing.
  ///
  /// In en, this message translates to:
  /// **'Owes nothing'**
  String get customerOwesNothing;

  /// No description provided for @customerLastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last paid {date}'**
  String customerLastPaid(String date);

  /// No description provided for @customerNeverPaid.
  ///
  /// In en, this message translates to:
  /// **'No payment yet'**
  String get customerNeverPaid;

  /// No description provided for @moneyReceived.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get moneyReceived;

  /// No description provided for @customerPaymentNumber.
  ///
  /// In en, this message translates to:
  /// **'Money received {number}'**
  String customerPaymentNumber(String number);

  /// No description provided for @customerPaymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get customerPaymentCancelled;

  /// No description provided for @collectAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get collectAmount;

  /// No description provided for @collectSave.
  ///
  /// In en, this message translates to:
  /// **'Record {amount}'**
  String collectSave(String amount);

  /// No description provided for @collectAhead.
  ///
  /// In en, this message translates to:
  /// **'{name} owes {owed}. The other {extra} will be kept as paid ahead.'**
  String collectAhead(String extra, String name, String owed);

  /// No description provided for @collectAllAhead.
  ///
  /// In en, this message translates to:
  /// **'{name} owes nothing. The {extra} will be kept as paid ahead.'**
  String collectAllAhead(String extra, String name);

  /// No description provided for @collectNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The payment wasn’t saved. Try again.'**
  String get collectNotSaved;

  /// No description provided for @collectNoLocation.
  ///
  /// In en, this message translates to:
  /// **'You can’t record money received at any location. Ask the owner.'**
  String get collectNoLocation;

  /// No description provided for @collectNoCode.
  ///
  /// In en, this message translates to:
  /// **'{location} has no code yet. Connect to the internet once, then record the money.'**
  String collectNoCode(String location);

  /// No description provided for @receiptFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from: {name}'**
  String receiptFrom(String name);

  /// No description provided for @receiptReceivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by: {name}'**
  String receiptReceivedBy(String name);

  /// No description provided for @receiptStillOwes.
  ///
  /// In en, this message translates to:
  /// **'Still owes'**
  String get receiptStillOwes;

  /// No description provided for @receiptPaidAhead.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead'**
  String get receiptPaidAhead;

  /// No description provided for @customerHistoryOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to see the history.'**
  String get customerHistoryOffline;

  /// No description provided for @customerHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get customerHistoryEmpty;

  /// No description provided for @customerEntryOpening.
  ///
  /// In en, this message translates to:
  /// **'Owed before'**
  String get customerEntryOpening;

  /// No description provided for @customerEntryWontBePaid.
  ///
  /// In en, this message translates to:
  /// **'Won’t be paid'**
  String get customerEntryWontBePaid;

  /// No description provided for @customerEntryMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake corrected'**
  String get customerEntryMistake;

  /// No description provided for @customerEntryCorrection.
  ///
  /// In en, this message translates to:
  /// **'Debt corrected'**
  String get customerEntryCorrection;

  /// No description provided for @customerEntryCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment {number} cancelled'**
  String customerEntryCancelled(String number);

  /// No description provided for @customerEntryPaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String customerEntryPaid(String amount);

  /// No description provided for @syncAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer {name}'**
  String syncAddCustomer(String name);

  /// No description provided for @syncChangeCustomer.
  ///
  /// In en, this message translates to:
  /// **'Change customer {name}'**
  String syncChangeCustomer(String name);

  /// No description provided for @payCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get payCustomer;

  /// No description provided for @payWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get payWalkIn;

  /// No description provided for @payChooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get payChooseCustomer;

  /// No description provided for @payRemoveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Remove customer'**
  String get payRemoveCustomer;

  /// No description provided for @payOnCredit.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get payOnCredit;

  /// No description provided for @payAllCredit.
  ///
  /// In en, this message translates to:
  /// **'All on credit'**
  String get payAllCredit;

  /// No description provided for @payCompleteCredit.
  ///
  /// In en, this message translates to:
  /// **'Complete, {amount} on credit'**
  String payCompleteCredit(String amount);

  /// No description provided for @payAfter.
  ///
  /// In en, this message translates to:
  /// **'After this: {owed}'**
  String payAfter(String owed);

  /// No description provided for @payChooseToOwe.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer to leave {amount} unpaid.'**
  String payChooseToOwe(String amount);

  /// No description provided for @payNoCredit.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still to be paid. You can’t sell on credit.'**
  String payNoCredit(String amount);

  /// No description provided for @creditOverLimit.
  ///
  /// In en, this message translates to:
  /// **'{name} may owe up to {limit} and owes {owed}.'**
  String creditOverLimit(String limit, String name, String owed);

  /// No description provided for @creditAskManager.
  ///
  /// In en, this message translates to:
  /// **'Ask a manager.'**
  String get creditAskManager;

  /// No description provided for @creditSellAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sell anyway'**
  String get creditSellAnyway;

  /// No description provided for @returnOffDebt.
  ///
  /// In en, this message translates to:
  /// **'Take off what they owe'**
  String get returnOffDebt;

  /// No description provided for @returnOffDebtMost.
  ///
  /// In en, this message translates to:
  /// **'At most {amount}.'**
  String returnOffDebtMost(String amount);

  /// No description provided for @returnOffDebtDone.
  ///
  /// In en, this message translates to:
  /// **'Taken off the debt'**
  String get returnOffDebtDone;

  /// No description provided for @receiptCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer: {name}'**
  String receiptCustomer(String name);

  /// No description provided for @saleOnCredit.
  ///
  /// In en, this message translates to:
  /// **'{amount} on credit'**
  String saleOnCredit(String amount);

  /// No description provided for @debtOpeningAction.
  ///
  /// In en, this message translates to:
  /// **'They already owed'**
  String get debtOpeningAction;

  /// No description provided for @debtOpeningHelp.
  ///
  /// In en, this message translates to:
  /// **'What was in the notebook before Vexon. It can be entered once.'**
  String get debtOpeningHelp;

  /// No description provided for @debtCorrectAction.
  ///
  /// In en, this message translates to:
  /// **'Correct the debt'**
  String get debtCorrectAction;

  /// No description provided for @debtLess.
  ///
  /// In en, this message translates to:
  /// **'They owe less'**
  String get debtLess;

  /// No description provided for @debtMore.
  ///
  /// In en, this message translates to:
  /// **'They owe more'**
  String get debtMore;

  /// No description provided for @debtMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get debtMistake;

  /// No description provided for @debtNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This wasn’t saved. Try again.'**
  String get debtNotSaved;

  /// No description provided for @customerOpeningExists.
  ///
  /// In en, this message translates to:
  /// **'What they already owed was entered before. Correct the debt instead.'**
  String get customerOpeningExists;

  /// No description provided for @paymentCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel this payment'**
  String get paymentCancelAction;

  /// No description provided for @paymentCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} is added back to what {name} owes. This can’t be undone.'**
  String paymentCancelMessage(String amount, String name);

  /// No description provided for @paymentCancelWhy.
  ///
  /// In en, this message translates to:
  /// **'Say why it is cancelled.'**
  String get paymentCancelWhy;

  /// No description provided for @paymentCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get paymentCancelKeep;

  /// No description provided for @paymentCancelOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to cancel this payment.'**
  String get paymentCancelOffline;

  /// No description provided for @paymentCancelDone.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled.'**
  String get paymentCancelDone;

  /// No description provided for @paymentCancelAlready.
  ///
  /// In en, this message translates to:
  /// **'This payment was already cancelled.'**
  String get paymentCancelAlready;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statementTitle;

  /// No description provided for @statementThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get statementThisMonth;

  /// No description provided for @statementLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get statementLastMonth;

  /// No description provided for @statementAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statementAll;

  /// No description provided for @statementStart.
  ///
  /// In en, this message translates to:
  /// **'At the start'**
  String get statementStart;

  /// No description provided for @statementEnd.
  ///
  /// In en, this message translates to:
  /// **'At the end'**
  String get statementEnd;

  /// No description provided for @statementGivenBack.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back'**
  String statementGivenBack(String amount);

  /// No description provided for @statementEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period.'**
  String get statementEmpty;

  /// No description provided for @statementOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to make a statement.'**
  String get statementOffline;

  /// No description provided for @statementMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry made on this phone isn’t recorded yet, so it isn’t here.} other{{count} entries made on this phone aren’t recorded yet, so they aren’t here.}}'**
  String statementMissing(int count);

  /// No description provided for @conflictAsk.
  ///
  /// In en, this message translates to:
  /// **'{name} was changed on another phone too. Which one stays?'**
  String conflictAsk(String name);

  /// No description provided for @conflictMine.
  ///
  /// In en, this message translates to:
  /// **'Yours: {value}'**
  String conflictMine(String value);

  /// No description provided for @conflictTheirs.
  ///
  /// In en, this message translates to:
  /// **'The other: {value}'**
  String conflictTheirs(String value);

  /// No description provided for @conflictNothing.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get conflictNothing;

  /// No description provided for @conflictKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get conflictKeepMine;

  /// No description provided for @conflictKeepTheirs.
  ///
  /// In en, this message translates to:
  /// **'Keep the other'**
  String get conflictKeepTheirs;

  /// No description provided for @conflictPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get conflictPhone;

  /// No description provided for @conflictNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get conflictNote;

  /// No description provided for @conflictLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get conflictLimit;

  /// No description provided for @reviewNoCredit.
  ///
  /// In en, this message translates to:
  /// **'{person} didn’t have permission to sell on credit when this arrived.'**
  String reviewNoCredit(String person);

  /// No description provided for @syncDebtOpening.
  ///
  /// In en, this message translates to:
  /// **'What {name} already owed'**
  String syncDebtOpening(String name);

  /// No description provided for @syncDebtCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct what {name} owes'**
  String syncDebtCorrect(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
