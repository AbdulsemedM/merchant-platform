// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appTitle => 'Vexon';

  @override
  String get appTagline => 'Waan daldalli kee barbaadu hunda.';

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
  String get homeStock => 'Kuusaa';

  @override
  String get homeMoney => 'Maallaqa';

  @override
  String get homeCustomers => 'Maamiltoota';

  @override
  String get comingSoon => 'Dhiheenyatti ni dhufa';

  @override
  String get todaySales => 'Har\'a bilbila kanaan kan gurgurame';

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
  String get pinDeleteDigit => 'Lakkoofsa dhumaa haqi';

  @override
  String get pinConfirmAction => 'PIN mirkaneessi';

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

  @override
  String get errorVersionConflict =>
      'Namni biraa kana jijjiireera. Duubatti deebi\'ii irra deebi\'ii yaali.';

  @override
  String get errorPermissionDenied => 'Kana gochuuf hayyama hin qabdu.';

  @override
  String get errorLastOwner =>
      'Daldalli tokko yoo xiqqaate abbaa qabeenyaa tokko barbaada.';

  @override
  String get errorMemberExists =>
      'Imeeliin kun duraanuu miseensa ykn affeeramaa dha.';

  @override
  String get errorNotAccepted => 'Namni kun affeerraa ammallee hin fudhanne.';

  @override
  String get errorInvalidEmail => 'Imeelii sirrii galchi.';

  @override
  String get errorNeedsAccess =>
      'Daldala guutuuf ykn yoo xiqqaate bakka tokkoof gahee filadhu.';

  @override
  String get cancelAction => 'Dhiisi';

  @override
  String get locationsTitle => 'Bakkeewwan';

  @override
  String get addLocationAction => 'Bakka dabali';

  @override
  String get newLocationTitle => 'Bakka haaraa';

  @override
  String get editLocationTitle => 'Bakka gulaali';

  @override
  String get locationNameLabel => 'Maqaa';

  @override
  String get locationKindShop => 'Suuqii';

  @override
  String get locationKindWarehouse => 'Kuusaa';

  @override
  String get locationCodeLabel => 'Koodii gabaabaa';

  @override
  String get locationCodeHelperNew =>
      'Qubee ykn lakkoofsa 2 hanga 4, lakkoofsa nagahee keessatti fayyada. Yoo duwwaa dhiifte, nuti ni filanna.';

  @override
  String get locationCodeHelper =>
      'Qubee ykn lakkoofsa 2 hanga 4, lakkoofsa nagahee keessatti fayyada.';

  @override
  String get locationCodeInvalid => 'Qubee ykn lakkoofsa 2 hanga 4 fayyadami.';

  @override
  String locationCodeTaken(String suggestion) {
    return 'Bakki biraa koodii kana fayyadama. $suggestion yaali.';
  }

  @override
  String get locationCanSell => 'Gurgurtaan asitti ni raawwatama';

  @override
  String get locationCanSellShort => 'Ni gurgura';

  @override
  String get locationActive => 'Hojii irra jira';

  @override
  String get locationActiveHelper =>
      'Fayyadamuu dhaabuuf cufi. Seenaan isaa ni olkaa\'ama.';

  @override
  String get locationInactive => 'Hojii irra hin jiru';

  @override
  String get employeesTitle => 'Hojjettoota';

  @override
  String get inviteEmployeeAction => 'Nama affeeri';

  @override
  String get inviteEmployeeTitle => 'Nama affeeri';

  @override
  String get editEmployeeTitle => 'Hojjetaa';

  @override
  String get employeeEmailLabel => 'Imeelii isaanii';

  @override
  String get employeeEmailHelper => 'Fudhachuuf imeelii kanaan seenu.';

  @override
  String get employeeNameLabel => 'Maqaa isaanii';

  @override
  String get sendInvitationAction => 'Affeerraa ergi';

  @override
  String inviteSentTo(String email) {
    return 'Affeerraan gara $email ergameera.';
  }

  @override
  String get accessLabel => 'Maal gochuu danda\'u';

  @override
  String get accessChosenLocations => 'Bakkeewwan filataman';

  @override
  String get accessWholeBusiness => 'Daldala guutuu';

  @override
  String get roleOwner => 'Abbaa qabeenyaa';

  @override
  String get roleManager => 'Hogganaa';

  @override
  String get roleCashier => 'Kaasheerii';

  @override
  String get roleStorekeeper => 'Eegduu kuusaa';

  @override
  String get roleNone => 'Seensa hin qabu';

  @override
  String get permissionsLabel => 'Hayyama nama kanaa jijjiiri';

  @override
  String get permissionsExplain =>
      'Jijjiiramni bakka inni hojjetu hunda irratti hojii irra oola.';

  @override
  String get permissionDefault => 'Akka gahee isaanii';

  @override
  String get permissionAllowed => 'Hayyamameera';

  @override
  String get permissionRemoved => 'Hin hayyamamne';

  @override
  String get permSalesCreate => 'Gurguruu';

  @override
  String get permSalesDiscount => 'Hir\'isa kennuu';

  @override
  String get permPricesChange => 'Gatii jijjiiruu';

  @override
  String get permCostsView => 'Gatii bittaa fi bu\'aa ilaaluu';

  @override
  String get permPaymentsCustomerCollect => 'Maamiltoota irraa sassaabuu';

  @override
  String get permPaymentsSupplierPay => 'Dhiyeessitootaaf kaffaluu';

  @override
  String get permExpensesRecord => 'Baasii galmeessuu';

  @override
  String get permStockView => 'Kuusaa ilaaluu';

  @override
  String get permStockReceive => 'Meeshaa fudhachuu';

  @override
  String get permStockAdjust => 'Baay\'ina kuusaa sirreessuu';

  @override
  String get permStockCount => 'Kuusaa lakkaa\'uu';

  @override
  String get permTransfersApprove => 'Dabarsa meeshaa mirkaneessuu';

  @override
  String get permReportsLocation => 'Gabaasa bakka isaanii';

  @override
  String get permReportsConsolidated => 'Gabaasa daldala guutuu';

  @override
  String get permEmployeesManage => 'Hojjettoota bulchuu';

  @override
  String get permLocationsManage => 'Bakkeewwan bulchuu';

  @override
  String get permDevicesManage => 'Bilbilota bulchuu';

  @override
  String get permDataExport => 'Odeeffannoo baasuu';

  @override
  String get statusInvited => 'Affeerameera, ammallee hin fudhanne';

  @override
  String get statusDeactivated => 'Dhaabbateera';

  @override
  String get deactivateAction => 'Dhaabi';

  @override
  String get reactivateAction => 'Deebisii kaasi';

  @override
  String get cancelInvitationAction => 'Affeerraa haqi';

  @override
  String deactivateConfirm(String name, String business) {
    return '$name seensa $business battaluma kanatti ni dhabu. Seenaan isaanii ni olkaa\'ama.';
  }

  @override
  String cancelInvitationConfirm(String name) {
    return '$name affeerraa kanaan makamuu hin danda\'u.';
  }

  @override
  String get employeeReadOnlySelf =>
      'Seensa kee jijjiiruuf abbaa qabeenyaa gaafadhu.';

  @override
  String get employeeReadOnly =>
      'Seensa nama kanaa kan jijjiiruu danda\'u abbaa qabeenyaa qofa.';

  @override
  String get devicesTitle => 'Bilbilota';

  @override
  String get deviceThisPhone => 'Bilbila kana';

  @override
  String get deviceUnknownModel => 'Bilbila';

  @override
  String deviceLastUsed(String date) {
    return 'Yeroo dhumaaf $date';
  }

  @override
  String deviceRemovedOn(String date) {
    return '$date haqame';
  }

  @override
  String deviceUsedBy(String names) {
    return 'Kan fayyadaman: $names';
  }

  @override
  String get removeDeviceAction => 'Haqi';

  @override
  String removeDeviceTitle(String code) {
    return '$code haqamuu?';
  }

  @override
  String removeDeviceConfirm(String business) {
    return 'Namni bilbila kana irra jiru hundi $business keessaa ni ba\'a. Hojiin ammallee hin ergamne ni bada.';
  }

  @override
  String get changePinAction => 'PIN koo jijjiiri';

  @override
  String get pinCurrentTitle => 'PIN kee isa ammaa galchi';

  @override
  String get pinChanged => 'PIN kee jijjiirameera.';

  @override
  String get biometricUnlockLabel => 'Faana qubaatiin bani';

  @override
  String get biometricUnlockHelper =>
      'Bilbila kana irratti PIN barreessuu irra. PIN kee ammas ni hojjeta.';

  @override
  String get biometricWarningTitle => 'Faana qubaatiin banuu kaasuu?';

  @override
  String get biometricWarning =>
      'Namni faanni quba isaa bilbila kana irratti olkaa\'ame kamiyyuu herrega kee banuu danda\'a. Kana kan kaaftu yoo faanni quba bilbila irra jiru hundi kan kee ta\'e qofa.';

  @override
  String get turnOnAction => 'Kaasi';

  @override
  String get useFingerprintAction => 'Faana quba fayyadami';

  @override
  String biometricReason(String name) {
    return '$name ta\'uu kee mirkaneessi';
  }

  @override
  String get lockAfterLabel => 'Kana booda cufi';

  @override
  String lockAfterMinutes(int count) {
    return 'Daqiiqaa $count osoo hin tuqamin booda';
  }

  @override
  String get syncTitle => 'Walsimsiisuu';

  @override
  String get syncStateSynced => 'Jijjiiramni hundi ergameera';

  @override
  String get syncStateSyncing => 'Ergamaa jira…';

  @override
  String get syncStateOffline =>
      'Interneetii hin qabu. Jijjiiramni yeroo bilbilli interneetii argatu ni ergama.';

  @override
  String syncSignInToSend(int count, String business) {
    return 'Jijjiirama $count ${business}f eegaa jiru erguuf seeni';
  }

  @override
  String syncLastSynced(String time) {
    return 'Yeroo dhumaa kan walsimsiifame $time';
  }

  @override
  String get syncNever => 'Ammallee hin walsimsiifamne';

  @override
  String syncWaiting(int count) {
    return 'Jijjiiramni $count erguuf eegaa jira';
  }

  @override
  String syncAttention(int count) {
    return 'Jijjiiramni $count murtoo keessan barbaada';
  }

  @override
  String get syncWaitingTitle => 'Erguuf kan eegaa jiru';

  @override
  String get syncChooseTitle => 'Isa turu filadhaa';

  @override
  String get syncFailedTitle => 'Kan hin fudhatamne';

  @override
  String get syncNowAction => 'Amma walsimsiisi';

  @override
  String get syncDiscardAction => 'Haqi';

  @override
  String get syncDiscardConfirm =>
      'Jijjiiramni kun haqamuu? Hin ergamu, bilbila kana irrattis ni deebi\'a.';

  @override
  String syncAddLocation(String name) {
    return 'Iddoo $name dabaluu';
  }

  @override
  String syncChangeLocation(String name) {
    return 'Iddoo $name jijjiiruu';
  }

  @override
  String get syncOtherChange => 'Jijjiirama';

  @override
  String syncMadeBy(String person, String time) {
    return '$person · $time';
  }

  @override
  String get syncSomeoneSignedOut => 'Nama ba\'e';

  @override
  String syncConflictNotice(String name) {
    return '$name bilbila biraa irratti jijjiirameera. Jijjiiramni kee hin olkaa\'amne.';
  }

  @override
  String get unsentWarningTitle => 'Jijjiirama hin ergamne';

  @override
  String unsentWarning(int count, String business) {
    return 'Jijjiiramni $count bilbila kana irratti godhame ammallee hin ergamne. Yoo itti fufte, yeroo namni $business keessaa seenu ni ergama.';
  }

  @override
  String switcherUnsent(int count) {
    return '$count hin ergamne';
  }

  @override
  String get errorAccessRemoved =>
      'Namni kun daldala kana keessatti hayyama hin qabu.';

  @override
  String get errorActorNotOnDevice =>
      'Namni jijjiirama kana godhe bilbila kana irratti hin seenne.';

  @override
  String get settingsSync => 'Walsimsiisuu';

  @override
  String get locationCodeInUse => 'Iddoon biraa koodii kana fayyadama.';

  @override
  String get homeProducts => 'Meeshaalee';

  @override
  String get productsTitle => 'Meeshaalee';

  @override
  String get productsSearchHint => 'Maqaa ykn koodiin barbaadi';

  @override
  String get productsEmpty => 'Ammaaf meeshaan hin jiru.';

  @override
  String get productsNoMatch => 'Meeshaan wal fakkaatu hin jiru.';

  @override
  String get productsShowArchived => 'Kan kaa\'aman';

  @override
  String get categoryAll => 'Hunda';

  @override
  String get addProductAction => 'Meeshaa dabali';

  @override
  String get newProductTitle => 'Meeshaa haaraa';

  @override
  String get editProductTitle => 'Meeshaa';

  @override
  String get productNameLabel => 'Maqaa';

  @override
  String get productCategoryLabel => 'Ramaddii';

  @override
  String get productNoCategory => 'Ramaddii malee';

  @override
  String get productCodeLabel => 'Koodii (filannoo)';

  @override
  String get productCodeInvalid => 'Hanga qubee, lakkoofsa ykn sarara 20.';

  @override
  String get productCodeInUse => 'Meeshaan biraa koodii kana fayyadama.';

  @override
  String get productTaxExempt => 'Gibira irraa bilisa';

  @override
  String productSameName(String name) {
    return 'Meeshaan $name jedhamu duraan jira.';
  }

  @override
  String get saveAnywayAction => 'Haa ta\'u malee olkaa\'i';

  @override
  String get saveAndAddAction => 'Olkaa\'iitii kan biraa dabali';

  @override
  String get archiveAction => 'Kaa\'i (hin gurguramu)';

  @override
  String get restoreAction => 'Deebisi';

  @override
  String get archivedLabel => 'Kaa\'ameera';

  @override
  String get unitsLabel => 'Safartuuwwan';

  @override
  String get baseUnitLabel => 'Safartuu bu\'uuraa';

  @override
  String get baseUnitHelper =>
      'Kuusaan safartuu kanaan lakkaa\'ama. Booda jijjiiramuu hin danda\'u.';

  @override
  String get addUnitAction => 'Safartuu dabali';

  @override
  String get unitOther => 'Kan biraa';

  @override
  String get unitNameLabel => 'Maqaa safartuu';

  @override
  String unitFactorLabel(String base) {
    return '$base meeqatu tokko keessa jira?';
  }

  @override
  String get unitFactorInvalid => 'Lakkoofsa 0 ol galchi, hanga desimaala 3.';

  @override
  String unitEquation(String unit, String factor, String base) {
    return '$unit 1 = $base $factor';
  }

  @override
  String get unitDuplicate => 'Meeshaan kun safartuu kana qaba.';

  @override
  String get unitPiece => 'firii';

  @override
  String get unitBottle => 'qaruuraa';

  @override
  String get unitPacket => 'paakeetii';

  @override
  String get unitCarton => 'kartoonii';

  @override
  String get unitSack => 'kuntaala';

  @override
  String get unitKg => 'kiiloo';

  @override
  String get unitGram => 'giraamii';

  @override
  String get unitLitre => 'liitira';

  @override
  String get unitMetre => 'meetira';

  @override
  String get unitDozen => 'darzana';

  @override
  String get unitBundle => 'hidhaa';

  @override
  String get pricesTitle => 'Gatiiwwan';

  @override
  String get priceInvalid => 'Hamma galchi, hanga desimaala 2.';

  @override
  String get priceNone => 'Gatii hin qabu';

  @override
  String priceTaxIncluded(String tax) {
    return '$tax dabalatee';
  }

  @override
  String priceTaxAdded(String tax) {
    return '+ $tax';
  }

  @override
  String get levelRetail => 'Daldala xiqqaa';

  @override
  String get levelWholesale => 'Daldala guddaa';

  @override
  String get pricesAllLocations => 'Bakkeewwan hunda';

  @override
  String get pricesLocationHelper =>
      'Bakki gatii mataa isaa hin qabne, gatiin bakkeewwan hundaa hojjeta (halluu daalachaan).';

  @override
  String priceDialogTitle(String product, String unit, String level) {
    return '$product · $unit · $level';
  }

  @override
  String get clearPriceAction => 'Haqi';

  @override
  String get categoriesTitle => 'Ramaddiiwwan';

  @override
  String get addCategoryAction => 'Ramaddii dabali';

  @override
  String get categoryNameLabel => 'Maqaa ramaddii';

  @override
  String get priceLevelsTitle => 'Sadarkaalee gatii';

  @override
  String get addPriceLevelAction => 'Sadarkaa gatii dabali';

  @override
  String get priceLevelNameLabel => 'Maqaa sadarkaa gatii';

  @override
  String priceLevelLimit(int max) {
    return 'Sadarkaalee gatii $max qofatu hojii irra ooluu danda\'a.';
  }

  @override
  String get errorLastPriceLevel =>
      'Daldalli yoo xiqqaate sadarkaa gatii tokko qabaachuu qaba.';

  @override
  String get errorUnitRules =>
      'Safartuuwwan kun seera cabsu. Safartuu bu\'uuraa fi safartuun lama akka hin jirre mirkaneessi.';

  @override
  String get pricesTaxTitle => 'Gatiiwwanii fi gibira';

  @override
  String get pricesPerLocationLabel => 'Gatiin bakkaan adda adda';

  @override
  String get pricesPerLocationHelper =>
      'Suuqni ykn kuusaan hundi gatii mataa isaa qabaachuu danda\'a. Yoo hin qabne, gatiin bakkeewwan hundaa hojjeta.';

  @override
  String get taxLabel => 'Gibira gurgurtaa';

  @override
  String get taxOff => 'Gibirri hin jiru';

  @override
  String get taxNameLabel => 'Maqaa gibiraa, akka nagahee irratti';

  @override
  String get taxRateLabel => 'Safara (%)';

  @override
  String get taxRateInvalid => 'Safara 0 hanga 100 galchi, hanga desimaala 2.';

  @override
  String get taxIncludedLabel => 'Gatiiwwan gibira of keessaa qabu';

  @override
  String get taxIncludedHelper =>
      'Yoo dhaame: gibirri yeroo gurgurtaa ni dabalama.';

  @override
  String taxSummary(String name, String rate) {
    return '$name $rate%';
  }

  @override
  String syncAddProduct(String name) {
    return 'Meeshaa $name dabaluu';
  }

  @override
  String syncChangeProduct(String name) {
    return 'Meeshaa $name jijjiiruu';
  }

  @override
  String syncSetPrice(String name) {
    return 'Gatii $name';
  }

  @override
  String syncAddCategory(String name) {
    return 'Ramaddii $name dabaluu';
  }

  @override
  String syncChangeCategory(String name) {
    return 'Ramaddii $name jijjiiruu';
  }

  @override
  String syncAddPriceLevel(String name) {
    return 'Sadarkaa gatii $name dabaluu';
  }

  @override
  String syncChangePriceLevel(String name) {
    return 'Sadarkaa gatii $name jijjiiruu';
  }

  @override
  String syncPriceConflictNotice(String product, String unit, String level) {
    return 'Gatiin $product ($unit, $level) bilbila biraa irratti jijjiirameera. Jijjiiramni kee hin olkaa\'amne.';
  }

  @override
  String get permProductsManage => 'Meeshaalee bulchuu';

  @override
  String get passwordLabel => 'Jecha icciitii';

  @override
  String get passwordShow => 'Jecha icciitii agarsiisi';

  @override
  String get passwordHide => 'Jecha icciitii dhoksi';

  @override
  String get signInAction => 'Seeni';

  @override
  String get forgotPasswordAction => 'Jecha icciitii irraanfattee?';

  @override
  String get noAccountYet => 'Vexon irratti haaraa dha?';

  @override
  String get createAccountAction => 'Herrega uumi';

  @override
  String get createAccountPrompt => 'Imeelii kee galchi';

  @override
  String get createAccountHint => 'name@example.com';

  @override
  String get createAccountExplain =>
      'Kan kee ta\'uu isaa mirkaneessuuf koodii lakkoofsa 6 qabu itti ergina. Yoo affeeramte, imeelii affeerraan itti dhufe fayyadami.';

  @override
  String get forgotPasswordTitle => 'Jecha icciitii irraanfachuu';

  @override
  String get forgotPasswordExplain =>
      'Koodii lakkoofsa 6 qabu imeelii herregichaatti ergina. Achiis jecha icciitii haaraa filatta.';

  @override
  String get newPasswordLabel => 'Jecha icciitii haaraa';

  @override
  String get confirmPasswordLabel => 'Jecha icciitii irra deebi\'ii barreessi';

  @override
  String get passwordHelper => 'Yoo xiqqaate qubee 6.';

  @override
  String get currentPasswordLabel => 'Jecha icciitii ammaa';

  @override
  String get setPasswordTitle => 'Jecha icciitii filadhu';

  @override
  String get setPasswordExplain =>
      'Imeelii ykn lakkoofsa bilbilaa keetii fi jecha icciitii kanaan seenta. Koodiin hin barbaachisu.';

  @override
  String get changePasswordAction => 'Jecha icciitii jijjiiri';

  @override
  String get passwordChanged => 'Jechi icciitii jijjiirameera.';

  @override
  String get errorPasswordTooShort => 'Yoo xiqqaate qubee 6 fayyadami.';

  @override
  String get errorPasswordTooLong => 'Qubee 128 hin caalchisin.';

  @override
  String get errorPasswordTooCommon =>
      'Jechi icciitii kun salphaatti tilmaamama.';

  @override
  String get errorPasswordsDiffer => 'Jechoonni icciitii wal hin simne.';

  @override
  String get errorInvalidCredentials =>
      'Imeeliin, bilbilli ykn jechi icciitii sirrii miti.';

  @override
  String get errorCurrentPasswordWrong => 'Jechi icciitii ammaa sirrii miti.';

  @override
  String errorTooManyPasswordTries(int minutes) {
    return 'Yaaliin baay\'ee ta\'eera. Daqiiqaa $minutes booda yaali, ykn «Jecha icciitii irraanfattee?» fayyadami.';
  }

  @override
  String get errorPasswordTokenInvalid =>
      'Tarkaanfiin kun yeroon isaa darbeera. Irra deebi\'ii jalqabi: koodii haaraa gaafadhu.';

  @override
  String get stockTitle => 'Kuusaa';

  @override
  String get stockNoLocation =>
      'Bakka kamittuu kuusaa ilaaluu hin dandeessan. Abbaa qabeenyaa gaafadhaa.';

  @override
  String get stockLocationLabel => 'Bakka';

  @override
  String get stockFilterAll => 'Hunda';

  @override
  String get stockBelowZero => 'Zeeroo gadi';

  @override
  String get stockLow => 'Xiqqaa';

  @override
  String get stockNeverSynced => 'Ammallee hin walsimne';

  @override
  String stockUpdatedAt(String when) {
    return 'Kan haaromfame $when';
  }

  @override
  String get stockJustNow => 'amma';

  @override
  String stockMinutesAgo(int count) {
    return 'daqiiqaa $count dura';
  }

  @override
  String stockHoursAgo(int count) {
    return 'sa’aatii $count dura';
  }

  @override
  String stockDaysAgo(int count) {
    return 'guyyaa $count dura';
  }

  @override
  String get stockOpeningAction => 'Kuusaa jalqabaa';

  @override
  String get stockOpeningTitle => 'Kuusaa jalqabaa';

  @override
  String get stockOpeningHint =>
      'Meeshaalee as kuusaa hin qabne. Waan amma qabdan galchaa.';

  @override
  String get stockOpeningNone =>
      'Meeshaaleen hundi as kuusaa qabu. Jijjiiruuf Sirreessi fayyadamaa.';

  @override
  String get stockOpeningNothing =>
      'Yoo xiqqaate meeshaa tokkoof baay’ina galchaa.';

  @override
  String stockOpeningSaved(int count) {
    return 'Kuusaan jalqabaa meeshaalee ${count}f kuufame';
  }

  @override
  String get stockOpeningExists =>
      'Meeshaan kun as kuusaa jalqabaa qaba. Sirreessi fayyadamaa.';

  @override
  String get stockProductArchived =>
      'Meeshaan kun kaa’ameera: kuusaa jalqabaa argachuu hin danda’u.';

  @override
  String get stockAdjustAction => 'Sirreessi';

  @override
  String get stockAdjustTitle => 'Kuusaa sirreessi';

  @override
  String get stockOnHand => 'Kuusaa jiru';

  @override
  String stockOnHandNow(String quantity) {
    return 'Amma jiru: $quantity';
  }

  @override
  String stockLowLevel(String quantity) {
    return 'Sadarkaa xiqqaa: $quantity';
  }

  @override
  String get stockIn => 'Seensa';

  @override
  String get stockOut => 'Ba’aa';

  @override
  String get stockQuantityLabel => 'Baay’ina';

  @override
  String get stockCountedLabel => 'Kan lakkaa’ame';

  @override
  String get stockQuantityRequired => 'Baay’ina galchaa.';

  @override
  String get stockQuantityInvalid => 'Lakkoofsa galchaa, hanga tuqaa booda 3.';

  @override
  String get stockQuantityPrecision =>
      'Safartuu kanaaf baay’ee xiqqaa dha: baay’ina guddaa ykn safartuu bu’uuraa fayyadamaa.';

  @override
  String get stockReasonLabel => 'Sababa';

  @override
  String get stockReasonRequired => 'Sababa filadhaa.';

  @override
  String get stockNoteLabel => 'Yaadannoo (filannoo)';

  @override
  String get stockNoteRequired => '“Kan biraa”f yaadannoo dabalaa.';

  @override
  String stockCostLabel(String unit) {
    return 'Gatii $unit tokkoo (filannoo)';
  }

  @override
  String get stockCostShort => 'Gatii';

  @override
  String get stockCostInvalid => 'Hanga qarshiin galchaa.';

  @override
  String get reasonDamaged => 'Kan miidhame';

  @override
  String get reasonExpired => 'Yeroon isaa kan darbe';

  @override
  String get reasonLost => 'Kan bade ykn kan hatame';

  @override
  String get reasonOwnUse => 'Itti fayyadama ofii';

  @override
  String get reasonCorrection => 'Sirreeffama';

  @override
  String get reasonFound => 'Kan argame';

  @override
  String get reasonOther => 'Kan biraa';

  @override
  String get stockKindOpening => 'Kuusaa jalqabaa';

  @override
  String get stockKindAdjustment => 'Sirreeffama';

  @override
  String get stockKindCount => 'Lakkaa’uu';

  @override
  String get stockHistoryTitle => 'Seenaa';

  @override
  String get stockHistoryMore => 'Kan duraa agarsiisi';

  @override
  String get stockHistoryEmpty => 'Ammaaf sochiin hin jiru.';

  @override
  String get stockHistoryOffline =>
      'Seenaa guutuu ilaaluuf interneetiin walqunnamaa.';

  @override
  String get stockWaiting => 'Erguuf eeggachaa jira';

  @override
  String stockBalanceAfter(String quantity) {
    return 'Kan hafe: $quantity';
  }

  @override
  String get stockCountAction => 'Lakkaa’i';

  @override
  String get stockCountTitle => 'Lakkoofsa kuusaa';

  @override
  String get stockCountHint =>
      'Waan lakkoftan galchaa. Baay’inni eegamu yeroo xumurtan mul’ata.';

  @override
  String stockCountFinish(int count) {
    return 'Xumuri ($count)';
  }

  @override
  String get stockCountNothing => 'Yoo xiqqaate meeshaa tokko lakkaa’aa.';

  @override
  String stockCountSummary(int counted, int differing) {
    return '$counted lakkaa’aman, $differing adda';
  }

  @override
  String stockCountLine(String counted, String expected) {
    return 'Kan lakkaa’ame $counted · kan eegame $expected';
  }

  @override
  String get stockCountSame => 'Walfakkaata';

  @override
  String stockCountMore(String quantity) {
    return '+$quantity dabalata';
  }

  @override
  String stockCountLess(String quantity) {
    return '−$quantity hir’ina';
  }

  @override
  String get stockCountBack => 'Deebi’i';

  @override
  String get stockCountRecord => 'Lakkoofsa galmeessi';

  @override
  String get stockCountSaved => 'Lakkoofsi galmaa’eera.';

  @override
  String stockCountStale(int minutes) {
    return 'Bilbilli kun daqiiqaa $minutes dura walsime. Gurgurtaan bilbilota biroo hafuu danda’a. Dura haa walsimu?';
  }

  @override
  String get stockCountNeverSynced =>
      'Bilbilli kun ammallee kuusaa hin walsimne. Gurgurtaan bilbilota biroo hafuu danda’a. Dura haa walsimu?';

  @override
  String get stockCountAnyway => 'Haa ta’u lakkaa’i';

  @override
  String homeStockNegative(int count) {
    return 'Meeshaalee $count zeeroo gadi';
  }

  @override
  String homeStockLow(int count) {
    return 'Meeshaalee $count xiqqaa';
  }

  @override
  String productLowStockLabel(String unit) {
    return 'Sadarkaa kuusaa xiqqaa ($unit, filannoo)';
  }

  @override
  String get productLowStockHint =>
      'Kanaa fi kanaa gadi yoo ta’e bakka hundatti xiqqaa jedhama.';

  @override
  String get productLowStockInvalid =>
      'Lakkoofsa galchaa, hanga tuqaa booda 3.';

  @override
  String syncStockOpening(String name) {
    return 'Kuusaa jalqabaa $name';
  }

  @override
  String syncStockAdjust(String name) {
    return 'Sirreeffama kuusaa $name';
  }

  @override
  String syncStockCount(int count) {
    return 'Lakkoofsa meeshaalee $count';
  }

  @override
  String get permSalesReturn => 'Meeshaa deebi\'e fudhachuu';

  @override
  String syncSale(String number) {
    return 'Gurgurtaa $number';
  }

  @override
  String syncSaleReturn(String number) {
    return 'Deebi\'aa $number';
  }

  @override
  String get stockKindSale => 'Gurgurtaa';

  @override
  String get stockKindReturn => 'Deebi\'aa';

  @override
  String get searchClear => 'Barbaacha haqi';

  @override
  String get sellNoLocation =>
      'Bakka kamittuu gurguruu hin dandeessan. Abbaa qabeenyaa gaafadhaa.';

  @override
  String sellNoCode(String location) {
    return '$location ammallee koodii hin qabu. Yeroo tokko interneetiin walqunnamaatii gurguraa.';
  }

  @override
  String get sellPriceLevelLabel => 'Sadarkaa gatii';

  @override
  String sellInCart(String quantity) {
    return '$quantity filatameera';
  }

  @override
  String get cartTitle => 'Meeshaalee filataman';

  @override
  String cartItems(int count) {
    return 'Meeshaa $count';
  }

  @override
  String get cartEmpty => 'Ammaaf meeshaan filatame hin jiru.';

  @override
  String get cartClearAction => 'Hunda haqi';

  @override
  String get cartClearConfirm => 'Meeshaaleen filataman hundi haa haqaman?';

  @override
  String cartStockLeft(String quantity) {
    return 'Kan as hafe $quantity';
  }

  @override
  String get cartStockNone => 'As dhumeera';

  @override
  String cartPriceChanged(String before, String price, String product) {
    return 'Gatiin $product amma $price dha (duraan $before)';
  }

  @override
  String cartPriceKeep(String before) {
    return '$before haa turu';
  }

  @override
  String get cartPriceSeen => 'Tole';

  @override
  String get cartMore => 'Tokko dabali';

  @override
  String get cartLess => 'Tokko hir’isi';

  @override
  String get cartRemove => 'Haqi';

  @override
  String get discountAction => 'Hir’isa';

  @override
  String get discountAmount => 'Hamma';

  @override
  String get discountPercent => 'Dhibbeentaa';

  @override
  String get discountRemove => 'Hir’isa haqi';

  @override
  String get discountTooLarge => 'Hir’isni ida’ama caala.';

  @override
  String get discountNotAllowed =>
      'Gatii jijjiiruu ykn hir’isa kennuu hin dandeessan. Haqaa ykn hogganaa gaafadhaa.';

  @override
  String get reasonOptional => 'Sababa (filannoo)';

  @override
  String get priceEnter => 'Gatii galchaa';

  @override
  String priceForOne(String unit) {
    return 'Gatii $unit 1';
  }

  @override
  String priceUseSet(String price) {
    return 'Gatii murtaa’e fayyadami ($price)';
  }

  @override
  String get amountTooLarge => 'Hammi tokko baay’ee guddaa dha.';

  @override
  String get saleSubtotal => 'Ida’ama xiqqaa';

  @override
  String get saleTotal => 'Ida’ama';

  @override
  String get payAction => 'Kaffaltii';

  @override
  String get payDue => 'Kan kaffalamu';

  @override
  String get payCash => 'Maallaqa callaa';

  @override
  String get payTelebirr => 'telebirr';

  @override
  String get payCbeBirr => 'CBE Birr';

  @override
  String get payBank => 'Dabarsa baankii';

  @override
  String get payOther => 'Kan biraa';

  @override
  String get payGiven => 'Kan maamilaan kenne';

  @override
  String get payChange => 'Deebii';

  @override
  String get payReference => 'Lakkoofsa wabii (filannoo)';

  @override
  String get payAdd => 'Kaffaltii dabali';

  @override
  String get payRemove => 'Kaffaltii haqi';

  @override
  String payStillDue(String amount) {
    return 'Kan hafe: $amount';
  }

  @override
  String payTooMuch(String amount) {
    return '$amount caaleera';
  }

  @override
  String get payComplete => 'Xumuri';

  @override
  String get saleNotSaved => 'Gurgurtaan hin kuufamne. Irra deebi’aa yaalaa.';

  @override
  String get saleDone => 'Gurgurtaan galmaa’eera';

  @override
  String get newSaleAction => 'Gurgurtaa haaraa';

  @override
  String get receiptNotFiscal => 'Kun nagahee gibiraa (fiskaalaa) miti.';

  @override
  String get shareAction => 'Qoodi';

  @override
  String get shareImage => 'Akka suuraatti';

  @override
  String get shareText => 'Akka barreeffamaatti';

  @override
  String get shareFailed => 'Nagahee qooduun hin danda’amne.';

  @override
  String priceSetIs(String price) {
    return 'Gatii murtaa’e: $price';
  }

  @override
  String get homeSales => 'Kan gurguraman';

  @override
  String get salesSearchHint => 'Lakkoofsaan barbaadi';

  @override
  String get salesAllDays => 'Guyyoota hunda';

  @override
  String get salesToday => 'Har’a';

  @override
  String get salesChooseDay => 'Guyyaa filadhaa';

  @override
  String get salesNone => 'As gurgurtaan hin jiru.';

  @override
  String get salesOffline =>
      'Isaan kun gurgurtaa bilbila kanaa ti. Kan biroo ilaaluuf interneetiin walqunnamaa.';

  @override
  String get salesMore => 'Kan duraa agarsiisi';

  @override
  String get saleWaiting => 'Erguuf eeggachaa jira';

  @override
  String get saleHeld => 'Abbaa qabeenyaa eeggachaa jira';

  @override
  String saleReturned(String amount) {
    return '$amount deebi’eera';
  }

  @override
  String get saleNotHere =>
      'Gurgurtaa kana argachuuf interneetiin walqunnamaa.';

  @override
  String get returnsTitle => 'Deebi’aawwan';

  @override
  String get returnAction => 'Deebisi';

  @override
  String get returnAll => 'Hunda deebisi';

  @override
  String returnLeft(String quantity) {
    return '$quantity deebi’uu danda’a';
  }

  @override
  String get returnNoneLeft => 'Hundi deebi’eera';

  @override
  String returnTooMuch(String quantity) {
    return 'Kana keessaa $quantity qofatu deebi’uu danda’a.';
  }

  @override
  String get returnRestock => 'Gara kuusaatti haa deebi’u';

  @override
  String get returnNotRestocked => 'gara kuusaatti hin deebine';

  @override
  String get returnReason => 'Sababa';

  @override
  String get returnReasonRequired => 'Maaliif akka deebi’e barreessaa.';

  @override
  String get returnNothing => 'Waan deebi’u filadhaa.';

  @override
  String get returnGiveBack => 'Maallaqa deebi’u';

  @override
  String get returnSaved => 'Deebi’aan galmaa’eera.';

  @override
  String get returnNotSaved => 'Deebi’aan hin kuufamne. Irra deebi’aa yaalaa.';

  @override
  String homeReview(int count) {
    return 'Galmeen isin ilaaltan $count jira';
  }

  @override
  String get reviewTitle => 'Kan ilaalaman';

  @override
  String get reviewNone => 'Wanti ilaalamu hin jiru.';

  @override
  String get reviewOffline => 'Isaan kana ilaaluuf interneetiin walqunnamaa.';

  @override
  String reviewMore(int shown, int total) {
    return '$total keessaa $shown jalqabaa. Kan hafan yeroo isaan kun ilaalaman mul’atu.';
  }

  @override
  String reviewDeactivated(String person) {
    return 'Yeroo kun ga’u $person daldala kana fayyadamuuf hayyama hin qaban turan.';
  }

  @override
  String reviewNoPermission(String person) {
    return 'Yeroo kun ga’u $person kana gochuuf hayyama hin qaban turan.';
  }

  @override
  String reviewNoDiscount(String person) {
    return 'Yeroo kun ga’u $person gatii jijjiiruuf yookaan hir’isuuf hayyama hin qaban turan.';
  }

  @override
  String get reviewExceeds => 'Kun waan gurgurtaa irraa hafe ol deebisa.';

  @override
  String get reviewSaleHeld => 'Gurgurtaan isaas ilaalamuu eeggachaa jira.';

  @override
  String get reviewSaleFirst =>
      'Dura gurgurtaa ilaalaa: deebi’aan kun isa waliin galmaa’a.';

  @override
  String get reviewOtherReason => 'Kun akka isin murteessitan qabameera.';

  @override
  String reviewPriceChanged(String price, String product, String set) {
    return '$product: ${price}n gurgurame, gatiin kaa’ame $set';
  }

  @override
  String reviewCountLine(String counted, String expected) {
    return '$counted lakkaa’ame, $expected eegame';
  }

  @override
  String get reviewAccept => 'Fudhadhu';

  @override
  String get reviewDismiss => 'Kuffisi';

  @override
  String get reviewAccepted => 'Fudhatamee galmaa’eera.';

  @override
  String get reviewDismissed => 'Kufeera. Galmee keessa ni tura.';

  @override
  String reviewReturnsToo(int count) {
    return 'Deebi’aan isaa ${count}s akkasuma.';
  }

  @override
  String get reviewAlready => 'Kun duraan ilaalameera.';

  @override
  String get reviewCantRecord =>
      'Kun kana booda galmaa’uu hin danda’u. Kuffisuu dandeessu.';

  @override
  String get reviewCanDismiss => 'Kana kuffisuu dandeessu.';

  @override
  String get reviewDismissTitle => 'Kun haa kufuu?';

  @override
  String get reviewDismissMessage =>
      'Hin galmaa’u, kunis deebi’uu hin danda’u.';

  @override
  String reviewDismissReturns(int count) {
    return 'Deebi’aan isaa ${count}s ni kufa.';
  }

  @override
  String get reviewWhyRequired => 'Maaliif akka kufu barreessaa.';

  @override
  String get businessDetailsTitle => 'Odeeffannoo daldalaa';

  @override
  String get businessDetailsHelp =>
      'Isaan kun nagahee isin qooddan irratti mul’atu.';

  @override
  String get businessCityLabel => 'Magaalaa (filannoo)';

  @override
  String get businessAddressLabel => 'Teessoo (filannoo)';

  @override
  String get businessTinField => 'TIN (filannoo)';

  @override
  String get businessTinLabel => 'TIN';

  @override
  String get businessDetailsSaved =>
      'Kuufameera. Nagahee haaraa irratti mul’ata.';

  @override
  String get permSalesCredit => 'Liqiidhaan gurguruu';

  @override
  String get permCustomersManage => 'Maamiltoota bulchuu';

  @override
  String get customersOwing => 'Kan liqii qaban';

  @override
  String get customersTotalOwed => 'Liqii maamiltoota irraa qabdan';

  @override
  String get customersSearchHint => 'Maqaa ykn lakkoofsa bilbilaa';

  @override
  String get customersEmpty => 'Ammaaf maamilli hin jiru.';

  @override
  String get customersNoneOwe => 'Maamilli liqii qabu hin jiru.';

  @override
  String get customersNoMatch => 'Maamilli hin argamne.';

  @override
  String get customersNotAllowed =>
      'Maamiltoota arguu hin dandeessan. Abbaa qabeenyaa gaafadhaa.';

  @override
  String get customerAdd => 'Maamila dabali';

  @override
  String get customerEdit => 'Maamila sirreessi';

  @override
  String get customerNameLabel => 'Maqaa';

  @override
  String get customerPhoneLabel => 'Lakkoofsa bilbilaa (filannoo)';

  @override
  String get customerLimitLabel => 'Daangaa liqii (filannoo)';

  @override
  String get customerLimitHelp =>
      'Liqii guddaa qabaachuu danda’an. Liqii dhorkuuf 0.';

  @override
  String customerLimitIs(String amount) {
    return 'Daangaa liqii: $amount';
  }

  @override
  String customerSameName(String name) {
    return 'Maamilli $name jedhamu duraan jira.';
  }

  @override
  String customerSamePhone(String name) {
    return 'Lakkoofsi bilbilaa kun kan ${name}ti.';
  }

  @override
  String customerOpenExisting(String name) {
    return '$name bani';
  }

  @override
  String get customerSaveAnyway => 'Haa ta’uu olkaa’i';

  @override
  String get customerArchive => 'Tarree irraa dhoksi';

  @override
  String get customerNotSaved => 'Maamilli hin kuufamne. Irra deebi’aa yaalaa.';

  @override
  String customerOwes(String amount) {
    return 'Liqii $amount qabu';
  }

  @override
  String customerPaidAhead(String amount) {
    return '$amount dursanii kaffalan';
  }

  @override
  String get customerOwesNothing => 'Liqii hin qaban';

  @override
  String customerLastPaid(String date) {
    return 'Yeroo dhumaa kan kaffalan $date';
  }

  @override
  String get customerNeverPaid => 'Ammaaf kaffaltiin hin jiru';

  @override
  String get moneyReceived => 'Maallaqa fudhatame';

  @override
  String customerPaymentNumber(String number) {
    return 'Maallaqa fudhatame $number';
  }

  @override
  String get customerPaymentCancelled => 'Haqameera';

  @override
  String get collectAmount => 'Hamma fudhatame';

  @override
  String collectSave(String amount) {
    return '$amount galmeessi';
  }

  @override
  String collectAhead(String extra, String name, String owed) {
    return '$name liqii $owed qabu. Kan hafe $extra akka dursanii kaffalaniitti qabama.';
  }

  @override
  String collectAllAhead(String extra, String name) {
    return '$name liqii hin qaban. $extra akka dursanii kaffalaniitti qabama.';
  }

  @override
  String get collectNotSaved =>
      'Kaffaltiin hin kuufamne. Irra deebi’aa yaalaa.';

  @override
  String get collectNoLocation =>
      'Bakka kamittuu maallaqa fudhatame galmeessuu hin dandeessan. Abbaa qabeenyaa gaafadhaa.';

  @override
  String collectNoCode(String location) {
    return '$location ammallee koodii hin qabu. Yeroo tokko interneetiin walqunnamaatii maallaqicha galmeessaa.';
  }

  @override
  String receiptFrom(String name) {
    return 'Kan irraa fudhatame: $name';
  }

  @override
  String receiptReceivedBy(String name) {
    return 'Kan fudhate: $name';
  }

  @override
  String get receiptStillOwes => 'Liqii hafe';

  @override
  String get receiptPaidAhead => 'Dursa kan kaffalame';

  @override
  String get customerHistoryOffline =>
      'Seenaa ilaaluuf interneetiin walqunnamaa.';

  @override
  String get customerHistoryEmpty => 'Ammaaf wanti galmaa’e hin jiru.';

  @override
  String get customerEntryOpening => 'Liqii duraanii';

  @override
  String get customerEntryWontBePaid => 'Kan hin kaffalamne';

  @override
  String get customerEntryMistake => 'Dogoggora sirreeffame';

  @override
  String get customerEntryCorrection => 'Liqii sirreeffame';

  @override
  String customerEntryCancelled(String number) {
    return 'Kaffaltii $number haqame';
  }

  @override
  String customerEntryPaid(String amount) {
    return '$amount kaffalameera';
  }

  @override
  String syncAddCustomer(String name) {
    return 'Maamila $name dabaluu';
  }

  @override
  String syncChangeCustomer(String name) {
    return 'Maamila $name jijjiiruu';
  }

  @override
  String get payCustomer => 'Maamila';

  @override
  String get payWalkIn => 'Maamila hin galmoofne';

  @override
  String get payChooseCustomer => 'Maamila filadhaa';

  @override
  String get payRemoveCustomer => 'Maamila haqi';

  @override
  String get payOnCredit => 'Liqiidhaan';

  @override
  String get payAllCredit => 'Hunda liqiidhaan';

  @override
  String payCompleteCredit(String amount) {
    return 'Xumuri, $amount liqiidhaan';
  }

  @override
  String payAfter(String owed) {
    return 'Kana booda: $owed';
  }

  @override
  String payChooseToOwe(String amount) {
    return '$amount osoo hin kaffalamin dhiisuuf maamila filadhaa.';
  }

  @override
  String payNoCredit(String amount) {
    return '$amount ammallee hin kaffalamne. Liqiidhaan gurguruu hin dandeessan.';
  }

  @override
  String creditOverLimit(String limit, String name, String owed) {
    return '$name hanga $limit liqeeffachuu danda’u; amma $owed qabu.';
  }

  @override
  String get creditAskManager => 'Hogganaa gaafadhaa.';

  @override
  String get creditSellAnyway => 'Haa ta’uu gurguri';

  @override
  String get returnOffDebt => 'Liqii isaanii irraa hir’isi';

  @override
  String returnOffDebtMost(String amount) {
    return 'Yoo baay’ate $amount.';
  }

  @override
  String get returnOffDebtDone => 'Liqii irraa kan hir’ifame';

  @override
  String receiptCustomer(String name) {
    return 'Maamila: $name';
  }

  @override
  String saleOnCredit(String amount) {
    return '$amount liqiidhaan';
  }

  @override
  String get debtOpeningAction => 'Duraan liqii qabu turan';

  @override
  String get debtOpeningHelp =>
      'Liqii Vexon dura dabtara irra ture. Yeroo tokko qofa galmaa’a.';

  @override
  String get debtCorrectAction => 'Liqii sirreessaa';

  @override
  String get debtLess => 'Liqiin isaanii ni xiqqaata';

  @override
  String get debtMore => 'Liqiin isaanii ni caala';

  @override
  String get debtMistake => 'Dogoggora';

  @override
  String get debtNotSaved => 'Kun hin kuufamne. Irra deebi’aa yaalaa.';

  @override
  String get customerOpeningExists =>
      'Liqiin isaanii duraanii kanaan dura galmaa’eera. Kanaa mannaa liqii sirreessaa.';

  @override
  String get paymentCancelAction => 'Kaffaltii kana haqaa';

  @override
  String paymentCancelMessage(String amount, String name) {
    return '$amount gara liqii ${name}tti deebi’a. Kana duubatti deebisuun hin danda’amu.';
  }

  @override
  String get paymentCancelWhy => 'Maaliif akka haqamu barreessaa.';

  @override
  String get paymentCancelKeep => 'Haa turu';

  @override
  String get paymentCancelOffline =>
      'Kaffaltii kana haquuf interneetiin walqunnamaa.';

  @override
  String get paymentCancelDone => 'Kaffaltiin haqameera.';

  @override
  String get paymentCancelAlready => 'Kaffaltiin kun kanaan dura haqameera.';

  @override
  String get statementTitle => 'Ibsa herregaa';

  @override
  String get statementThisMonth => 'Ji’a kana';

  @override
  String get statementLastMonth => 'Ji’a darbe';

  @override
  String get statementAll => 'Hunda';

  @override
  String get statementStart => 'Jalqaba irratti';

  @override
  String get statementEnd => 'Dhuma irratti';

  @override
  String statementGivenBack(String amount) {
    return '$amount deebi’eera';
  }

  @override
  String get statementEmpty => 'Yeroo kana keessa homtuu hin jiru.';

  @override
  String get statementOffline => 'Ibsa qopheessuuf interneetiin walqunnamaa.';

  @override
  String statementMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Galmeewwan bilbila kanaan hojjetaman $count ammaaf hin fudhatamne, kanaaf as hin jiran.',
      one:
          'Galmeen bilbila kanaan hojjetame 1 ammaaf hin fudhatamne, kanaaf as hin jiru.',
    );
    return '$_temp0';
  }

  @override
  String conflictAsk(String name) {
    return '$name bilbila biraa irrattis jijjiirameera. Isa kamtu haa turu?';
  }

  @override
  String conflictMine(String value) {
    return 'Kan keessan: $value';
  }

  @override
  String conflictTheirs(String value) {
    return 'Kan biraa: $value';
  }

  @override
  String get conflictNothing => 'hin jiru';

  @override
  String get conflictKeepMine => 'Kan koo haa turu';

  @override
  String get conflictKeepTheirs => 'Kan biraa haa turu';

  @override
  String get conflictPhone => 'Lakkoofsa bilbilaa';

  @override
  String get conflictNote => 'Yaadannoo';

  @override
  String get conflictLimit => 'Daangaa liqii';

  @override
  String reviewNoCredit(String person) {
    return 'Yeroo kun ga’u $person liqiin gurguruuf hayyama hin qaban turan.';
  }

  @override
  String syncDebtOpening(String name) {
    return 'Liqii duraanii $name';
  }

  @override
  String syncDebtCorrect(String name) {
    return 'Sirreeffama liqii $name';
  }
}
