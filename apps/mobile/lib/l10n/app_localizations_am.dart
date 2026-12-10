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

  @override
  String get errorVersionConflict =>
      'ሌላ ሰው ይህንን ቀይሮታል። ወደ ኋላ ተመልሰው እንደገና ይሞክሩ።';

  @override
  String get errorPermissionDenied => 'ይህንን ለማድረግ ፈቃድ የለዎትም።';

  @override
  String get errorLastOwner => 'አንድ ንግድ ቢያንስ አንድ ባለቤት ያስፈልገዋል።';

  @override
  String get errorMemberExists => 'ይህ ኢሜይል አስቀድሞ አባል ነው ወይም ተጋብዟል።';

  @override
  String get errorNotAccepted => 'ይህ ሰው ግብዣውን ገና አልተቀበለም።';

  @override
  String get errorInvalidEmail => 'ትክክለኛ ኢሜይል ያስገቡ።';

  @override
  String get errorNeedsAccess => 'ለመላው ንግዱ ወይም ቢያንስ ለአንድ ቦታ ሚና ይምረጡ።';

  @override
  String get cancelAction => 'ተው';

  @override
  String get locationsTitle => 'ቦታዎች';

  @override
  String get addLocationAction => 'ቦታ ጨምር';

  @override
  String get newLocationTitle => 'አዲስ ቦታ';

  @override
  String get editLocationTitle => 'ቦታ አስተካክል';

  @override
  String get locationNameLabel => 'ስም';

  @override
  String get locationKindShop => 'ሱቅ';

  @override
  String get locationKindWarehouse => 'መጋዘን';

  @override
  String get locationCodeLabel => 'አጭር ኮድ';

  @override
  String get locationCodeHelperNew =>
      'ከ2 እስከ 4 ፊደል ወይም አሃዝ፤ በደረሰኝ ቁጥሮች ውስጥ ይገባል። ባዶ ከተዉት እኛ እንመርጣለን።';

  @override
  String get locationCodeHelper => 'ከ2 እስከ 4 ፊደል ወይም አሃዝ፤ በደረሰኝ ቁጥሮች ውስጥ ይገባል።';

  @override
  String get locationCodeInvalid => 'ከ2 እስከ 4 ፊደል ወይም አሃዝ ይጠቀሙ።';

  @override
  String locationCodeTaken(String suggestion) {
    return 'ሌላ ቦታ ይህንን ኮድ ይጠቀማል። $suggestion ይሞክሩ።';
  }

  @override
  String get locationCanSell => 'እዚህ ሽያጭ ይካሄዳል';

  @override
  String get locationCanSellShort => 'ይሸጣል';

  @override
  String get locationActive => 'በስራ ላይ';

  @override
  String get locationActiveHelper => 'መጠቀም ለማቆም ያጥፉት። ታሪኩ ይቀመጣል።';

  @override
  String get locationInactive => 'በስራ ላይ አይደለም';

  @override
  String get employeesTitle => 'ሰራተኞች';

  @override
  String get inviteEmployeeAction => 'ሰው ጋብዝ';

  @override
  String get inviteEmployeeTitle => 'ሰው ይጋብዙ';

  @override
  String get editEmployeeTitle => 'ሰራተኛ';

  @override
  String get employeeEmailLabel => 'የሰውየው ኢሜይል';

  @override
  String get employeeEmailHelper => 'ለመቀበል በዚህ ኢሜይል ይገባሉ።';

  @override
  String get employeeNameLabel => 'የሰውየው ስም';

  @override
  String get sendInvitationAction => 'ግብዣ ላክ';

  @override
  String inviteSentTo(String email) {
    return 'ግብዣ ወደ $email ተልኳል።';
  }

  @override
  String get accessLabel => 'ምን ማድረግ ይችላሉ';

  @override
  String get accessChosenLocations => 'የተመረጡ ቦታዎች';

  @override
  String get accessWholeBusiness => 'መላው ንግድ';

  @override
  String get roleOwner => 'ባለቤት';

  @override
  String get roleManager => 'ስራ አስኪያጅ';

  @override
  String get roleCashier => 'ገንዘብ ተቀባይ';

  @override
  String get roleStorekeeper => 'ንብረት ጠባቂ';

  @override
  String get roleNone => 'መዳረሻ የለም';

  @override
  String get permissionsLabel => 'የዚህን ሰው ፈቃዶች ቀይር';

  @override
  String get permissionsExplain => 'ለውጦቹ በሚሰሩበት ቦታ ሁሉ ይሰራሉ።';

  @override
  String get permissionDefault => 'እንደ ሚናቸው';

  @override
  String get permissionAllowed => 'ተፈቅዷል';

  @override
  String get permissionRemoved => 'አልተፈቀደም';

  @override
  String get permSalesCreate => 'መሸጥ';

  @override
  String get permSalesDiscount => 'ቅናሽ መስጠት';

  @override
  String get permPricesChange => 'ዋጋ መቀየር';

  @override
  String get permCostsView => 'የግዢ ዋጋና ትርፍ ማየት';

  @override
  String get permPaymentsCustomerCollect => 'ከደንበኞች ገንዘብ መቀበል';

  @override
  String get permPaymentsSupplierPay => 'ለአቅራቢዎች መክፈል';

  @override
  String get permExpensesRecord => 'ወጪ መመዝገብ';

  @override
  String get permStockView => 'ዕቃ ማየት';

  @override
  String get permStockReceive => 'ዕቃ መረከብ';

  @override
  String get permStockAdjust => 'የዕቃ መጠን ማስተካከል';

  @override
  String get permStockCount => 'ዕቃ መቁጠር';

  @override
  String get permTransfersApprove => 'የዕቃ ዝውውር ማጽደቅ';

  @override
  String get permReportsLocation => 'የቦታቸው ሪፖርቶች';

  @override
  String get permReportsConsolidated => 'የመላው ንግድ ሪፖርቶች';

  @override
  String get permEmployeesManage => 'ሰራተኞችን ማስተዳደር';

  @override
  String get permLocationsManage => 'ቦታዎችን ማስተዳደር';

  @override
  String get permDevicesManage => 'ስልኮችን ማስተዳደር';

  @override
  String get permDataExport => 'መረጃ ማውጣት';

  @override
  String get statusInvited => 'ተጋብዟል፣ ገና አልተቀበለም';

  @override
  String get statusDeactivated => 'ታግዷል';

  @override
  String get deactivateAction => 'አግድ';

  @override
  String get reactivateAction => 'መልሰህ አንቃ';

  @override
  String get cancelInvitationAction => 'ግብዣውን ሰርዝ';

  @override
  String deactivateConfirm(String name, String business) {
    return '$name ወደ $business ያላቸውን መዳረሻ ወዲያውኑ ያጣሉ። ታሪካቸው ይቀመጣል።';
  }

  @override
  String cancelInvitationConfirm(String name) {
    return '$name በዚህ ግብዣ መቀላቀል አይችሉም።';
  }

  @override
  String get employeeReadOnlySelf => 'የራስዎን መዳረሻ ለመቀየር ባለቤቱን ይጠይቁ።';

  @override
  String get employeeReadOnly => 'የዚህን ሰው መዳረሻ መቀየር የሚችለው ባለቤቱ ብቻ ነው።';

  @override
  String get devicesTitle => 'ስልኮች';

  @override
  String get deviceThisPhone => 'ይህ ስልክ';

  @override
  String get deviceUnknownModel => 'ስልክ';

  @override
  String deviceLastUsed(String date) {
    return 'ለመጨረሻ ጊዜ የተጠቀሙበት $date';
  }

  @override
  String deviceRemovedOn(String date) {
    return '$date ተወግዷል';
  }

  @override
  String deviceUsedBy(String names) {
    return 'ተጠቃሚዎች፦ $names';
  }

  @override
  String get removeDeviceAction => 'አስወግድ';

  @override
  String removeDeviceTitle(String code) {
    return '$code ይወገድ?';
  }

  @override
  String removeDeviceConfirm(String business) {
    return 'በዚህ ስልክ ላይ ያለ ሁሉ ከ$business ይወጣል። ገና ያልተላከ ስራ ይጠፋል።';
  }

  @override
  String get changePinAction => 'ፒኔን ቀይር';

  @override
  String get pinCurrentTitle => 'የአሁኑን ፒንዎን ያስገቡ';

  @override
  String get pinChanged => 'ፒንዎ ተቀይሯል።';

  @override
  String get biometricUnlockLabel => 'በጣት አሻራ ክፈት';

  @override
  String get biometricUnlockHelper => 'በዚህ ስልክ ፒን ከመተየብ ይልቅ። ፒንዎ አሁንም ይሰራል።';

  @override
  String get biometricWarningTitle => 'በጣት አሻራ መክፈት ይብራ?';

  @override
  String get biometricWarning =>
      'በዚህ ስልክ ላይ የጣት አሻራው የተቀመጠ ማንኛውም ሰው መለያዎን መክፈት ይችላል። ይህንን ያብሩ በስልኩ ላይ ያሉት አሻራዎች በሙሉ የእርስዎ ከሆኑ ብቻ ነው።';

  @override
  String get turnOnAction => 'አብራ';

  @override
  String get useFingerprintAction => 'የጣት አሻራ ተጠቀም';

  @override
  String biometricReason(String name) {
    return '$name መሆንዎን ያረጋግጡ';
  }

  @override
  String get lockAfterLabel => 'ከዚህ በኋላ ቆልፍ';

  @override
  String lockAfterMinutes(int count) {
    return 'ሳይነካ $count ደቂቃ ሲቆይ';
  }

  @override
  String get syncTitle => 'ማመሳሰል';

  @override
  String get syncStateSynced => 'ሁሉም ለውጦች ተልከዋል';

  @override
  String get syncStateSyncing => 'በመላክ ላይ…';

  @override
  String get syncStateOffline => 'ከመስመር ውጪ። ስልኩ ወደ መስመር ሲመለስ ለውጦቹ ይላካሉ።';

  @override
  String syncSignInToSend(int count, String business) {
    return 'ለ$business የሚጠብቁትን $count ለውጦች ለመላክ ይግቡ';
  }

  @override
  String syncLastSynced(String time) {
    return 'መጨረሻ የተመሳሰለው $time';
  }

  @override
  String get syncNever => 'ገና አልተመሳሰለም';

  @override
  String syncWaiting(int count) {
    return '$count ለውጦች ለመላክ እየጠበቁ ነው';
  }

  @override
  String syncFailedCount(int count) {
    return '$count ለውጦች ተቀባይነት አላገኙም';
  }

  @override
  String get syncWaitingTitle => 'ለመላክ የሚጠብቁ';

  @override
  String get syncFailedTitle => 'ተቀባይነት ያላገኙ';

  @override
  String get syncNowAction => 'አሁን አመሳስል';

  @override
  String get syncDiscardAction => 'ሰርዝ';

  @override
  String get syncDiscardConfirm => 'ይህ ለውጥ ይሰረዝ? አይላክም፣ በዚህ ስልክ ላይም ይቀለበሳል።';

  @override
  String syncAddLocation(String name) {
    return 'ቦታ $name መጨመር';
  }

  @override
  String syncChangeLocation(String name) {
    return 'ቦታ $name መቀየር';
  }

  @override
  String get syncOtherChange => 'ለውጥ';

  @override
  String syncMadeBy(String person, String time) {
    return '$person · $time';
  }

  @override
  String get syncSomeoneSignedOut => 'የወጣ ሰው';

  @override
  String syncConflictNotice(String name) {
    return '$name በሌላ ስልክ ተቀይሯል። የእርስዎ ለውጥ አልተቀመጠም።';
  }

  @override
  String get unsentWarningTitle => 'ያልተላኩ ለውጦች';

  @override
  String unsentWarning(int count, String business) {
    return 'በዚህ ስልክ የተደረጉ $count ለውጦች ገና አልተላኩም። ከቀጠሉ ከ$business አንድ ሰው ሲገባ ይላካሉ።';
  }

  @override
  String switcherUnsent(int count) {
    return '$count ያልተላኩ';
  }

  @override
  String get errorAccessRemoved => 'ይህ ሰው ከዚህ ንግድ ፈቃዱ ተነስቷል።';

  @override
  String get errorActorNotOnDevice => 'ይህን ለውጥ ያደረገው ሰው በዚህ ስልክ አልገባም።';

  @override
  String get settingsSync => 'ማመሳሰል';

  @override
  String get locationCodeInUse => 'ሌላ ቦታ ይህን ኮድ ይጠቀማል።';
}
