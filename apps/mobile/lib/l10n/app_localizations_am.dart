// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'Vexon';

  @override
  String get appTagline => 'ለንግድዎ የሚያስፈልገው ሁሉ።';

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
  String get homeStock => 'ክምችት';

  @override
  String get homeMoney => 'ገንዘብ';

  @override
  String get homeCustomers => 'ደንበኞች';

  @override
  String get comingSoon => 'በቅርቡ ይመጣል';

  @override
  String get todaySales => 'ዛሬ በዚህ ስልክ የተሸጠ';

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
  String get pinDeleteDigit => 'የመጨረሻውን አሃዝ ሰርዝ';

  @override
  String get pinConfirmAction => 'ፒኑን አረጋግጥ';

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
  String get permStockView => 'ክምችት ማየት';

  @override
  String get permStockReceive => 'ዕቃ መረከብ';

  @override
  String get permStockAdjust => 'የክምችት መጠን ማስተካከል';

  @override
  String get permStockCount => 'ክምችት መቁጠር';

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
  String syncAttention(int count) {
    return '$count ለውጦች የእርስዎን ውሳኔ ይፈልጋሉ';
  }

  @override
  String get syncWaitingTitle => 'ለመላክ የሚጠብቁ';

  @override
  String get syncChooseTitle => 'የትኛው እንደሚቆይ ይምረጡ';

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

  @override
  String get homeProducts => 'ዕቃዎች';

  @override
  String get productsTitle => 'ዕቃዎች';

  @override
  String get productsSearchHint => 'በስም ወይም በኮድ ይፈልጉ';

  @override
  String get productsEmpty => 'እስካሁን ዕቃ የለም።';

  @override
  String get productsNoMatch => 'የሚመሳሰል ዕቃ የለም።';

  @override
  String get productsShowArchived => 'የተቀመጡ';

  @override
  String get categoryAll => 'ሁሉም';

  @override
  String get addProductAction => 'ዕቃ ጨምር';

  @override
  String get newProductTitle => 'አዲስ ዕቃ';

  @override
  String get editProductTitle => 'ዕቃ';

  @override
  String get productNameLabel => 'ስም';

  @override
  String get productCategoryLabel => 'ምድብ';

  @override
  String get productNoCategory => 'ምድብ የለም';

  @override
  String get productCodeLabel => 'ኮድ (አማራጭ)';

  @override
  String get productCodeInvalid => 'እስከ 20 ፊደላት፣ ቁጥሮች ወይም ሰረዞች።';

  @override
  String get productCodeInUse => 'ሌላ ዕቃ ይህን ኮድ ይጠቀማል።';

  @override
  String get productTaxExempt => 'ከግብር ነፃ';

  @override
  String productSameName(String name) {
    return '$name የተባለ ዕቃ አስቀድሞ አለ።';
  }

  @override
  String get saveAnywayAction => 'ቢሆንም አስቀምጥ';

  @override
  String get saveAndAddAction => 'አስቀምጥና ሌላ ጨምር';

  @override
  String get archiveAction => 'አስቀምጥ (አትሽጥ)';

  @override
  String get restoreAction => 'መልስ';

  @override
  String get archivedLabel => 'ተቀምጧል';

  @override
  String get unitsLabel => 'መለኪያዎች';

  @override
  String get baseUnitLabel => 'መሠረታዊ መለኪያ';

  @override
  String get baseUnitHelper => 'ክምችት በዚህ መለኪያ ይቆጠራል። በኋላ መቀየር አይቻልም።';

  @override
  String get addUnitAction => 'መለኪያ ጨምር';

  @override
  String get unitOther => 'ሌላ';

  @override
  String get unitNameLabel => 'የመለኪያ ስም';

  @override
  String unitFactorLabel(String base) {
    return 'በአንዱ ውስጥ ስንት $base?';
  }

  @override
  String get unitFactorInvalid => 'ከ0 በላይ ቁጥር ያስገቡ፣ እስከ 3 አስርዮሽ።';

  @override
  String unitEquation(String unit, String factor, String base) {
    return '1 $unit = $factor $base';
  }

  @override
  String get unitDuplicate => 'ይህ ዕቃ ይህ መለኪያ አለው።';

  @override
  String get unitPiece => 'ፍሬ';

  @override
  String get unitBottle => 'ጠርሙስ';

  @override
  String get unitPacket => 'ፓኬት';

  @override
  String get unitCarton => 'ካርቶን';

  @override
  String get unitSack => 'ኩንታል';

  @override
  String get unitKg => 'ኪሎ';

  @override
  String get unitGram => 'ግራም';

  @override
  String get unitLitre => 'ሊትር';

  @override
  String get unitMetre => 'ሜትር';

  @override
  String get unitDozen => 'ደርዘን';

  @override
  String get unitBundle => 'እስር';

  @override
  String get pricesTitle => 'ዋጋዎች';

  @override
  String get priceInvalid => 'መጠን ያስገቡ፣ እስከ 2 አስርዮሽ።';

  @override
  String get priceNone => 'ዋጋ የለም';

  @override
  String priceTaxIncluded(String tax) {
    return '$tax ጨምሮ';
  }

  @override
  String priceTaxAdded(String tax) {
    return '+ $tax';
  }

  @override
  String get levelRetail => 'ችርቻሮ';

  @override
  String get levelWholesale => 'ጅምላ';

  @override
  String get pricesAllLocations => 'ሁሉም ቦታዎች';

  @override
  String get pricesLocationHelper =>
      'አንድ ቦታ የራሱ ዋጋ ከሌለው የሁሉም ቦታዎች ዋጋ ይሠራል (በግራጫ)።';

  @override
  String priceDialogTitle(String product, String unit, String level) {
    return '$product · $unit · $level';
  }

  @override
  String get clearPriceAction => 'አጽዳ';

  @override
  String get categoriesTitle => 'ምድቦች';

  @override
  String get addCategoryAction => 'ምድብ ጨምር';

  @override
  String get categoryNameLabel => 'የምድብ ስም';

  @override
  String get priceLevelsTitle => 'የዋጋ ደረጃዎች';

  @override
  String get addPriceLevelAction => 'የዋጋ ደረጃ ጨምር';

  @override
  String get priceLevelNameLabel => 'የዋጋ ደረጃ ስም';

  @override
  String priceLevelLimit(int max) {
    return 'ቢበዛ $max የዋጋ ደረጃዎች መጠቀም ይቻላል።';
  }

  @override
  String get errorLastPriceLevel => 'ንግድ ቢያንስ አንድ የዋጋ ደረጃ ይኖረዋል።';

  @override
  String get errorUnitRules =>
      'እነዚህ መለኪያዎች ደንብ ይጥሳሉ። መሠረታዊ መለኪያውን እና ምንም መለኪያ ሁለት ጊዜ አለመኖሩን ያረጋግጡ።';

  @override
  String get pricesTaxTitle => 'ዋጋዎችና ግብር';

  @override
  String get pricesPerLocationLabel => 'ዋጋዎች በቦታ ይለያያሉ';

  @override
  String get pricesPerLocationHelper =>
      'እያንዳንዱ ሱቅ ወይም መጋዘን የራሱ ዋጋ ሊኖረው ይችላል። ከሌለው የሁሉም ቦታዎች ዋጋ ይሠራል።';

  @override
  String get taxLabel => 'የሽያጭ ግብር';

  @override
  String get taxOff => 'ግብር የለም';

  @override
  String get taxNameLabel => 'የግብሩ ስም፣ በደረሰኝ ላይ እንደሚታየው';

  @override
  String get taxRateLabel => 'መጠን (%)';

  @override
  String get taxRateInvalid => 'ከ0 እስከ 100 መጠን ያስገቡ፣ እስከ 2 አስርዮሽ።';

  @override
  String get taxIncludedLabel => 'ዋጋዎች ግብሩን ያካትታሉ';

  @override
  String get taxIncludedHelper => 'ጠፍቶ ከሆነ፦ ግብሩ በሽያጭ ጊዜ ይጨመራል።';

  @override
  String taxSummary(String name, String rate) {
    return '$name $rate%';
  }

  @override
  String syncAddProduct(String name) {
    return 'ዕቃ $name መጨመር';
  }

  @override
  String syncChangeProduct(String name) {
    return 'ዕቃ $name መቀየር';
  }

  @override
  String syncSetPrice(String name) {
    return 'የ$name ዋጋ';
  }

  @override
  String syncAddCategory(String name) {
    return 'ምድብ $name መጨመር';
  }

  @override
  String syncChangeCategory(String name) {
    return 'ምድብ $name መቀየር';
  }

  @override
  String syncAddPriceLevel(String name) {
    return 'የዋጋ ደረጃ $name መጨመር';
  }

  @override
  String syncChangePriceLevel(String name) {
    return 'የዋጋ ደረጃ $name መቀየር';
  }

  @override
  String syncPriceConflictNotice(String product, String unit, String level) {
    return 'የ$product ($unit፣ $level) ዋጋ በሌላ ስልክ ተቀይሯል። የእርስዎ ለውጥ አልተቀመጠም።';
  }

  @override
  String get permProductsManage => 'ዕቃዎችን ማስተዳደር';

  @override
  String get passwordLabel => 'የይለፍ ቃል';

  @override
  String get passwordShow => 'የይለፍ ቃሉን አሳይ';

  @override
  String get passwordHide => 'የይለፍ ቃሉን ደብቅ';

  @override
  String get signInAction => 'ግባ';

  @override
  String get forgotPasswordAction => 'የይለፍ ቃል ረሱ?';

  @override
  String get noAccountYet => 'Vexonን አዲስ ነዎት?';

  @override
  String get createAccountAction => 'መለያ ይፍጠሩ';

  @override
  String get createAccountPrompt => 'ኢሜይልዎን ያስገቡ';

  @override
  String get createAccountHint => 'name@example.com';

  @override
  String get createAccountExplain =>
      'የእርስዎ መሆኑን ለማረጋገጥ ባለ 6 አሃዝ ኮድ እንልካለን። ከተጋበዙ፣ ግብዣው የመጣበትን ኢሜይል ይጠቀሙ።';

  @override
  String get forgotPasswordTitle => 'የይለፍ ቃል መርሳት';

  @override
  String get forgotPasswordExplain =>
      'ባለ 6 አሃዝ ኮድ ወደ መለያው ኢሜይል እንልካለን። ከዚያ አዲስ የይለፍ ቃል ይመርጣሉ።';

  @override
  String get newPasswordLabel => 'አዲስ የይለፍ ቃል';

  @override
  String get confirmPasswordLabel => 'የይለፍ ቃሉን እንደገና ይጻፉ';

  @override
  String get passwordHelper => 'ቢያንስ 6 ፊደላት።';

  @override
  String get currentPasswordLabel => 'የአሁኑ የይለፍ ቃል';

  @override
  String get setPasswordTitle => 'የይለፍ ቃል ይምረጡ';

  @override
  String get setPasswordExplain =>
      'በኢሜይልዎ ወይም በስልክ ቁጥርዎ እና በዚህ የይለፍ ቃል ይገባሉ። ኮድ አያስፈልግም።';

  @override
  String get changePasswordAction => 'የይለፍ ቃል ቀይር';

  @override
  String get passwordChanged => 'የይለፍ ቃሉ ተቀይሯል።';

  @override
  String get errorPasswordTooShort => 'ቢያንስ 6 ፊደላት ይጠቀሙ።';

  @override
  String get errorPasswordTooLong => 'ከ128 ፊደላት አይብለጥ።';

  @override
  String get errorPasswordTooCommon => 'ይህ የይለፍ ቃል በቀላሉ ይገመታል።';

  @override
  String get errorPasswordsDiffer => 'የይለፍ ቃሎቹ አይመሳሰሉም።';

  @override
  String get errorInvalidCredentials => 'ኢሜይሉ፣ ስልኩ ወይም የይለፍ ቃሉ ትክክል አይደለም።';

  @override
  String get errorCurrentPasswordWrong => 'የአሁኑ የይለፍ ቃል ትክክል አይደለም።';

  @override
  String errorTooManyPasswordTries(int minutes) {
    return 'ብዙ ሙከራዎች ተደርገዋል። ከ$minutes ደቂቃ በኋላ ይሞክሩ፣ ወይም «የይለፍ ቃል ረሱ?» ይጠቀሙ።';
  }

  @override
  String get errorPasswordTokenInvalid =>
      'ይህ ደረጃ ጊዜው አልፏል። እንደገና ይጀምሩ፤ አዲስ ኮድ ይጠይቁ።';

  @override
  String get stockTitle => 'ክምችት';

  @override
  String get stockNoLocation => 'በየትኛውም ቦታ ያለውን ክምችት ማየት አይችሉም። ባለቤቱን ይጠይቁ።';

  @override
  String get stockLocationLabel => 'ቦታ';

  @override
  String get stockFilterAll => 'ሁሉም';

  @override
  String get stockBelowZero => 'ከዜሮ በታች';

  @override
  String get stockLow => 'ዝቅተኛ';

  @override
  String get stockNeverSynced => 'ገና አልተመሳሰለም';

  @override
  String stockUpdatedAt(String when) {
    return 'የዘመነው $when';
  }

  @override
  String get stockJustNow => 'አሁን';

  @override
  String stockMinutesAgo(int count) {
    return 'ከ$count ደቂቃ በፊት';
  }

  @override
  String stockHoursAgo(int count) {
    return 'ከ$count ሰዓት በፊት';
  }

  @override
  String stockDaysAgo(int count) {
    return 'ከ$count ቀን በፊት';
  }

  @override
  String get stockOpeningAction => 'መነሻ ክምችት';

  @override
  String get stockOpeningTitle => 'መነሻ ክምችት';

  @override
  String get stockOpeningHint => 'እዚህ ገና ክምችት የሌላቸው ዕቃዎች። አሁን ያለዎትን ያስገቡ።';

  @override
  String get stockOpeningNone => 'ሁሉም ዕቃዎች እዚህ ክምችት አላቸው። ለመቀየር ማስተካከያን ይጠቀሙ።';

  @override
  String get stockOpeningNothing => 'ቢያንስ ለአንድ ዕቃ መጠን ያስገቡ።';

  @override
  String stockOpeningSaved(int count) {
    return 'ለ$count ዕቃዎች መነሻ ክምችት ተቀምጧል';
  }

  @override
  String get stockOpeningExists => 'ይህ ዕቃ እዚህ መነሻ ክምችት አለው። ማስተካከያን ይጠቀሙ።';

  @override
  String get stockProductArchived => 'ይህ ዕቃ ተቀምጧል፤ መነሻ ክምችት ሊኖረው አይችልም።';

  @override
  String get stockAdjustAction => 'አስተካክል';

  @override
  String get stockAdjustTitle => 'ክምችት አስተካክል';

  @override
  String get stockOnHand => 'ያለ ክምችት';

  @override
  String stockOnHandNow(String quantity) {
    return 'አሁን ያለ: $quantity';
  }

  @override
  String stockLowLevel(String quantity) {
    return 'ዝቅተኛ ደረጃ: $quantity';
  }

  @override
  String get stockIn => 'ገቢ';

  @override
  String get stockOut => 'ወጪ';

  @override
  String get stockQuantityLabel => 'መጠን';

  @override
  String get stockCountedLabel => 'የተቆጠረ';

  @override
  String get stockQuantityRequired => 'መጠን ያስገቡ።';

  @override
  String get stockQuantityInvalid => 'ቁጥር ያስገቡ፤ እስከ 3 የአስርዮሽ ቦታ።';

  @override
  String get stockQuantityPrecision =>
      'ለዚህ መለኪያ በጣም ትንሽ ነው፤ ትልቅ መጠን ወይም መሠረታዊ መለኪያ ይጠቀሙ።';

  @override
  String get stockReasonLabel => 'ምክንያት';

  @override
  String get stockReasonRequired => 'ምክንያት ይምረጡ።';

  @override
  String get stockNoteLabel => 'ማስታወሻ (አማራጭ)';

  @override
  String get stockNoteRequired => 'ለ«ሌላ» ማስታወሻ ይጨምሩ።';

  @override
  String stockCostLabel(String unit) {
    return 'ዋጋ በ$unit (አማራጭ)';
  }

  @override
  String get stockCostShort => 'ዋጋ';

  @override
  String get stockCostInvalid => 'መጠን በብር ያስገቡ።';

  @override
  String get reasonDamaged => 'የተበላሸ';

  @override
  String get reasonExpired => 'ጊዜው ያለፈበት';

  @override
  String get reasonLost => 'የጠፋ ወይም የተሰረቀ';

  @override
  String get reasonOwnUse => 'ለራስ ጥቅም';

  @override
  String get reasonCorrection => 'እርማት';

  @override
  String get reasonFound => 'የተገኘ';

  @override
  String get reasonOther => 'ሌላ';

  @override
  String get stockKindOpening => 'መነሻ ክምችት';

  @override
  String get stockKindAdjustment => 'ማስተካከያ';

  @override
  String get stockKindCount => 'ቆጠራ';

  @override
  String get stockHistoryTitle => 'ታሪክ';

  @override
  String get stockHistoryMore => 'የቆዩትን አሳይ';

  @override
  String get stockHistoryEmpty => 'እስካሁን እንቅስቃሴ የለም።';

  @override
  String get stockHistoryOffline => 'ሙሉ ታሪኩን ለማየት ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String get stockWaiting => 'ለመላክ በመጠባበቅ ላይ';

  @override
  String stockBalanceAfter(String quantity) {
    return 'የቀረው: $quantity';
  }

  @override
  String get stockCountAction => 'ቁጠር';

  @override
  String get stockCountTitle => 'የክምችት ቆጠራ';

  @override
  String get stockCountHint => 'የቆጠሩትን ያስገቡ። የሚጠበቀው መጠን ሲጨርሱ ይታያል።';

  @override
  String stockCountFinish(int count) {
    return 'ጨርስ ($count)';
  }

  @override
  String get stockCountNothing => 'ቢያንስ አንድ ዕቃ ይቁጠሩ።';

  @override
  String stockCountSummary(int counted, int differing) {
    return '$counted ተቆጥረዋል፣ $differing ይለያሉ';
  }

  @override
  String stockCountLine(String counted, String expected) {
    return 'የተቆጠረ $counted · የሚጠበቀው $expected';
  }

  @override
  String get stockCountSame => 'እኩል';

  @override
  String stockCountMore(String quantity) {
    return '+$quantity ብልጫ';
  }

  @override
  String stockCountLess(String quantity) {
    return '−$quantity ጉድለት';
  }

  @override
  String get stockCountBack => 'ተመለስ';

  @override
  String get stockCountRecord => 'ቆጠራውን መዝግብ';

  @override
  String get stockCountSaved => 'ቆጠራው ተመዝግቧል።';

  @override
  String stockCountStale(int minutes) {
    return 'ይህ ስልክ ለመጨረሻ ጊዜ የተመሳሰለው ከ$minutes ደቂቃ በፊት ነው። የሌሎች ስልኮች ሽያጭ ላይካተት ይችላል። መጀመሪያ ይመሳሰል?';
  }

  @override
  String get stockCountNeverSynced =>
      'ይህ ስልክ ገና ክምችት አላመሳሰለም። የሌሎች ስልኮች ሽያጭ ላይካተት ይችላል። መጀመሪያ ይመሳሰል?';

  @override
  String get stockCountAnyway => 'ቢሆንም ቁጠር';

  @override
  String homeStockNegative(int count) {
    return '$count ዕቃዎች ከዜሮ በታች';
  }

  @override
  String homeStockLow(int count) {
    return '$count ዕቃዎች ዝቅተኛ';
  }

  @override
  String productLowStockLabel(String unit) {
    return 'ዝቅተኛ የክምችት ደረጃ ($unit፣ አማራጭ)';
  }

  @override
  String get productLowStockHint => 'በዚህ ወይም ከዚህ በታች ሲሆን በሁሉም ቦታ ዝቅተኛ ይባላል።';

  @override
  String get productLowStockInvalid => 'ቁጥር ያስገቡ፤ እስከ 3 የአስርዮሽ ቦታ።';

  @override
  String syncStockOpening(String name) {
    return 'የ$name መነሻ ክምችት';
  }

  @override
  String syncStockAdjust(String name) {
    return 'የ$name ክምችት ማስተካከያ';
  }

  @override
  String syncStockCount(int count) {
    return 'የ$count ዕቃዎች ቆጠራ';
  }

  @override
  String get permSalesReturn => 'የተመለሰ ዕቃ መቀበል';

  @override
  String syncSale(String number) {
    return 'ሽያጭ $number';
  }

  @override
  String syncSaleReturn(String number) {
    return 'ተመላሽ $number';
  }

  @override
  String get stockKindSale => 'ሽያጭ';

  @override
  String get stockKindReturn => 'ተመላሽ';

  @override
  String get searchClear => 'ፍለጋውን አጽዳ';

  @override
  String get sellNoLocation => 'በየትኛውም ቦታ መሸጥ አይችሉም። ባለቤቱን ይጠይቁ።';

  @override
  String sellNoCode(String location) {
    return '$location ገና ኮድ የለውም። አንድ ጊዜ ከኢንተርኔት ጋር ይገናኙ፣ ከዚያ ይሽጡ።';
  }

  @override
  String get sellPriceLevelLabel => 'የዋጋ ደረጃ';

  @override
  String sellInCart(String quantity) {
    return '$quantity ተመርጧል';
  }

  @override
  String get cartTitle => 'የተመረጡ ዕቃዎች';

  @override
  String cartItems(int count) {
    return '$count ዕቃ';
  }

  @override
  String get cartEmpty => 'እስካሁን የተመረጠ ዕቃ የለም።';

  @override
  String get cartClearAction => 'ሁሉንም አስወግድ';

  @override
  String get cartClearConfirm => 'የተመረጡት ዕቃዎች በሙሉ ይወገዱ?';

  @override
  String cartStockLeft(String quantity) {
    return 'እዚህ የቀረው $quantity';
  }

  @override
  String get cartStockNone => 'እዚህ አልቋል';

  @override
  String cartPriceChanged(String before, String price, String product) {
    return 'የ$product ዋጋ አሁን $price ነው (ቀድሞ $before)';
  }

  @override
  String cartPriceKeep(String before) {
    return '$before ይቆይ';
  }

  @override
  String get cartPriceSeen => 'እሺ';

  @override
  String get cartMore => 'አንድ ጨምር';

  @override
  String get cartLess => 'አንድ ቀንስ';

  @override
  String get cartRemove => 'አስወግድ';

  @override
  String get discountAction => 'ቅናሽ';

  @override
  String get discountAmount => 'መጠን';

  @override
  String get discountPercent => 'በመቶ';

  @override
  String get discountRemove => 'ቅናሹን አስወግድ';

  @override
  String get discountTooLarge => 'ቅናሹ ከድምሩ ይበልጣል።';

  @override
  String get discountNotAllowed =>
      'ዋጋ መቀየር ወይም ቅናሽ መስጠት አይችሉም። ያስወግዷቸው ወይም ሥራ አስኪያጁን ይጠይቁ።';

  @override
  String get reasonOptional => 'ምክንያት (አማራጭ)';

  @override
  String get priceEnter => 'ዋጋ ያስገቡ';

  @override
  String priceForOne(String unit) {
    return 'የ1 $unit ዋጋ';
  }

  @override
  String priceUseSet(String price) {
    return 'የተቀመጠውን ዋጋ ተጠቀም ($price)';
  }

  @override
  String get amountTooLarge => 'መጠኑ በጣም ትልቅ ነው።';

  @override
  String get saleSubtotal => 'ንዑስ ድምር';

  @override
  String get saleTotal => 'ድምር';

  @override
  String get payAction => 'ክፍያ';

  @override
  String get payDue => 'የሚከፈለው';

  @override
  String get payCash => 'ጥሬ ገንዘብ';

  @override
  String get payTelebirr => 'ቴሌብር';

  @override
  String get payCbeBirr => 'ሲቢኢ ብር';

  @override
  String get payBank => 'የባንክ ዝውውር';

  @override
  String get payOther => 'ሌላ';

  @override
  String get payGiven => 'ደንበኛው የሰጡት';

  @override
  String get payChange => 'መልስ';

  @override
  String get payReference => 'የማጣቀሻ ቁጥር (አማራጭ)';

  @override
  String get payAdd => 'ክፍያ ጨምር';

  @override
  String get payRemove => 'ክፍያውን አስወግድ';

  @override
  String payStillDue(String amount) {
    return 'ገና የሚከፈል፦ $amount';
  }

  @override
  String payTooMuch(String amount) {
    return '$amount ትርፍ';
  }

  @override
  String get payComplete => 'ጨርስ';

  @override
  String get saleNotSaved => 'ሽያጩ አልተቀመጠም። እንደገና ይሞክሩ።';

  @override
  String get saleDone => 'ሽያጩ ተመዝግቧል';

  @override
  String get newSaleAction => 'አዲስ ሽያጭ';

  @override
  String get receiptNotFiscal => 'ይህ የግብር (ፊስካል) ደረሰኝ አይደለም።';

  @override
  String get shareAction => 'አጋራ';

  @override
  String get shareImage => 'በምስል';

  @override
  String get shareText => 'በጽሑፍ';

  @override
  String get shareFailed => 'ደረሰኙን ማጋራት አልተቻለም።';

  @override
  String priceSetIs(String price) {
    return 'የተቀመጠው ዋጋ፦ $price';
  }

  @override
  String get homeSales => 'የተሸጡ';

  @override
  String get salesSearchHint => 'በቁጥር ይፈልጉ';

  @override
  String get salesAllDays => 'ሁሉም ቀናት';

  @override
  String get salesToday => 'ዛሬ';

  @override
  String get salesChooseDay => 'ቀን ይምረጡ';

  @override
  String get salesNone => 'እዚህ ሽያጭ የለም።';

  @override
  String get salesOffline =>
      'እነዚህ የዚህ ስልክ ሽያጮች ናቸው። ሌሎቹን ለማየት ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String get salesMore => 'የቆዩትን አሳይ';

  @override
  String get saleWaiting => 'ለመላክ በመጠባበቅ ላይ';

  @override
  String get saleHeld => 'የባለቤቱን ውሳኔ በመጠባበቅ ላይ';

  @override
  String saleReturned(String amount) {
    return '$amount ተመልሷል';
  }

  @override
  String get saleNotHere => 'ይህን ሽያጭ ለማግኘት ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String get returnsTitle => 'ተመላሾች';

  @override
  String get returnAction => 'መልስ ተቀበል';

  @override
  String get returnAll => 'ሁሉንም መልስ';

  @override
  String returnLeft(String quantity) {
    return '$quantity መመለስ ይቻላል';
  }

  @override
  String get returnNoneLeft => 'ሁሉም ተመልሷል';

  @override
  String returnTooMuch(String quantity) {
    return 'ከዚህ መመለስ የሚቻለው $quantity ብቻ ነው።';
  }

  @override
  String get returnRestock => 'ወደ ክምችት ይመለስ';

  @override
  String get returnNotRestocked => 'ወደ ክምችት አልተመለሰም';

  @override
  String get returnReason => 'ምክንያት';

  @override
  String get returnReasonRequired => 'ለምን እንደተመለሰ ይጻፉ።';

  @override
  String get returnNothing => 'የሚመለሰውን ይምረጡ።';

  @override
  String get returnGiveBack => 'የሚመለስ ገንዘብ';

  @override
  String get returnSaved => 'ተመላሹ ተመዝግቧል።';

  @override
  String get returnNotSaved => 'ተመላሹ አልተቀመጠም። እንደገና ይሞክሩ።';

  @override
  String homeReview(int count) {
    return 'የሚገመግሙት $count መዝገብ አለ';
  }

  @override
  String get reviewTitle => 'የሚገመገሙ';

  @override
  String get reviewNone => 'የሚገመገም ነገር የለም።';

  @override
  String get reviewOffline => 'እነዚህን ለመገምገም ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String reviewMore(int shown, int total) {
    return 'ከ$total የመጀመሪያዎቹ $shown። ሌሎቹ እነዚህ ሲገመገሙ ይታያሉ።';
  }

  @override
  String reviewDeactivated(String person) {
    return 'ይህ ሲደርስ $person ንግዱን የመጠቀም ፈቃድ አልነበራቸውም።';
  }

  @override
  String reviewNoPermission(String person) {
    return 'ይህ ሲደርስ $person ይህን ለማድረግ ፈቃድ አልነበራቸውም።';
  }

  @override
  String reviewNoDiscount(String person) {
    return 'ይህ ሲደርስ $person ዋጋ ለመቀየር ወይም ቅናሽ ለመስጠት ፈቃድ አልነበራቸውም።';
  }

  @override
  String get reviewExceeds => 'ይህ ከሽያጩ ከቀረው በላይ ይመልሳል።';

  @override
  String get reviewSaleHeld => 'ሽያጩም ግምገማ በመጠባበቅ ላይ ነው።';

  @override
  String get reviewSaleFirst => 'መጀመሪያ ሽያጩን ይገምግሙ፤ ይህ ተመላሽ ከእሱ ጋር ይመዘገባል።';

  @override
  String get reviewOtherReason => 'ይህ እርስዎ እንዲወስኑ ተይዟል።';

  @override
  String reviewPriceChanged(String price, String product, String set) {
    return '$product፦ በ$price ተሽጧል፣ የተቀመጠው ዋጋ $set ነው';
  }

  @override
  String reviewCountLine(String counted, String expected) {
    return 'የተቆጠረ $counted፣ የተጠበቀ $expected';
  }

  @override
  String get reviewAccept => 'ተቀበል';

  @override
  String get reviewDismiss => 'ውድቅ አድርግ';

  @override
  String get reviewAccepted => 'ተቀባይነት አግኝቶ ተመዝግቧል።';

  @override
  String get reviewDismissed => 'ውድቅ ተደርጓል። በመዝገብ ላይ ይቆያል።';

  @override
  String reviewReturnsToo(int count) {
    return '$count ተመላሹም እንዲሁ።';
  }

  @override
  String get reviewAlready => 'ይህ ከዚህ በፊት ተገምግሟል።';

  @override
  String get reviewCantRecord => 'ይህ ከእንግዲህ ሊመዘገብ አይችልም። ውድቅ ማድረግ ይችላሉ።';

  @override
  String get reviewCanDismiss => 'ይህን ውድቅ ማድረግ ይችላሉ።';

  @override
  String get reviewDismissTitle => 'ይህ ውድቅ ይደረግ?';

  @override
  String get reviewDismissMessage => 'አይመዘገብም፤ ይህም ሊቀለበስ አይችልም።';

  @override
  String reviewDismissReturns(int count) {
    return '$count ተመላሹም ውድቅ ይደረጋል።';
  }

  @override
  String get reviewWhyRequired => 'ለምን ውድቅ እንደሚደረግ ይጻፉ።';

  @override
  String get businessDetailsTitle => 'የንግዱ ዝርዝሮች';

  @override
  String get businessDetailsHelp => 'እነዚህ በሚያጋሯቸው ደረሰኞች ላይ ይታያሉ።';

  @override
  String get businessCityLabel => 'ከተማ (አማራጭ)';

  @override
  String get businessAddressLabel => 'አድራሻ (አማራጭ)';

  @override
  String get businessTinField => 'የግብር ከፋይ መለያ ቁጥር፣ TIN (አማራጭ)';

  @override
  String get businessTinLabel => 'TIN';

  @override
  String get businessDetailsSaved => 'ተቀምጧል። አዳዲስ ደረሰኞች ላይ ይታያል።';

  @override
  String get permSalesCredit => 'በዱቤ መሸጥ';

  @override
  String get permCustomersManage => 'ደንበኞችን ማስተዳደር';

  @override
  String get customersOwing => 'ዕዳ ያለባቸው';

  @override
  String get customersTotalOwed => 'ደንበኞች ያለባቸው ዕዳ';

  @override
  String get customersSearchHint => 'ስም ወይም ስልክ ቁጥር';

  @override
  String get customersEmpty => 'እስካሁን ደንበኛ የለም።';

  @override
  String get customersNoneOwe => 'ዕዳ ያለበት ደንበኛ የለም።';

  @override
  String get customersNoMatch => 'ደንበኛ አልተገኘም።';

  @override
  String get customersNotAllowed => 'ደንበኞችን ማየት አይችሉም። ባለቤቱን ይጠይቁ።';

  @override
  String get customerAdd => 'ደንበኛ ጨምር';

  @override
  String get customerEdit => 'ደንበኛን አስተካክል';

  @override
  String get customerNameLabel => 'ስም';

  @override
  String get customerPhoneLabel => 'ስልክ ቁጥር (አማራጭ)';

  @override
  String get customerLimitLabel => 'የዱቤ ጣሪያ (አማራጭ)';

  @override
  String get customerLimitHelp => 'ሊኖርባቸው የሚችለው ከፍተኛ ዕዳ። ዱቤ ላለመስጠት 0።';

  @override
  String customerLimitIs(String amount) {
    return 'የዱቤ ጣሪያ፦ $amount';
  }

  @override
  String customerSameName(String name) {
    return '$name የሚባል ደንበኛ አስቀድሞ አለ።';
  }

  @override
  String customerSamePhone(String name) {
    return 'ይህ ስልክ ቁጥር የ$name ነው።';
  }

  @override
  String customerOpenExisting(String name) {
    return '$nameን ክፈት';
  }

  @override
  String get customerSaveAnyway => 'ቢሆንም አስቀምጥ';

  @override
  String get customerArchive => 'ከዝርዝሩ ደብቅ';

  @override
  String get customerNotSaved => 'ደንበኛው አልተቀመጠም። እንደገና ይሞክሩ።';

  @override
  String customerOwes(String amount) {
    return '$amount ዕዳ አለባቸው';
  }

  @override
  String customerPaidAhead(String amount) {
    return '$amount ቅድሚያ ከፍለዋል';
  }

  @override
  String get customerOwesNothing => 'ዕዳ የለባቸውም';

  @override
  String customerLastPaid(String date) {
    return 'መጨረሻ የከፈሉት $date';
  }

  @override
  String get customerNeverPaid => 'እስካሁን ክፍያ የለም';

  @override
  String get moneyReceived => 'የተቀበሉት ገንዘብ';

  @override
  String customerPaymentNumber(String number) {
    return 'የተቀበሉት ገንዘብ $number';
  }

  @override
  String get customerPaymentCancelled => 'ተሰርዟል';

  @override
  String get collectAmount => 'የተቀበሉት መጠን';

  @override
  String collectSave(String amount) {
    return '$amount መዝግብ';
  }

  @override
  String collectAhead(String extra, String name, String owed) {
    return '$name $owed ዕዳ አለባቸው። ቀሪው $extra በቅድሚያ እንደተከፈለ ይያዛል።';
  }

  @override
  String collectAllAhead(String extra, String name) {
    return '$name ዕዳ የለባቸውም። $extra በቅድሚያ እንደተከፈለ ይያዛል።';
  }

  @override
  String get collectNotSaved => 'ክፍያው አልተቀመጠም። እንደገና ይሞክሩ።';

  @override
  String get collectNoLocation =>
      'በየትኛውም ቦታ የተቀበሉትን ገንዘብ መመዝገብ አይችሉም። ባለቤቱን ይጠይቁ።';

  @override
  String collectNoCode(String location) {
    return '$location ገና ኮድ የለውም። አንድ ጊዜ ከኢንተርኔት ጋር ይገናኙ፣ ከዚያ ገንዘቡን ይመዝግቡ።';
  }

  @override
  String receiptFrom(String name) {
    return 'የከፈሉት፦ $name';
  }

  @override
  String receiptReceivedBy(String name) {
    return 'የተቀበለው፦ $name';
  }

  @override
  String get receiptStillOwes => 'ቀሪ ዕዳ';

  @override
  String get receiptPaidAhead => 'ቅድሚያ የተከፈለ';

  @override
  String get customerHistoryOffline => 'ታሪኩን ለማየት ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String get customerHistoryEmpty => 'እስካሁን የተመዘገበ ነገር የለም።';

  @override
  String get customerEntryOpening => 'የቀድሞ ዕዳ';

  @override
  String get customerEntryWontBePaid => 'የማይከፈል ዕዳ';

  @override
  String get customerEntryMistake => 'ስህተት ታርሟል';

  @override
  String get customerEntryCorrection => 'ዕዳ ታርሟል';

  @override
  String customerEntryCancelled(String number) {
    return 'ክፍያ $number ተሰርዟል';
  }

  @override
  String customerEntryPaid(String amount) {
    return '$amount ተከፍሏል';
  }

  @override
  String syncAddCustomer(String name) {
    return 'ደንበኛ $name መጨመር';
  }

  @override
  String syncChangeCustomer(String name) {
    return 'ደንበኛ $name መቀየር';
  }

  @override
  String get payCustomer => 'ደንበኛ';

  @override
  String get payWalkIn => 'ያልተመዘገበ ደንበኛ';

  @override
  String get payChooseCustomer => 'ደንበኛ ይምረጡ';

  @override
  String get payRemoveCustomer => 'ደንበኛውን አስወግድ';

  @override
  String get payOnCredit => 'በዱቤ';

  @override
  String get payAllCredit => 'ሁሉንም በዱቤ';

  @override
  String payCompleteCredit(String amount) {
    return 'ጨርስ፣ $amount በዱቤ';
  }

  @override
  String payAfter(String owed) {
    return 'ከዚህ በኋላ፦ $owed';
  }

  @override
  String payChooseToOwe(String amount) {
    return '$amount ሳይከፈል ለመተው ደንበኛ ይምረጡ።';
  }

  @override
  String payNoCredit(String amount) {
    return '$amount ገና አልተከፈለም። በዱቤ መሸጥ አይችሉም።';
  }

  @override
  String creditOverLimit(String limit, String name, String owed) {
    return '$name እስከ $limit ድረስ ዕዳ ሊኖርባቸው ይችላል፤ አሁን ያለባቸው $owed ነው።';
  }

  @override
  String get creditAskManager => 'ስራ አስኪያጁን ይጠይቁ።';

  @override
  String get creditSellAnyway => 'ቢሆንም ሽጥ';

  @override
  String get returnOffDebt => 'ከዕዳቸው ላይ ቀንስ';

  @override
  String returnOffDebtMost(String amount) {
    return 'ቢበዛ $amount።';
  }

  @override
  String get returnOffDebtDone => 'ከዕዳ የተቀነሰ';

  @override
  String receiptCustomer(String name) {
    return 'ደንበኛ፦ $name';
  }

  @override
  String saleOnCredit(String amount) {
    return '$amount በዱቤ';
  }

  @override
  String get debtOpeningAction => 'ቀድሞ ዕዳ ነበረባቸው';

  @override
  String get debtOpeningHelp =>
      'ከVexon በፊት በደብተር ላይ የነበረው ዕዳ። አንድ ጊዜ ብቻ ይመዘገባል።';

  @override
  String get debtCorrectAction => 'ዕዳውን ያርሙ';

  @override
  String get debtLess => 'ዕዳቸው ያነሰ ነው';

  @override
  String get debtMore => 'ዕዳቸው የበለጠ ነው';

  @override
  String get debtMistake => 'ስህተት';

  @override
  String get debtNotSaved => 'ይህ አልተቀመጠም። እንደገና ይሞክሩ።';

  @override
  String get customerOpeningExists => 'የቀድሞ ዕዳቸው አስቀድሞ ተመዝግቧል። ይልቁንም ዕዳውን ያርሙ።';

  @override
  String get paymentCancelAction => 'ይህን ክፍያ ይሰርዙ';

  @override
  String paymentCancelMessage(String amount, String name) {
    return '$amount ወደ $name ዕዳ ይመለሳል። ይህን መቀልበስ አይቻልም።';
  }

  @override
  String get paymentCancelWhy => 'ለምን እንደሚሰረዝ ይጻፉ።';

  @override
  String get paymentCancelKeep => 'ይቆይ';

  @override
  String get paymentCancelOffline => 'ይህን ክፍያ ለመሰረዝ ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String get paymentCancelDone => 'ክፍያው ተሰርዟል።';

  @override
  String get paymentCancelAlready => 'ይህ ክፍያ አስቀድሞ ተሰርዟል።';

  @override
  String get statementTitle => 'የሂሳብ መግለጫ';

  @override
  String get statementThisMonth => 'በዚህ ወር';

  @override
  String get statementLastMonth => 'ባለፈው ወር';

  @override
  String get statementAll => 'ሁሉም';

  @override
  String get statementStart => 'በመጀመሪያ';

  @override
  String get statementEnd => 'በመጨረሻ';

  @override
  String statementGivenBack(String amount) {
    return '$amount ተመልሷል';
  }

  @override
  String get statementEmpty => 'በዚህ ጊዜ ውስጥ ምንም የለም።';

  @override
  String get statementOffline => 'መግለጫ ለማዘጋጀት ከኢንተርኔት ጋር ይገናኙ።';

  @override
  String statementMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'በዚህ ስልክ የተሠሩ $count መዝገቦች ገና ስላልተቀበሉ እዚህ የሉም።',
      one: 'በዚህ ስልክ የተሠራ 1 መዝገብ ገና ስላልተቀበለ እዚህ የለም።',
    );
    return '$_temp0';
  }

  @override
  String conflictAsk(String name) {
    return '$name በሌላ ስልክም ተቀይሯል። የትኛው ይቆይ?';
  }

  @override
  String conflictMine(String value) {
    return 'የእርስዎ፦ $value';
  }

  @override
  String conflictTheirs(String value) {
    return 'የሌላው፦ $value';
  }

  @override
  String get conflictNothing => 'የለም';

  @override
  String get conflictKeepMine => 'የእኔ ይቆይ';

  @override
  String get conflictKeepTheirs => 'የሌላው ይቆይ';

  @override
  String get conflictPhone => 'ስልክ ቁጥር';

  @override
  String get conflictNote => 'ማስታወሻ';

  @override
  String get conflictLimit => 'የዱቤ ጣሪያ';

  @override
  String reviewNoCredit(String person) {
    return 'ይህ ሲደርስ $person በዱቤ ለመሸጥ ፈቃድ አልነበራቸውም።';
  }

  @override
  String syncDebtOpening(String name) {
    return 'የ$name የቀድሞ ዕዳ';
  }

  @override
  String syncDebtCorrect(String name) {
    return 'የ$name ዕዳ ማረሚያ';
  }
}
