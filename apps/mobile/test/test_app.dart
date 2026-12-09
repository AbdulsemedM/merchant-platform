import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/app/app.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';
import 'package:stock_mobile/app/session/session_providers.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/biometrics.dart';
import 'package:stock_mobile/core/auth/pin_vault.dart';
import 'package:stock_mobile/core/auth/session_store.dart';
import 'package:stock_mobile/core/db/app_database.dart';

/// Stands in for the API in widget tests. Set the fields to shape answers.
class FakeApi extends ApiClient {
  FakeApi() : super(baseUrl: 'http://fake', store: InMemorySessionStore());

  String code = '123456';
  UserProfile user = const UserProfile(id: 'u1', email: 'almaz@example.com', language: 'am');
  MyBusinesses mine = const MyBusinesses(businesses: [], invitations: []);
  final List<String> calls = [];
  Map<String, dynamic>? lastCreate;

  /// Thrown by [access] when set, e.g. `ApiException(403, 'access_removed', '')`.
  Exception? accessError;

  @override
  Future<Challenge> startSignIn(String identifier, String language) async {
    calls.add('start $identifier');
    if (!identifier.contains('@') && !identifier.startsWith('09')) {
      throw const ApiException(400, 'invalid_identifier', '');
    }
    return const Challenge(challengeId: 'c1', expiresIn: 600, resendAfter: 60);
  }

  @override
  Future<SignInResult> verifyCode({
    required String challengeId,
    required String code,
    required String deviceId,
    required String language,
  }) async {
    calls.add('verify $code');
    if (code != this.code) throw const ApiException(400, 'code_invalid', '', {'attemptsLeft': 4});
    return SignInResult(tokens: const Tokens(accessToken: 'a', refreshToken: 'r'), user: user, isNewUser: true);
  }

  @override
  Future<UserProfile> updateMe({String? name, String? phone, String? language}) async {
    calls.add('updateMe $name $phone');
    if (phone == '0111') throw const ApiException(400, 'invalid_phone', '');
    return user = UserProfile(id: user.id, email: user.email, name: name ?? user.name, phone: phone, language: user.language);
  }

  /// No connection: reads throw [NetworkException].
  bool offline = false;

  @override
  Future<MyBusinesses> myBusinesses() async {
    if (offline) throw const NetworkException();
    return mine;
  }

  @override
  Future<BusinessSummary> createBusiness({
    required String id,
    required String name,
    String? phone,
    BusinessType? type,
    required String firstLocationId,
    required String firstLocationName,
  }) async {
    lastCreate = {'id': id, 'name': name, 'phone': phone, 'type': type, 'firstLocationName': firstLocationName};
    return BusinessSummary(id: id, name: name, phone: phone);
  }

  @override
  Future<BusinessSummary> acceptInvitation(String membershipId) async {
    final invitation = mine.invitations.firstWhere((i) => i.membershipId == membershipId);
    return BusinessSummary(id: invitation.businessId, name: invitation.businessName);
  }

  /// What [access] answers; an owner at location `l1` by default.
  BusinessAccess accessResult = ownerAccess;

  @override
  Future<BusinessAccess> access(String businessId) async {
    calls.add('access $businessId');
    if (offline) throw const NetworkException();
    if (accessError case final e?) throw e;
    return accessResult;
  }

  @override
  Future<void> setLockAfter(String businessId, int minutes) async {
    await _write({'op': 'setLockAfter', 'minutes': minutes});
    final a = accessResult;
    accessResult = BusinessAccess(
      membershipId: a.membershipId,
      businessWideRole: a.businessWideRole,
      permissionsByLocation: a.permissionsByLocation,
      deviceCode: a.deviceCode,
      lockAfterMinutes: minutes,
    );
  }

  // ---- Administration ----

  List<Location> locationList = [mainShop];
  List<Member> memberList = [];
  List<Device> deviceList = [];

  /// Thrown by the next admin write when set, then cleared.
  Exception? writeError;
  final List<Map<String, Object?>> writes = [];

  Future<void> _write(Map<String, Object?> write) async {
    writes.add(write);
    if (writeError case final e?) {
      writeError = null;
      throw e;
    }
  }

  @override
  Future<List<Location>> locations(String businessId) async {
    if (offline) throw const NetworkException();
    // Location ids are unique across businesses, as on the server.
    return businessId == shop.id ? locationList : const [];
  }

  @override
  Future<Location> createLocation(
    String businessId, {
    required String id,
    required LocationKind kind,
    required String name,
    String? code,
    bool? canSell,
  }) async {
    await _write({'op': 'createLocation', 'id': id, 'kind': kind, 'name': name, 'code': code, 'canSell': canSell});
    final location = Location(id: id, kind: kind, name: name, code: code ?? 'XX', canSell: canSell ?? true, active: true, version: 1);
    locationList = [...locationList, location];
    return location;
  }

  @override
  Future<Location> updateLocation(
    String businessId,
    String locationId, {
    required int version,
    String? name,
    String? code,
    bool? canSell,
    bool? active,
  }) async {
    await _write({'op': 'updateLocation', 'id': locationId, 'version': version, 'name': name, 'code': code, 'canSell': canSell, 'active': active});
    return locationList.firstWhere((l) => l.id == locationId);
  }

  @override
  Future<List<Member>> members(String businessId) async => memberList;

