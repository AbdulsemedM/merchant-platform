// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vexon';

  @override
  String get appTagline => 'Everything your business needs.';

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
  String get todaySales => 'Sold today on this phone';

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
  String get pinDeleteDigit => 'Delete the last digit';

  @override
  String get pinConfirmAction => 'Confirm the PIN';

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

  @override
  String get errorVersionConflict =>
      'Someone else changed this. Go back and try again.';

  @override
  String get errorPermissionDenied => 'You don\'t have permission to do this.';

  @override
  String get errorLastOwner => 'A business needs at least one owner.';

  @override
  String get errorMemberExists =>
      'This email is already a member or has been invited.';

  @override
  String get errorNotAccepted =>
      'This person hasn\'t accepted the invitation yet.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorNeedsAccess =>
      'Choose a role for the whole business or for at least one location.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get locationsTitle => 'Locations';

  @override
  String get addLocationAction => 'Add location';

  @override
  String get newLocationTitle => 'New location';

  @override
  String get editLocationTitle => 'Edit location';

  @override
  String get locationNameLabel => 'Name';

  @override
  String get locationKindShop => 'Shop';

  @override
  String get locationKindWarehouse => 'Warehouse';

  @override
  String get locationCodeLabel => 'Short code';

  @override
  String get locationCodeHelperNew =>
      '2 to 4 letters or digits, used in receipt numbers. Leave it empty and we\'ll choose one.';

  @override
  String get locationCodeHelper =>
      '2 to 4 letters or digits, used in receipt numbers.';

  @override
  String get locationCodeInvalid => 'Use 2 to 4 letters or digits.';

  @override
  String locationCodeTaken(String suggestion) {
    return 'Another location uses this code. Try $suggestion.';
  }

  @override
  String get locationCanSell => 'Sales happen here';

  @override
  String get locationCanSellShort => 'Sells';

  @override
  String get locationActive => 'In use';

  @override
  String get locationActiveHelper =>
      'Turn off to stop using it. Its history is kept.';

  @override
  String get locationInactive => 'Not in use';

  @override
  String get employeesTitle => 'Employees';

  @override
  String get inviteEmployeeAction => 'Invite someone';

  @override
  String get inviteEmployeeTitle => 'Invite someone';

  @override
  String get editEmployeeTitle => 'Employee';

  @override
  String get employeeEmailLabel => 'Their email';

  @override
  String get employeeEmailHelper => 'They sign in with this email to accept.';

  @override
  String get employeeNameLabel => 'Their name';

  @override
  String get sendInvitationAction => 'Send invitation';

  @override
  String inviteSentTo(String email) {
    return 'Invitation sent to $email.';
  }

  @override
  String get accessLabel => 'What they can do';

  @override
  String get accessChosenLocations => 'Chosen locations';

  @override
  String get accessWholeBusiness => 'Whole business';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get roleStorekeeper => 'Storekeeper';

  @override
  String get roleNone => 'No access';

  @override
  String get permissionsLabel => 'Change permissions for this person';

  @override
  String get permissionsExplain =>
      'Changes apply at every location they work at.';

  @override
  String get permissionDefault => 'As their role';

  @override
  String get permissionAllowed => 'Allowed';

  @override
  String get permissionRemoved => 'Not allowed';

  @override
  String get permSalesCreate => 'Sell';

  @override
  String get permSalesDiscount => 'Give discounts';

  @override
  String get permPricesChange => 'Change prices';

  @override
  String get permCostsView => 'See cost price and profit';

  @override
  String get permPaymentsCustomerCollect => 'Collect from customers';

  @override
  String get permPaymentsSupplierPay => 'Pay suppliers';

  @override
  String get permExpensesRecord => 'Record expenses';

  @override
  String get permStockView => 'See stock';

  @override
  String get permStockReceive => 'Receive stock';

  @override
  String get permStockAdjust => 'Correct stock';

  @override
  String get permStockCount => 'Count stock';

  @override
  String get permTransfersApprove => 'Approve transfers';

  @override
  String get permReportsLocation => 'Reports for their locations';

  @override
  String get permReportsConsolidated => 'Reports for the whole business';

  @override
  String get permEmployeesManage => 'Manage employees';

  @override
  String get permLocationsManage => 'Manage locations';

  @override
  String get permDevicesManage => 'Manage phones';

  @override
  String get permDataExport => 'Export data';

  @override
  String get statusInvited => 'Invited, not accepted yet';

  @override
  String get statusDeactivated => 'Deactivated';

  @override
  String get deactivateAction => 'Deactivate';

  @override
  String get reactivateAction => 'Reactivate';

  @override
  String get cancelInvitationAction => 'Cancel invitation';

  @override
  String deactivateConfirm(String name, String business) {
    return '$name will lose access to $business right away. Their history is kept.';
  }

  @override
  String cancelInvitationConfirm(String name) {
    return '$name won\'t be able to join with this invitation.';
  }

  @override
  String get employeeReadOnlySelf => 'Ask an owner to change your own access.';

  @override
  String get employeeReadOnly =>
      'Only an owner can change this person\'s access.';

  @override
  String get devicesTitle => 'Phones';

  @override
  String get deviceThisPhone => 'This phone';

  @override
  String get deviceUnknownModel => 'Phone';

  @override
  String deviceLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String deviceRemovedOn(String date) {
    return 'Removed $date';
  }

  @override
  String deviceUsedBy(String names) {
    return 'Used by $names';
  }

  @override
  String get removeDeviceAction => 'Remove';

  @override
  String removeDeviceTitle(String code) {
    return 'Remove $code?';
  }

  @override
  String removeDeviceConfirm(String business) {
    return 'Everyone on this phone is signed out of $business. Work on it that hasn\'t been sent yet will be lost.';
  }

  @override
  String get changePinAction => 'Change my PIN';

  @override
  String get pinCurrentTitle => 'Enter your current PIN';

  @override
  String get pinChanged => 'Your PIN was changed.';

  @override
  String get biometricUnlockLabel => 'Unlock with fingerprint';

  @override
  String get biometricUnlockHelper =>
      'Instead of typing your PIN on this phone. Your PIN still works.';

  @override
  String get biometricWarningTitle => 'Turn on fingerprint unlock?';

  @override
  String get biometricWarning =>
      'Anyone whose fingerprint is saved on this phone will be able to open your account. Turn this on only if the phone\'s fingerprints are all yours.';

  @override
  String get turnOnAction => 'Turn on';

  @override
  String get useFingerprintAction => 'Use fingerprint';

  @override
  String biometricReason(String name) {
    return 'Confirm it\'s $name';
  }

  @override
  String get lockAfterLabel => 'Lock after';

  @override
  String lockAfterMinutes(int count) {
    return 'After $count min without a touch';
  }

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncStateSynced => 'All changes sent';

  @override
  String get syncStateSyncing => 'Sending…';

  @override
  String get syncStateOffline =>
      'Offline. Changes are sent when the phone is back online.';

  @override
  String syncSignInToSend(int count, String business) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sign in to send the $count changes waiting for $business',
      one: 'Sign in to send the change waiting for $business',
    );
    return '$_temp0';
  }

  @override
  String syncLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncNever => 'Not synced yet';

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '1 change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String syncAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes need your attention',
      one: '1 change needs your attention',
    );
    return '$_temp0';
  }

  @override
  String get syncWaitingTitle => 'Waiting to be sent';

  @override
  String get syncChooseTitle => 'Choose which stays';

  @override
  String get syncFailedTitle => 'Not accepted';

  @override
  String get syncNowAction => 'Sync now';

  @override
  String get syncDiscardAction => 'Discard';

  @override
  String get syncDiscardConfirm =>
      'Discard this change? It will not be sent, and it is undone on this phone.';

  @override
  String syncAddLocation(String name) {
    return 'Add location $name';
  }

  @override
  String syncChangeLocation(String name) {
    return 'Change location $name';
  }

  @override
  String get syncOtherChange => 'A change';

  @override
  String syncMadeBy(String person, String time) {
    return '$person · $time';
  }

  @override
  String get syncSomeoneSignedOut => 'Someone who signed out';

  @override
  String syncConflictNotice(String name) {
    return '$name was changed on another phone. Your change was not saved.';
  }

  @override
  String get unsentWarningTitle => 'Changes not sent yet';

  @override
  String unsentWarning(int count, String business) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes made on this phone haven\'t been sent yet. If you continue, they will still be sent when someone from $business signs in.',
      one:
          '1 change made on this phone hasn\'t been sent yet. If you continue, it will still be sent when someone from $business signs in.',
    );
    return '$_temp0';
  }

  @override
  String switcherUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not sent',
      one: '1 not sent',
    );
    return '$_temp0';
  }

  @override
  String get errorAccessRemoved =>
      'This person no longer has access to this business.';

  @override
  String get errorActorNotOnDevice =>
      'The person who made this change has not signed in on this phone.';

  @override
  String get settingsSync => 'Sync';

  @override
  String get locationCodeInUse => 'Another location uses this code.';

  @override
  String get homeProducts => 'Products';

  @override
  String get productsTitle => 'Products';

  @override
  String get productsSearchHint => 'Search by name or code';

  @override
  String get productsEmpty => 'No products yet.';

  @override
  String get productsNoMatch => 'No product matches.';

  @override
  String get productsShowArchived => 'Archived';

  @override
  String get categoryAll => 'All';

  @override
  String get addProductAction => 'Add product';

  @override
  String get newProductTitle => 'New product';

  @override
  String get editProductTitle => 'Product';

  @override
  String get productNameLabel => 'Name';

  @override
  String get productCategoryLabel => 'Category';

  @override
  String get productNoCategory => 'No category';

  @override
  String get productCodeLabel => 'Code (optional)';

  @override
  String get productCodeInvalid => 'Up to 20 letters, digits or dashes.';

  @override
  String get productCodeInUse => 'Another product uses this code.';

  @override
  String get productTaxExempt => 'Tax exempt';

  @override
  String productSameName(String name) {
    return 'There is already a product called $name.';
  }

  @override
  String get saveAnywayAction => 'Save anyway';

  @override
  String get saveAndAddAction => 'Save and add another';

  @override
  String get archiveAction => 'Archive';

  @override
  String get restoreAction => 'Restore';

  @override
  String get archivedLabel => 'Archived';

  @override
  String get unitsLabel => 'Units';

  @override
  String get baseUnitLabel => 'Base unit';

  @override
  String get baseUnitHelper =>
      'Stock is counted in this unit. It can\'t be changed later.';

  @override
  String get addUnitAction => 'Add unit';

  @override
  String get unitOther => 'Other';

  @override
  String get unitNameLabel => 'Unit name';

  @override
  String unitFactorLabel(String base) {
    return 'How many $base in one?';
  }

  @override
  String get unitFactorInvalid =>
      'Enter a number above 0, with up to 3 decimals.';

  @override
  String unitEquation(String unit, String factor, String base) {
    return '1 $unit = $factor $base';
  }

  @override
  String get unitDuplicate => 'This product already has this unit.';

  @override
  String get unitPiece => 'piece';

  @override
  String get unitBottle => 'bottle';

  @override
  String get unitPacket => 'packet';

  @override
  String get unitCarton => 'carton';

  @override
  String get unitSack => 'sack';

  @override
  String get unitKg => 'kg';

  @override
  String get unitGram => 'gram';

  @override
  String get unitLitre => 'litre';

  @override
  String get unitMetre => 'metre';

  @override
  String get unitDozen => 'dozen';

  @override
  String get unitBundle => 'bundle';

  @override
  String get pricesTitle => 'Prices';

  @override
  String get priceInvalid => 'Enter an amount, with up to 2 decimals.';

  @override
  String get priceNone => 'No price';

  @override
  String priceTaxIncluded(String tax) {
    return 'incl. $tax';
  }

  @override
  String priceTaxAdded(String tax) {
    return '+ $tax';
  }

  @override
  String get levelRetail => 'Retail';

  @override
  String get levelWholesale => 'Wholesale';

  @override
  String get pricesAllLocations => 'All locations';

  @override
  String get pricesLocationHelper =>
      'Where a location has no price of its own, the price for all locations applies (in grey).';

  @override
  String priceDialogTitle(String product, String unit, String level) {
    return '$product · $unit · $level';
  }

  @override
  String get clearPriceAction => 'Clear';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get addCategoryAction => 'Add category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get priceLevelsTitle => 'Price levels';

  @override
  String get addPriceLevelAction => 'Add price level';

  @override
  String get priceLevelNameLabel => 'Price level name';

  @override
  String priceLevelLimit(int max) {
    return 'At most $max price levels can be in use.';
  }

  @override
  String get errorLastPriceLevel =>
      'A business keeps at least one price level.';

  @override
  String get errorUnitRules =>
      'These units break a rule. Check the base unit and that no unit is twice.';

  @override
  String get pricesTaxTitle => 'Prices and tax';

  @override
  String get pricesPerLocationLabel => 'Prices differ by location';

  @override
  String get pricesPerLocationHelper =>
      'Each shop or warehouse can have its own prices. Where it has none, the price for all locations applies.';

  @override
  String get taxLabel => 'Sales tax';

  @override
  String get taxOff => 'No tax';

  @override
  String get taxNameLabel => 'Tax name, as on receipts';

  @override
  String get taxRateLabel => 'Rate (%)';

  @override
  String get taxRateInvalid =>
      'Enter a rate from 0 to 100, with up to 2 decimals.';

  @override
  String get taxIncludedLabel => 'Prices include the tax';

  @override
  String get taxIncludedHelper => 'Off: the tax is added on top at the sale.';

  @override
  String taxSummary(String name, String rate) {
    return '$name $rate%';
  }

  @override
  String syncAddProduct(String name) {
    return 'Add product $name';
  }

  @override
  String syncChangeProduct(String name) {
    return 'Change product $name';
  }

  @override
  String syncSetPrice(String name) {
    return 'Price of $name';
  }

  @override
  String syncAddCategory(String name) {
    return 'Add category $name';
  }

  @override
  String syncChangeCategory(String name) {
    return 'Change category $name';
  }

  @override
  String syncAddPriceLevel(String name) {
    return 'Add price level $name';
  }

  @override
  String syncChangePriceLevel(String name) {
    return 'Change price level $name';
  }

  @override
  String syncPriceConflictNotice(String product, String unit, String level) {
    return 'The price of $product ($unit, $level) was changed on another phone. Your change was not saved.';
  }

  @override
  String get permProductsManage => 'Manage products';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get signInAction => 'Sign in';

  @override
  String get forgotPasswordAction => 'Forgot password?';

  @override
  String get noAccountYet => 'New to Vexon?';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get createAccountPrompt => 'Enter your email';

  @override
  String get createAccountHint => 'name@example.com';

  @override
  String get createAccountExplain =>
      'We\'ll send a 6-digit code to it, to check that it\'s yours. If you were invited, use the email the invitation came to.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordExplain =>
      'We\'ll send a 6-digit code to the account\'s email. Then you choose a new password.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Type the password again';

  @override
  String get passwordHelper => 'At least 6 characters.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get setPasswordTitle => 'Choose a password';

  @override
  String get setPasswordExplain =>
      'You\'ll sign in with your email or phone number and this password. No code needed.';

  @override
  String get changePasswordAction => 'Change password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get errorPasswordTooShort => 'Use at least 6 characters.';

  @override
  String get errorPasswordTooLong => 'Use at most 128 characters.';

  @override
  String get errorPasswordTooCommon => 'This password is too easy to guess.';

  @override
  String get errorPasswordsDiffer => 'The passwords don\'t match.';

  @override
  String get errorInvalidCredentials =>
      'The email, phone or password is not correct.';

  @override
  String get errorCurrentPasswordWrong =>
      'The current password is not correct.';

  @override
  String errorTooManyPasswordTries(int minutes) {
    return 'Too many tries. Try again in $minutes min, or use Forgot password?';
  }

  @override
  String get errorPasswordTokenInvalid =>
      'This step has expired. Start again: request a new code.';

  @override
  String get stockTitle => 'Stock';

  @override
  String get stockNoLocation =>
      'You can’t see stock at any location. Ask the owner.';

  @override
  String get stockLocationLabel => 'Location';

  @override
  String get stockFilterAll => 'All';

  @override
  String get stockBelowZero => 'Below zero';

  @override
  String get stockLow => 'Low';

  @override
  String get stockNeverSynced => 'Not synced yet';

  @override
  String stockUpdatedAt(String when) {
    return 'Updated $when';
  }

  @override
  String get stockJustNow => 'just now';

  @override
  String stockMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String stockHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String stockDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get stockOpeningAction => 'Opening stock';

  @override
  String get stockOpeningTitle => 'Opening stock';

  @override
  String get stockOpeningHint =>
      'Products with no stock here yet. Type what you have now.';

  @override
  String get stockOpeningNone =>
      'Every product already has stock here. Use Adjust to change it.';

  @override
  String get stockOpeningNothing =>
      'Enter a quantity for at least one product.';

  @override
  String stockOpeningSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opening stock saved for $count products',
      one: 'Opening stock saved for 1 product',
    );
    return '$_temp0';
  }

  @override
  String get stockOpeningExists =>
      'This product already has opening stock here. Use Adjust.';

  @override
  String get stockProductArchived =>
      'This product is archived: it can’t get opening stock.';

  @override
  String get stockAdjustAction => 'Adjust';

  @override
  String get stockAdjustTitle => 'Adjust stock';

  @override
  String get stockOnHand => 'In stock';

  @override
  String stockOnHandNow(String quantity) {
    return 'In stock now: $quantity';
  }

  @override
  String stockLowLevel(String quantity) {
    return 'Low at $quantity';
  }

  @override
  String get stockIn => 'In';

  @override
  String get stockOut => 'Out';

  @override
  String get stockQuantityLabel => 'Quantity';

  @override
  String get stockCountedLabel => 'Counted';

  @override
  String get stockQuantityRequired => 'Enter a quantity.';

  @override
  String get stockQuantityInvalid => 'Enter a number, with up to 3 decimals.';

  @override
  String get stockQuantityPrecision =>
      'Too small for this unit: use a larger quantity or the base unit.';

  @override
  String get stockReasonLabel => 'Reason';

  @override
  String get stockReasonRequired => 'Choose a reason.';

  @override
  String get stockNoteLabel => 'Note (optional)';

  @override
  String get stockNoteRequired => 'Add a note for Other.';

  @override
  String stockCostLabel(String unit) {
    return 'Cost per $unit (optional)';
  }

  @override
  String get stockCostShort => 'Cost';

  @override
  String get stockCostInvalid => 'Enter an amount in Birr.';

  @override
  String get reasonDamaged => 'Damaged';

  @override
  String get reasonExpired => 'Expired';

  @override
  String get reasonLost => 'Lost or stolen';

  @override
  String get reasonOwnUse => 'Own use';

  @override
  String get reasonCorrection => 'Correction';

  @override
  String get reasonFound => 'Found';

  @override
  String get reasonOther => 'Other';

  @override
  String get stockKindOpening => 'Opening stock';

  @override
  String get stockKindAdjustment => 'Adjustment';

  @override
  String get stockKindCount => 'Count';

  @override
  String get stockHistoryTitle => 'History';

  @override
  String get stockHistoryMore => 'Show older';

  @override
  String get stockHistoryEmpty => 'No movements yet.';

  @override
  String get stockHistoryOffline => 'Connect to see the full history.';

  @override
  String get stockWaiting => 'Waiting to send';

  @override
  String stockBalanceAfter(String quantity) {
    return 'Left: $quantity';
  }

  @override
  String get stockCountAction => 'Count';

  @override
  String get stockCountTitle => 'Stock count';

  @override
  String get stockCountHint =>
      'Type what you count. The expected quantity shows when you finish.';

  @override
  String stockCountFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish ($count products)',
      one: 'Finish (1 product)',
      zero: 'Finish count',
    );
    return '$_temp0';
  }

  @override
  String get stockCountNothing => 'Count at least one product.';

  @override
  String stockCountSummary(int counted, int differing) {
    return '$counted counted, $differing differ';
  }

  @override
  String stockCountLine(String counted, String expected) {
    return 'Counted $counted · expected $expected';
  }

  @override
  String get stockCountSame => 'Same';

  @override
  String stockCountMore(String quantity) {
    return '+$quantity more';
  }

  @override
  String stockCountLess(String quantity) {
    return '−$quantity less';
  }

  @override
  String get stockCountBack => 'Back';

  @override
  String get stockCountRecord => 'Record count';

  @override
  String get stockCountSaved => 'Count recorded.';

  @override
  String stockCountStale(int minutes) {
    return 'This phone last synced $minutes min ago. Other phones’ sales may be missing. Sync first?';
  }

  @override
  String get stockCountNeverSynced =>
      'This phone hasn’t synced stock yet. Other phones’ sales may be missing. Sync first?';

  @override
  String get stockCountAnyway => 'Count anyway';

  @override
  String homeStockNegative(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products below zero',
      one: '1 product below zero',
    );
    return '$_temp0';
  }

  @override
  String homeStockLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products low',
      one: '1 product low',
    );
    return '$_temp0';
  }

  @override
  String productLowStockLabel(String unit) {
    return 'Low stock at ($unit, optional)';
  }

  @override
  String get productLowStockHint =>
      'Flagged as low at or below this, at every location.';

  @override
  String get productLowStockInvalid => 'Enter a number, with up to 3 decimals.';

  @override
  String syncStockOpening(String name) {
    return 'Opening stock of $name';
  }

  @override
  String syncStockAdjust(String name) {
    return 'Stock adjustment of $name';
  }

  @override
  String syncStockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stock count of $count products',
      one: 'Stock count of 1 product',
    );
    return '$_temp0';
  }

  @override
  String get permSalesReturn => 'Take returns';

  @override
  String syncSale(String number) {
    return 'Sale $number';
  }

  @override
  String syncSaleReturn(String number) {
    return 'Return $number';
  }

  @override
  String get stockKindSale => 'Sale';

  @override
  String get stockKindReturn => 'Return';

  @override
  String get searchClear => 'Clear search';

  @override
  String get sellNoLocation => 'You can’t sell at any location. Ask the owner.';

  @override
  String sellNoCode(String location) {
    return '$location has no code yet. Connect to the internet once, then sell.';
  }

  @override
  String get sellPriceLevelLabel => 'Price level';

  @override
  String sellInCart(String quantity) {
    return '$quantity in the cart';
  }

  @override
  String get cartTitle => 'Cart';

  @override
  String cartItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cartEmpty => 'Nothing in the cart yet.';

  @override
  String get cartClearAction => 'Empty the cart';

  @override
  String get cartClearConfirm => 'Remove everything from the cart?';

  @override
  String cartStockLeft(String quantity) {
    return '$quantity left here';
  }

  @override
  String get cartStockNone => 'None left here';

  @override
  String cartPriceChanged(String before, String price, String product) {
    return 'The price of $product is now $price (was $before)';
  }

  @override
  String cartPriceKeep(String before) {
    return 'Keep $before';
  }

  @override
  String get cartPriceSeen => 'OK';

  @override
  String get cartMore => 'Add one';

  @override
  String get cartLess => 'Take one off';

  @override
  String get cartRemove => 'Remove';

  @override
  String get discountAction => 'Discount';

  @override
  String get discountAmount => 'Amount';

  @override
  String get discountPercent => 'Percent';

  @override
  String get discountRemove => 'Remove discount';

  @override
  String get discountTooLarge => 'The discount is more than the total.';

  @override
  String get discountNotAllowed =>
      'You can’t change prices or give discounts. Take them out, or ask a manager.';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get priceEnter => 'Enter a price';

  @override
  String priceForOne(String unit) {
    return 'Price of 1 $unit';
  }

  @override
  String priceUseSet(String price) {
    return 'Use the set price ($price)';
  }

  @override
  String get amountTooLarge => 'An amount is too large.';

  @override
  String get saleSubtotal => 'Subtotal';

  @override
  String get saleTotal => 'Total';

  @override
  String get payAction => 'Pay';

  @override
  String get payDue => 'Amount due';

  @override
  String get payCash => 'Cash';

  @override
  String get payTelebirr => 'telebirr';

  @override
  String get payCbeBirr => 'CBE Birr';

  @override
  String get payBank => 'Bank transfer';

  @override
  String get payOther => 'Other';

  @override
  String get payGiven => 'Given by the customer';

  @override
  String get payChange => 'Change';

  @override
  String get payReference => 'Reference (optional)';

  @override
  String get payAdd => 'Add payment';

  @override
  String get payRemove => 'Remove payment';

  @override
  String payStillDue(String amount) {
    return 'Still due: $amount';
  }

  @override
  String payTooMuch(String amount) {
    return '$amount too much';
  }

  @override
  String get payComplete => 'Complete';

  @override
  String get saleNotSaved => 'The sale wasn’t saved. Try again.';

  @override
  String get saleDone => 'Sale recorded';

  @override
  String get newSaleAction => 'New sale';

  @override
  String get receiptNotFiscal => 'This is not a fiscal (tax) receipt.';

  @override
  String get shareAction => 'Share';

  @override
  String get shareImage => 'As an image';

  @override
  String get shareText => 'As text';

  @override
  String get shareFailed => 'The receipt couldn’t be shared.';

  @override
  String priceSetIs(String price) {
    return 'Set price: $price';
  }

  @override
  String get homeSales => 'Sales';

  @override
  String get salesSearchHint => 'Search by number';

  @override
  String get salesAllDays => 'All days';

  @override
  String get salesToday => 'Today';

  @override
  String get salesChooseDay => 'Choose a day';

  @override
  String get salesNone => 'No sales here.';

  @override
  String get salesOffline =>
      'These are this phone’s sales. Connect to see the others.';

  @override
  String get salesMore => 'Show older';

  @override
  String get saleWaiting => 'Waiting to send';

  @override
  String get saleHeld => 'Waiting for the owner';

  @override
  String saleReturned(String amount) {
    return '$amount given back';
  }

  @override
  String get saleNotHere => 'Connect to find this sale.';

  @override
  String get returnsTitle => 'Returns';

  @override
  String get returnAction => 'Return';

  @override
  String get returnAll => 'Return everything';

  @override
  String returnLeft(String quantity) {
    return '$quantity can be returned';
  }

  @override
  String get returnNoneLeft => 'All returned';

  @override
  String returnTooMuch(String quantity) {
    return 'Only $quantity of this line can still be returned.';
  }

  @override
  String get returnRestock => 'Put back in stock';

  @override
  String get returnNotRestocked => 'not put back in stock';

  @override
  String get returnReason => 'Reason';

  @override
  String get returnReasonRequired => 'Say why it was returned.';

  @override
  String get returnNothing => 'Choose what is returned.';

  @override
  String get returnGiveBack => 'To give back';

  @override
  String get returnSaved => 'Return recorded.';

  @override
  String get returnNotSaved => 'The return wasn’t saved. Try again.';

  @override
  String homeReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records for you to review',
      one: '1 record for you to review',
    );
    return '$_temp0';
  }

  @override
  String get reviewTitle => 'To review';

  @override
  String get reviewNone => 'Nothing to review.';

  @override
  String get reviewOffline => 'Connect to the internet to review these.';

  @override
  String reviewMore(int shown, int total) {
    return 'The first $shown of $total. The others show once these are reviewed.';
  }

  @override
  String reviewDeactivated(String person) {
    return '$person no longer had access to the business when this arrived.';
  }

  @override
  String reviewNoPermission(String person) {
    return '$person didn’t have permission for this when it arrived.';
  }

  @override
  String reviewNoDiscount(String person) {
    return '$person didn’t have permission to change a price or give a discount when this arrived.';
  }

  @override
  String get reviewExceeds => 'This gives back more than was left of the sale.';

  @override
  String get reviewSaleHeld => 'Its sale is held for review too.';

  @override
  String get reviewSaleFirst =>
      'Review the sale first: this return is recorded with it.';

  @override
  String get reviewOtherReason => 'This was held back for you to decide.';

  @override
  String reviewPriceChanged(String price, String product, String set) {
    return '$product: sold at $price, the set price is $set';
  }

  @override
  String reviewCountLine(String counted, String expected) {
    return '$counted counted, $expected expected';
  }

  @override
  String get reviewAccept => 'Accept';

  @override
  String get reviewDismiss => 'Dismiss';

  @override
  String get reviewAccepted => 'Accepted and recorded.';

  @override
  String get reviewDismissed => 'Dismissed. It stays in the log.';

  @override
  String reviewReturnsToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count returns too.',
      one: 'Its return too.',
    );
    return '$_temp0';
  }

  @override
  String get reviewAlready => 'This was already reviewed.';

  @override
  String get reviewCantRecord =>
      'This can’t be recorded any more. You can dismiss it.';

  @override
  String get reviewCanDismiss => 'You can dismiss this.';

  @override
  String get reviewDismissTitle => 'Dismiss this?';

  @override
  String get reviewDismissMessage =>
      'It won’t be recorded, and this can’t be undone.';

  @override
  String reviewDismissReturns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count returns are dismissed too.',
      one: 'Its return is dismissed too.',
    );
    return '$_temp0';
  }

  @override
  String get reviewWhyRequired => 'Say why it is dismissed.';

  @override
  String get businessDetailsTitle => 'Business details';

  @override
  String get businessDetailsHelp => 'These are on the receipts you share.';

  @override
  String get businessCityLabel => 'City (optional)';

  @override
  String get businessAddressLabel => 'Address (optional)';

  @override
  String get businessTinField => 'TIN (optional)';

  @override
  String get businessTinLabel => 'TIN';

  @override
  String get businessDetailsSaved => 'Saved. New receipts show it.';

  @override
  String get permSalesCredit => 'Sell on credit';

  @override
  String get permCustomersManage => 'Manage customers';

  @override
  String get customersOwing => 'Who owes';

  @override
  String get customersTotalOwed => 'Customers owe you';

  @override
  String get customersSearchHint => 'Name or phone number';

  @override
  String get customersEmpty => 'No customers yet.';

  @override
  String get customersNoneOwe => 'Nobody owes you anything.';

  @override
  String get customersNoMatch => 'No customer found.';

  @override
  String get customersNotAllowed => 'You can’t see customers. Ask the owner.';

  @override
  String get customerAdd => 'Add customer';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String get customerNameLabel => 'Name';

  @override
  String get customerPhoneLabel => 'Phone number (optional)';

  @override
  String get customerLimitLabel => 'Credit limit (optional)';

  @override
  String get customerLimitHelp => 'The most they may owe. 0 for no credit.';

  @override
  String customerLimitIs(String amount) {
    return 'Credit limit: $amount';
  }

  @override
  String customerSameName(String name) {
    return 'There is already a customer called $name.';
  }

  @override
  String customerSamePhone(String name) {
    return '$name already has this phone number.';
  }

  @override
  String customerOpenExisting(String name) {
    return 'Open $name';
  }

  @override
  String get customerSaveAnyway => 'Save anyway';

  @override
  String get customerArchive => 'Archive';

  @override
  String get customerNotSaved => 'The customer wasn’t saved. Try again.';

  @override
  String customerOwes(String amount) {
    return 'Owes $amount';
  }

  @override
  String customerPaidAhead(String amount) {
    return 'Paid $amount ahead';
  }

  @override
  String get customerOwesNothing => 'Owes nothing';

  @override
  String customerLastPaid(String date) {
    return 'Last paid $date';
  }

  @override
  String get customerNeverPaid => 'No payment yet';

  @override
  String get moneyReceived => 'Money received';

  @override
  String customerPaymentNumber(String number) {
    return 'Money received $number';
  }

  @override
  String get customerPaymentCancelled => 'Cancelled';

  @override
  String get collectAmount => 'Amount received';

  @override
  String collectSave(String amount) {
    return 'Record $amount';
  }

  @override
  String collectAhead(String extra, String name, String owed) {
    return '$name owes $owed. The other $extra will be kept as paid ahead.';
  }

  @override
  String collectAllAhead(String extra, String name) {
    return '$name owes nothing. The $extra will be kept as paid ahead.';
  }

  @override
  String get collectNotSaved => 'The payment wasn’t saved. Try again.';

  @override
  String get collectNoLocation =>
      'You can’t record money received at any location. Ask the owner.';

  @override
  String collectNoCode(String location) {
    return '$location has no code yet. Connect to the internet once, then record the money.';
  }

  @override
  String receiptFrom(String name) {
    return 'Received from: $name';
  }

  @override
  String receiptReceivedBy(String name) {
    return 'Received by: $name';
  }

  @override
  String get receiptStillOwes => 'Still owes';

  @override
  String get receiptPaidAhead => 'Paid ahead';

  @override
  String get customerHistoryOffline => 'Connect to see the history.';

  @override
  String get customerHistoryEmpty => 'Nothing recorded yet.';

  @override
  String get customerEntryOpening => 'Owed before';

  @override
  String get customerEntryWontBePaid => 'Won’t be paid';

  @override
  String get customerEntryMistake => 'Mistake corrected';

  @override
  String get customerEntryCorrection => 'Debt corrected';

  @override
  String customerEntryCancelled(String number) {
    return 'Payment $number cancelled';
  }

  @override
  String customerEntryPaid(String amount) {
    return '$amount paid';
  }

  @override
  String syncAddCustomer(String name) {
    return 'Add customer $name';
  }

  @override
  String syncChangeCustomer(String name) {
    return 'Change customer $name';
  }

  @override
  String get payCustomer => 'Customer';

  @override
  String get payWalkIn => 'Walk-in';

  @override
  String get payChooseCustomer => 'Choose a customer';

  @override
  String get payRemoveCustomer => 'Remove customer';

  @override
  String get payOnCredit => 'On credit';

  @override
  String get payAllCredit => 'All on credit';

  @override
  String payCompleteCredit(String amount) {
    return 'Complete, $amount on credit';
  }

  @override
  String payAfter(String owed) {
    return 'After this: $owed';
  }

  @override
  String payChooseToOwe(String amount) {
    return 'Choose a customer to leave $amount unpaid.';
  }

  @override
  String payNoCredit(String amount) {
    return '$amount is still to be paid. You can’t sell on credit.';
  }

  @override
  String creditOverLimit(String limit, String name, String owed) {
    return '$name may owe up to $limit and owes $owed.';
  }

  @override
  String get creditAskManager => 'Ask a manager.';

  @override
  String get creditSellAnyway => 'Sell anyway';

  @override
  String get returnOffDebt => 'Take off what they owe';

  @override
  String returnOffDebtMost(String amount) {
    return 'At most $amount.';
  }

  @override
  String get returnOffDebtDone => 'Taken off the debt';

  @override
  String receiptCustomer(String name) {
    return 'Customer: $name';
  }

  @override
  String saleOnCredit(String amount) {
    return '$amount on credit';
  }

  @override
  String get debtOpeningAction => 'They already owed';

  @override
  String get debtOpeningHelp =>
      'What was in the notebook before Vexon. It can be entered once.';

  @override
  String get debtCorrectAction => 'Correct the debt';

  @override
  String get debtLess => 'They owe less';

  @override
  String get debtMore => 'They owe more';

  @override
  String get debtMistake => 'Mistake';

  @override
  String get debtNotSaved => 'This wasn’t saved. Try again.';

  @override
  String get customerOpeningExists =>
      'What they already owed was entered before. Correct the debt instead.';

  @override
  String get paymentCancelAction => 'Cancel this payment';

  @override
  String paymentCancelMessage(String amount, String name) {
    return '$amount is added back to what $name owes. This can’t be undone.';
  }

  @override
  String get paymentCancelWhy => 'Say why it is cancelled.';

  @override
  String get paymentCancelKeep => 'Keep it';

  @override
  String get paymentCancelOffline => 'Connect to cancel this payment.';

  @override
  String get paymentCancelDone => 'Payment cancelled.';

  @override
  String get paymentCancelAlready => 'This payment was already cancelled.';

  @override
  String get statementTitle => 'Statement';

  @override
  String get statementThisMonth => 'This month';

  @override
  String get statementLastMonth => 'Last month';

  @override
  String get statementAll => 'All';

  @override
  String get statementStart => 'At the start';

  @override
  String get statementEnd => 'At the end';

  @override
  String statementGivenBack(String amount) {
    return '$amount given back';
  }

  @override
  String get statementEmpty => 'Nothing in this period.';

  @override
  String get statementOffline => 'Connect to make a statement.';

  @override
  String statementMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entries made on this phone aren’t recorded yet, so they aren’t here.',
      one: '1 entry made on this phone isn’t recorded yet, so it isn’t here.',
    );
    return '$_temp0';
  }

  @override
  String conflictAsk(String name) {
    return '$name was changed on another phone too. Which one stays?';
  }

  @override
  String conflictMine(String value) {
    return 'Yours: $value';
  }

  @override
  String conflictTheirs(String value) {
    return 'The other: $value';
  }

  @override
  String get conflictNothing => 'none';

  @override
  String get conflictKeepMine => 'Keep mine';

  @override
  String get conflictKeepTheirs => 'Keep the other';

  @override
  String get conflictPhone => 'Phone number';

  @override
  String get conflictNote => 'Note';

  @override
  String get conflictLimit => 'Credit limit';

  @override
  String reviewNoCredit(String person) {
    return '$person didn’t have permission to sell on credit when this arrived.';
  }

  @override
  String syncDebtOpening(String name) {
    return 'What $name already owed';
  }

  @override
  String syncDebtCorrect(String name) {
    return 'Correct what $name owes';
  }
}