  @override
  Future<Member> inviteMember(
    String businessId, {
    required String id,
    required String email,
    required String name,
    Role? businessWideRole,
    Map<String, Role> locations = const {},
    Map<String, bool> overrides = const {},
  }) async {
    await _write({
      'op': 'invite',
      'email': email,
      'name': name,
      'role': businessWideRole,
      'locations': locations,
      'overrides': overrides,
    });
    final member = Member(id: id, email: email, name: name, status: MemberStatus.invited, version: 1);
    memberList = [...memberList, member];
    return member;
  }

  @override
  Future<Member> updateMember(
    String businessId,
    String memberId, {
    required int version,
    String? name,
    Role? Function()? businessWideRole,
    Map<String, Role>? locations,
    Map<String, bool>? overrides,
    MemberStatus? status,
  }) async {
    await _write({
      'op': 'updateMember',
      'id': memberId,
      'version': version,
      'name': name,
      if (businessWideRole != null) 'role': businessWideRole(),
      'locations': locations,
      'overrides': overrides,
      'status': status,
    });
    return memberList.firstWhere((m) => m.id == memberId);
  }

  @override
  Future<List<Device>> devices(String businessId) async => deviceList;

  @override
  Future<void> revokeDevice(String businessId, String deviceId) => _write({'op': 'revoke', 'id': deviceId});

  @override
  Future<void> logout() async => calls.add('logout');
}

const mainShop = Location(id: 'l1', kind: LocationKind.shop, name: 'Merkato shop', code: 'ME', canSell: true, active: true, version: 1);

/// An owner holds every permission at each location.
const ownerAccess = BusinessAccess(
  membershipId: 'm1',
  businessWideRole: 'owner',
  permissionsByLocation: {
    'l1': {...overridablePermissions, 'business.owner'},
  },
  deviceCode: 'D01',
);

const signedInUser =UserProfile(id: 'u1', email: 'almaz@example.com', name: 'Almaz', phone: '+251911000000', language: 'am');
const shop = BusinessSummary(id: 'b1', name: 'Almaz Trading');

/// Prefs for someone (user u1) already set up with [shop].
Map<String, Object> setUpPrefs(String language, {String userId = 'u1'}) => {
  'settings.language': language,
  'business.selected.$userId': jsonEncode(shop.toJson()),
};

/// A fresh database in memory. Streams close synchronously so widget tests
/// end without pending timers.
AppDatabase memoryDatabase() {
  // Each test has its own database in memory; several at once are expected.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
}

/// A fast vault for tests (the real iteration count takes ~seconds per check in debug).
PinVault testVault([InMemoryPinStorage? storage]) => PinVault(storage: storage ?? InMemoryPinStorage(), iterations: 1000);

/// Starts the app as bootstrap would. [sessions] are the people signed in on
/// this phone; [pins] those of them who have set a PIN. With [unlocked] that
/// person is already using the app (as right after unlocking).
Future<FakeApi> pumpApp(
  WidgetTester tester,
  Map<String, Object> prefs, {
  Session? session,
  List<Session>? sessions,
  Map<String, String> pins = const {},
  String? unlocked,
  FakeApi? api,
  PinVault? vault,
  AppDatabase? db,
  FakeBiometrics? biometrics,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  final fake = api ?? FakeApi();
  final all = sessions ?? [?session];
  final store = InMemorySessionStore(all);
  final pinVault = vault ?? testVault();
  await tester.runAsync(() async {
    for (final MapEntry(:key, :value) in pins.entries) {
      await pinVault.setPin(key, value);
    }
  });
  final container = ProviderContainer(
    // Failures surface at once instead of retrying on timers the test would have to wait out.
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(instance),
      sessionStoreProvider.overrideWithValue(store),
      pinVaultProvider.overrideWithValue(pinVault),
      startupAccountsProvider.overrideWithValue(StartupAccounts(sessions: all, withPin: pins.keys.toSet())),
      apiClientProvider.overrideWith((ref) => fake),
      appDatabaseProvider.overrideWithValue(db ?? memoryDatabase()),
      biometricsProvider.overrideWithValue(biometrics ?? FakeBiometrics()),
    ],
  );
  addTearDown(container.dispose);
  if (unlocked != null) container.read(accountsProvider.notifier).unlock(unlocked);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const StockApp()));
  await tester.pumpAndSettle();
  return fake;
}

const signedIn = Session(tokens: Tokens(accessToken: 'a', refreshToken: 'r'), user: signedInUser);

Future<void> enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String key) async {
  // Lists build only what's on screen: scroll the page down until it exists.
  if (find.byKey(ValueKey(key)).evaluate().isEmpty) {
    await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).hitTestable().first);
  }
  await tester.ensureVisible(find.byKey(ValueKey(key)));
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<void> typePin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.byKey(ValueKey('pin-$d')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('pin-ok')));
  await tester.pumpAndSettle();
}

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

/// Scrolls the page until the widget with [key] is built.
Future<void> scrollTo(WidgetTester tester, String key) async {
  if (find.byKey(ValueKey(key)).evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).hitTestable().first);
}

/// The phone's biometric check. Unavailable unless a test says otherwise.
class FakeBiometrics implements Biometrics {
  bool isAvailable = false;

  /// Whether the next prompts match.
  bool passes = true;
  final List<String> prompts = [];

  @override
  Future<bool> available() async => isAvailable;

  @override
  Future<bool> authenticate(String reason) async {
    prompts.add(reason);
    return passes;
  }
}
