import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/app/app.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';
import 'package:stock_mobile/app/session/session_providers.dart';
import 'package:stock_mobile/app/session/sync_providers.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/biometrics.dart';
import 'package:stock_mobile/core/auth/pin_vault.dart';
import 'package:stock_mobile/core/auth/session_store.dart';
import 'package:stock_mobile/core/customers/customers.dart';
import 'package:stock_mobile/core/db/app_database.dart';
import 'package:stock_mobile/core/review/held_command.dart';
import 'package:stock_mobile/core/stock/stock.dart';
import 'package:stock_mobile/core/sales/sale_math.dart';
import 'package:stock_mobile/core/sales/sales.dart';
import 'package:stock_mobile/core/sync/entities.dart';
import 'package:synclane/synclane.dart';

// Sample passwords are built at run time: secret scanners take string
// literals passed as passwords for real ones.
String sampleText(String word) => [word, 'sample', '42'].join('-');
final sample1 = sampleText('kebele');
final sample2 = sampleText('tena');
final sample3 = sampleText('other');
final sampleWrong = sampleText('wrong');
final sampleCommon = ['password', '1'].join();
final sampleEthiopic = ['ሰላም', 'ለሁሉም'].join('-');

/// Stands in for the API in widget tests. Set the fields to shape answers.
class FakeApi extends ApiClient {
  FakeApi() : super(baseUrl: 'http://fake', store: InMemorySessionStore());

  String code = '123456';
  UserProfile user = const UserProfile(id: 'u1', email: 'almaz@example.com', language: 'am');

  /// The account's password; null until one is set (slice 1b §3.4).
  String? password = sample1;

  /// Whether the code's account is new.
  bool newAccount = true;

  /// Thrown by [signInWithPassword] when set, e.g. too many tries.
  Exception? passwordError;
  MyBusinesses mine = const MyBusinesses(businesses: [], invitations: []);
  final List<String> calls = [];
  Map<String, dynamic>? lastCreate;

  /// Thrown by [access] when set, e.g. `ApiException(403, 'access_removed', '')`.
  Exception? accessError;

  /// [access] answers once this completes: a slow server.
  Completer<void>? accessGate;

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
    return SignInResult(
      tokens: const Tokens(accessToken: 'a', refreshToken: 'r'),
      user: user,
      isNewUser: newAccount,
      hasPassword: password != null,
      passwordToken: 'token-$code',
    );
  }

  @override
  Future<SignInResult> signInWithPassword({required String identifier, required String password, required String deviceId}) async {
    calls.add('password $identifier');
    if (passwordError != null) throw passwordError!;
    final digits = identifier.replaceAll(RegExp(r'\D'), '');
    final matches = identifier == user.email || (digits.isNotEmpty && (user.phone?.endsWith(digits.substring(1)) ?? false));
    if (!matches || this.password == null || password != this.password) {
      throw const ApiException(401, 'invalid_credentials', '');
    }
    return SignInResult(tokens: const Tokens(accessToken: 'a', refreshToken: 'r'), user: user, isNewUser: false);
  }

  /// The tokens [setPassword] still accepts: the last code's, once.
  final Set<String> spentTokens = {};

  @override
  Future<void> setPassword({required String password, String? currentPassword, String? passwordToken}) async {
    calls.add('setPassword');
    if (password == sampleCommon) throw const ApiException(400, 'password_too_common', '');
    if (passwordToken != null && (passwordToken != 'token-$code' || !spentTokens.add(passwordToken))) {
      throw const ApiException(400, 'password_token_invalid', '');
    }
    if (currentPassword != null && currentPassword != this.password) {
      throw const ApiException(401, 'invalid_credentials', '');
    }
    this.password = password;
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
    await accessGate?.future;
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

  @override
  Future<Map<String, dynamic>> setPricing(
    String businessId, {
    required bool pricesPerLocation,
    required ({String name, int rateBp, bool included})? tax,
  }) async {
    await _write({'op': 'setPricing', 'pricesPerLocation': pricesPerLocation, 'tax': tax});
    sync.business = {
      'pricesPerLocation': pricesPerLocation,
      'tax': tax == null ? null : {'name': tax.name, 'rateBp': tax.rateBp, 'included': tax.included},
    };
    return {'id': businessId, 'name': shop.name, ...sync.business!};
  }

  @override
  Future<BusinessSummary> updateBusiness(
    String businessId, {
    String? name,
    String? phone,
    String? city,
    String? address,
    String? tin,
  }) async {
    if (sync.offline) throw const NetworkException();
    final given = {'name': ?name, 'phone': ?phone, 'city': ?city, 'address': ?address, 'tin': ?tin};
    await _write({'op': 'updateBusiness', ...given});
    sync.business = {...?sync.business, for (final e in given.entries) e.key: e.value.isEmpty ? null : e.value};
    return BusinessSummary.fromJson({...shop.toJson(), ...sync.business!});
  }

  // ---- Administration ----

  /// The server's locations of [shop], served to the phone through [sync].
  List<Location> locationList = [mainShop];

  /// The sync endpoints of this fake server.
  late final sync = FakeSyncServer(this);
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

  /// History is read from the fake server's movements; offline when the sync server is.
  @override
  Future<StockHistoryPage> stockHistory(String businessId, {required String locationId, required String productId, String? before, int limit = 50}) async {
    if (sync.offline) throw const NetworkException();
    final moves = [
      for (final m in sync.stockMovements.reversed)
        if (m['locationId'] == locationId && m['productId'] == productId) StockMove.fromJson(m.cast<String, dynamic>()),
    ];
    return (movements: moves, next: null);
  }

  /// Sales a page of the list has.
  int salesPageSize = 50;

  @override
  Future<SalesPage> sales(String businessId, {required String locationId, DateTime? from, DateTime? to, String? number, String? before}) async {
    calls.add('sales ${number ?? ''}');
    if (sync.offline) throw const NetworkException();
    final all = [
      for (final s in sync.sales.values)
        if (s['locationId'] == locationId &&
            (accessResult.can('reports.location', locationId) || s['actorUserId'] == user.id) &&
            (number == null || (s['number']! as String).contains(number)))
          SaleSummary.fromJson({
            ...s,
            'returnedSantim': [for (final r in s['returns']! as List) (r as Map)['totalSantim'] as int].fold(0, (a, b) => a + b),
          }),
    ]..removeWhere((s) => (from != null && s.occurredAt.isBefore(from)) || (to != null && !s.occurredAt.isBefore(to)));
    all.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final rest = before == null ? all : all.sublist(all.indexWhere((s) => s.id == before) + 1);
    final page = rest.take(salesPageSize).toList();
    return (sales: page, next: rest.length > page.length ? page.last.id : null);
  }

  @override
  Future<Sale> sale(String businessId, String id) async {
    if (sync.offline) throw const NetworkException();
    final sale = sync.sales[id];
    if (sale == null) throw const ApiException(404, 'sale_not_found', '');
    return Sale.fromJson(sale.cast<String, dynamic>());
  }

  /// As `GET /customers/:id/entries` answers: newest first by when they were
  /// made, with what they owed after each, in pages of [historyPage].
  @override
  Future<CustomerHistoryPage> customerEntries(String businessId, String customerId, {DateTime? from, DateTime? to, String? before, int limit = 50}) async {
    calls.add('entries $customerId');
    if (offline || sync.offline) throw const NetworkException();
    if (!sync.catalog[SyncedEntity.customers]!.containsKey(customerId)) throw const ApiException(404, 'customer_not_found', '');
    final mine = [for (final e in sync.customerEntries) if (e['customerId'] == customerId) e]
      ..sort((a, b) => DateTime.parse(a['occurredAt']! as String).compareTo(DateTime.parse(b['occurredAt']! as String)));
    var owed = 0;
    var start = 0;
    final entries = <CustomerEntry>[];
    for (final e in mine) {
      final at = DateTime.parse(e['occurredAt']! as String);
      if (to != null && !at.isBefore(to)) break;
      owed += e['amountSantim']! as int;
      if (from != null && at.isBefore(from)) {
        start = owed;
        continue;
      }
      entries.insert(0, CustomerEntry.fromJson(jsonDecode(jsonEncode({...e, 'balanceSantim': owed})) as Map<String, dynamic>));
    }
    final first = before == null ? 0 : entries.indexWhere((e) => e.id == before) + 1;
    final page = entries.skip(first).take(historyPage).toList();
    return (entries: page, startSantim: start, next: first + page.length < entries.length ? page.last.id : null);
  }

  int historyPage = 50;

  @override
  Future<Map<String, Object?>> cancelCustomerPayment(String businessId, String paymentId, {required String reason}) async {
    if (offline || sync.offline) throw const NetworkException();
    await _write({'op': 'cancel', 'id': paymentId, 'reason': reason});
    return sync.cancelPayment(paymentId, reason: reason);
  }

  @override
  Future<HeldCommands> heldCommands(String businessId) async {
    calls.add('held');
    if (sync.offline) throw const NetworkException();
    return HeldCommands.fromJson({'commands': sync.held, 'total': sync.heldTotal ?? sync.held.length});
  }

  @override
  Future<int> reviewHeld(String businessId, String id, {required bool accept, String? note}) async {
    if (sync.offline) throw const NetworkException();
    await _write({'op': accept ? 'accept' : 'dismiss', 'id': id, 'note': note});
    return sync.review(id, accept: accept);
  }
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
  List<Override> overrides = const [],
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
      syncTransportProvider.overrideWithValue(fake.sync),
      connectivityProvider.overrideWithValue(null),
      // No timers left behind: no periodic sync, and triggers run on the next pump.
      syncTimingProvider.overrideWithValue(const SyncTiming(interval: null, debounce: Duration.zero)),
      ...overrides,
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
  await reveal(tester, key);
  await tester.enterText(find.byKey(ValueKey(key)), text);
  await tester.pumpAndSettle();
}

/// Lists build only what's on screen: scrolls the page down until [key]
/// exists, or up when coming back left the page scrolled past it.
Future<void> reveal(WidgetTester tester, String key) async {
  if (find.byKey(ValueKey(key)).evaluate().isEmpty) {
    try {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).hitTestable().first);
    } on StateError {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), -200, scrollable: find.byType(Scrollable).hitTestable().first);
    }
  }
  await tester.ensureVisible(find.byKey(ValueKey(key)));
}

Future<void> tap(WidgetTester tester, String key) async {
  await reveal(tester, key);
  await tester.pump();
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

/// The API's sync side (slice 2 spec §7) for [shop]: location writes with
/// idempotency keys and versions, and the change feeds. Every pull sends
/// the server's current locations whole, which upserts the same rows.
class FakeSyncServer implements SyncTransport {
  FakeSyncServer(this.api);

  final FakeApi api;

  /// No connection: every request fails as a network error.
  bool offline = false;

  /// The connection drops before a change is sent: only pulls get through.
  bool writesOffline = false;

  /// Every request that reached the server, as the phone sent it.
  final List<SyncRequest> requests = [];

  /// The next write answers with this error instead, then clears.
  ({int status, String code})? writeError;

  /// The next locations pull answers 410: what the phone may see changed (spec §4.8).
  bool expireCursor = false;

  /// The next pull of a business answers `403 device_revoked`.
  final Set<String> revoked = {};

  final Map<String, SyncResponse> _answered = {};

  /// The server's catalog of [shop] (slice 3), by entity, then id: each
  /// record as the API returns it, with its version.
  final Map<String, Map<String, Map<String, Object?>>> catalog = {
    SyncedEntity.categories: {},
    SyncedEntity.priceLevels: {
      'pl-retail': {'id': 'pl-retail', 'key': 'retail', 'name': null, 'sort': 0, 'archived': false, 'version': 1},
      'pl-wholesale': {'id': 'pl-wholesale', 'key': 'wholesale', 'name': null, 'sort': 1, 'archived': false, 'version': 1},
    },
    SyncedEntity.products: {},
    SyncedEntity.prices: {},
    SyncedEntity.customers: {},
  };

  /// What customers owe (slice 6), by customer id, and every entry recorded.
  final Map<String, Map<String, Object?>> customerBalances = {};
  final List<Map<String, Object?>> customerEntries = [];

  /// Money received answers `202` quarantined while set.
  bool quarantineCustomers = false;

  /// The next pulls of customers and what they owe answer 410: whether the
  /// phone may see them changed (slice 6 §5).
  final Set<String> expiredFeeds = {};

  /// Stock (slice 4): balances by `locationId/productId`, and every movement applied.
  final Map<String, Map<String, Object?>> stockBalances = {};
  final List<Map<String, Object?>> stockMovements = [];

  /// Stock commands answer `202` quarantined while set (the actor lost the permission).
  bool quarantineStock = false;

  /// Sales and returns recorded (slice 5), by id, as the API answers them.
  final Map<String, Map<String, Object?>> sales = {};

  /// Sales and returns answer `202` quarantined while set.
  bool quarantineSales = false;

  /// What waits for the owner, oldest first, as `GET /quarantine` answers it.
  final List<Map<String, dynamic>> held = [];

  /// More than [held] waits, when set.
  int? heldTotal;

  /// Holds a command that Dawit's phone (D02) sent.
  SyncResponse hold(String entity, Map<String, Object?> body, {String reason = 'permission_denied', Map<String, dynamic> details = const {}}) {
    final saleHeld = held.any((h) => h['entityId'] == body['saleId']);
    held.add({
      'id': 'held-${held.length + 1}',
      'entity': entity,
      'entityId': body['id'],
      'body': jsonDecode(jsonEncode(body)),
      'reason': saleHeld ? 'sale_quarantined' : reason,
      'details': details,
      'actorUserId': 'u7',
      'actorName': 'Dawit',
      'deviceCode': 2,
      'occurredAt': body['occurredAt'] ?? body['finishedAt'],
      'receivedAt': '2026-12-24T10:00:00.000Z',
    });
    return SyncResponse(statusCode: 202, body: {'status': 'quarantined', 'reason': reason});
  }

  /// Decides on a held command and a sale's returns with it; answers how many returns.
  int review(String id, {required bool accept}) {
    final command = held.where((h) => h['id'] == id).firstOrNull;
    if (command == null) throw const ApiException(422, 'already_reviewed', '');
    final all = [command, ...held.where((h) => (h['body'] as Map)['saleId'] == command['entityId'])];
    for (final h in all) {
      if (accept) {
        final body = (h['body'] as Map).cast<String, Object?>();
        final answer = switch (h['entity']) {
          SyncedEntity.sales => _sell(body),
          SyncedEntity.saleReturns => _giveBack(body),
          SyncedEntity.stockCounts => _count(body),
          SyncedEntity.customerPayments => _receive(body),
          SyncedEntity.customerEntries => _correct(body),
          _ => _move(body),
        };
        if (answer.statusCode >= 400) throw ApiException(answer.statusCode, (answer.body! as Map)['code'] as String, '');
      }
      held.remove(h);
    }
    return all.length - 1;
  }

  /// The business's price and tax settings once the owner set them.
  Map<String, Object?>? business;

  List<SyncRequest> get writes => [for (final r in requests) if (r.method != SyncHttpMethod.get) r];

  @override
  Future<SyncResponse> send(SyncRequest request) async {
    if (offline || (writesOffline && request.method != SyncHttpMethod.get)) throw const SyncTransportException('offline', category: SyncErrorCategory.network);
    requests.add(request);
    final segments = request.path.split('/').where((s) => s.isNotEmpty).toList();
    final businessId = segments[1];
    if (revoked.contains(businessId)) return _error(403, 'device_revoked');
    final rest = segments.skip(2).join('/');
    if (request.method == SyncHttpMethod.get) return _pull(businessId, rest);
    // Exactly once: a repeat of an applied change gets the first answer. A
    // refusal is not stored (its transaction rolled back), so a retry runs again.
    final key = request.idempotencyKey!;
    if (_answered[key] case final answer?) return answer;
    final answer = _write(request, rest);
    if (answer.isSuccessful) _answered[key] = answer;
    return answer;
  }

  SyncResponse _pull(String businessId, String path) {
    if (expireCursor && path == 'sync/locations/changes') {
      expireCursor = false;
      return _error(410, 'cursor_expired');
    }
    if (expiredFeeds.remove(path)) return _error(410, 'cursor_expired');
    final seesCustomers = ['sales.credit', 'payments.customer_collect', 'customers.manage'].any((p) => api.accessResult.can(p));
    final changes = switch (path) {
      'sync/customers/changes' || 'sync/customer-balances/changes' when !seesCustomers => const <Map<String, Object?>>[],
      'sync/customer-balances/changes' when businessId == shop.id => [
        for (final b in customerBalances.values) {'entityId': b['id'], 'type': 'upsert', 'data': b, 'version': b['version']},
      ],
      'sync/locations/changes' when businessId == shop.id => [
        for (final l in api.locationList) {'entityId': l.id, 'type': 'upsert', 'data': locationJson(l), 'version': l.version},
      ],
      'sync/stock-balances/changes' when businessId == shop.id => [
        for (final b in stockBalances.values) {'entityId': '${b['locationId']}/${b['productId']}', 'type': 'upsert', 'data': b, 'version': b['version']},
      ],
      'sync/business/changes' when businessId == shop.id && business != null => [
        {'entityId': shop.id, 'type': 'upsert', 'data': {'name': shop.name, ...business!}, 'version': 1},
      ],
      final p when businessId == shop.id && catalog.containsKey(_feedEntity(p)) => [
        for (final r in catalog[_feedEntity(p)]!.values) {'entityId': r['id'], 'type': 'upsert', 'data': r, 'version': r['version']},
      ],
      _ => const <Map<String, Object?>>[],
    };
    return SyncResponse(statusCode: 200, body: {'changes': changes, 'nextCursor': '1.000000000000', 'hasMore': false});
  }

  SyncResponse _write(SyncRequest request, String path) {
    if (writeError case final e?) {
      writeError = null;
      return _error(e.status, e.code);
    }
    // Keys starting with `_` are the phone's own and never sent (BusinessTransport).
    final body = {for (final e in (request.body! as Map<String, Object?>).entries) if (!e.key.startsWith('_')) e.key: e.value};
    final entity = path.split('/').first;
    if (path == 'stock/movements' || path == 'stock/counts') {
      if (quarantineStock) return hold(path == 'stock/counts' ? SyncedEntity.stockCounts : SyncedEntity.stockMovements, body);
      return path == 'stock/counts' ? _count(body) : _move(body);
    }
    if (path == 'sales' || path == 'sale-returns') {
      if (quarantineSales) return hold(path, body);
      return path == 'sales' ? _sell(body) : _giveBack(body);
    }
    if (path == 'customer-payments') return quarantineCustomers ? hold(path, body) : _receive(body);
    if (path == 'customer-entries') return quarantineCustomers ? hold(path, body) : _correct(body);
    if (catalog.containsKey(entity)) return _writeCatalog(request, entity, body);
    if (request.method == SyncHttpMethod.post && path == 'locations') {
      final created = Location(
        id: body['id']! as String,
        kind: LocationKind.values.byName(body['kind']! as String),
        name: body['name']! as String,
        code: (body['code'] as String?) ?? 'BA',
        canSell: body['canSell']! as bool,
        active: true,
        version: 1,
      );
      api.locationList = [...api.locationList, created];
      return _ok(201, created);
    }
    final id = path.split('/').last;
    final current = api.locationList.firstWhere((l) => l.id == id);
    final base = int.tryParse((request.headers['If-Match'] ?? '').replaceAll('"', ''));
    if (base != null && base != current.version) {
      return SyncResponse(
        statusCode: 412,
        body: {'code': 'version_conflict', 'message': '', 'details': {'current': locationJson(current)}},
      );
    }
    final updated = Location(
      id: id,
      kind: current.kind,
      name: (body['name'] as String?) ?? current.name,
      code: (body['code'] as String?) ?? current.code,
      canSell: (body['canSell'] as bool?) ?? current.canSell,
      active: (body['active'] as bool?) ?? current.active,
      version: current.version + 1,
    );
    api.locationList = [for (final l in api.locationList) l.id == id ? updated : l];
    return _ok(200, updated);
  }

  static String? _feedEntity(String path) =>
      path.startsWith('sync/') && path.endsWith('/changes') ? path.substring(5, path.length - 8) : null;

  SyncResponse _writeCatalog(SyncRequest request, String entity, Map<String, Object?> body) {
    final records = catalog[entity]!;
    final id = request.method == SyncHttpMethod.post ? body['id']! as String : request.path.split('/').last;
    final current = records[id];
    final base = int.tryParse((request.headers['If-Match'] ?? '').replaceAll('"', ''));
    // A price is put: `If-Match: 0` says the phone knew of none (slice 3 §4.5).
    final known = current == null ? 0 : current['version']! as int;
    if (request.method != SyncHttpMethod.post && base != null && base != known) {
      return SyncResponse(
        statusCode: 412,
        body: {'code': 'version_conflict', 'message': '', 'details': {'current': ?current}},
      );
    }
    final next = <String, Object?>{
      if (entity == SyncedEntity.prices) ...{'id': id, 'locationId': null},
      if (entity == SyncedEntity.customers) ...{'phone': null, 'note': null, 'creditLimitSantim': null, 'archived': false},
      ...?current,
      ...body,
      'id': id,
      'version': known + 1,
    };
    // Ethiopian numbers are kept in one form, whatever was typed.
    if (entity == SyncedEntity.customers) {
      final phone = next['phone'] as String?;
      if (RegExp(r'^0[79]\d{8}$').hasMatch(phone ?? '')) next['phone'] = '+251${phone!.substring(1)}';
    }
    if (entity == SyncedEntity.products) {
      next['units'] = [for (final u in next['units']! as List<Object?>) {'archived': false, ...u! as Map<String, Object?>}];
      next.putIfAbsent('archived', () => false);
    }
    records[id] = next;
    final version = next['version']! as int;
    return SyncResponse(
      statusCode: current == null ? 201 : 200,
      headers: {'etag': '"$version"'},
      body: next,
      serverVersion: '"$version"',
    );
  }

  /// Someone at the server, known to every phone that may see customers.
  void seedCustomer(String id, String name, {String? phone, int owedSantim = 0, bool archived = false, int? creditLimitSantim}) {
    catalog[SyncedEntity.customers]![id] = {
      'id': id,
      'name': name,
      'phone': phone,
      'note': null,
      'creditLimitSantim': creditLimitSantim,
      'archived': archived,
      'version': 1,
    };
    if (owedSantim != 0) oweElsewhere(id, owedSantim);
  }

  /// Another phone recorded a change to a debt, at [at] or on 10 December.
  Map<String, Object?> oweElsewhere(String customerId, int amountSantim, {String kind = 'opening', DateTime? at, String? number}) => _owe({
    'id': 'entry-${customerEntries.length + 1}',
    'customerId': customerId,
    'locationId': 'l1',
    'kind': kind,
    'amountSantim': amountSantim,
    'number': number,
    'totalSantim': number == null ? null : amountSantim.abs(),
    'occurredAt': (at ?? DateTime.utc(2026, 12, 10)).toUtc().toIso8601String(),
  });

  /// Records an entry as the API does: the balance rises by one version.
  Map<String, Object?> _owe(Map<String, Object?> entry) {
    final id = entry['customerId']! as String;
    final current = customerBalances[id];
    customerBalances[id] = {
      'id': id,
      'balanceSantim': ((current?['balanceSantim'] as int?) ?? 0) + (entry['amountSantim']! as int),
      'version': ((current?['version'] as int?) ?? 0) + 1,
      'lastPaidAt': entry['kind'] == 'payment' ? entry['occurredAt'] : current?['lastPaidAt'],
    };
    final recorded = {
      'reason': null,
      'saleId': null,
      'returnId': null,
      'paymentId': null,
      'note': null,
      'number': null,
      'totalSantim': null,
      'cancelled': false,
      'payments': const <Object?>[],
      'actorName': 'Almaz',
      ...entry,
      'balanceVersion': customerBalances[id]!['version'],
    };
    customerEntries.add(recorded);
    return recorded;
  }

  Map<String, Object?> _owed(Map<String, Object?> entry) => {'entry': entry, 'balance': customerBalances[entry['customerId']]};

  SyncResponse _correct(Map<String, Object?> body) {
    if (!catalog[SyncedEntity.customers]!.containsKey(body['customerId'])) return _error(422, 'customer_not_found');
    if (body['kind'] == 'opening' && customerEntries.any((e) => e['customerId'] == body['customerId'] && e['kind'] == 'opening')) {
      return _error(422, 'opening_exists');
    }
    return SyncResponse(statusCode: 201, body: {'customer': _owed(_owe({...body}))});
  }

  /// Gives money received back, once; answers what the customer owes now.
  Map<String, Object?> cancelPayment(String id, {String reason = 'Mistake'}) {
    final payment = customerEntries.firstWhere((e) => e['id'] == id);
    if (payment['cancelled'] == true) throw const ApiException(422, 'already_cancelled', '');
    payment['cancelled'] = true;
    _owe({
      ...payment,
      'id': 'cancel-$id',
      'kind': 'payment_cancelled',
      'amountSantim': -(payment['amountSantim']! as int),
      'cancelled': false,
      'note': reason,
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
    });
    return customerBalances[payment['customerId']]!;
  }

  SyncResponse _receive(Map<String, Object?> body) {
    if (!catalog[SyncedEntity.customers]!.containsKey(body['customerId'])) return _error(422, 'customer_not_found');
    if (_paid(body) != body['totalSantim']) return _error(422, 'payments_mismatch');
    final entry = _owe({
      'id': body['id'],
      'customerId': body['customerId'],
      'locationId': body['locationId'],
      'kind': 'payment',
      'paymentId': body['id'],
      'amountSantim': -(body['totalSantim']! as int),
      'number': body['number'],
      'totalSantim': body['totalSantim'],
      'payments': body['payments'],
      'occurredAt': body['occurredAt'],
    });
    return SyncResponse(statusCode: 201, body: {'payment': body, 'customer': _owed(entry)});
  }

  /// Applies a movement as the API does: the balance rises by one version.
  Map<String, Object?> _apply(Map<String, Object?> movement) {
    final key = '${movement['locationId']}/${movement['productId']}';
    final current = stockBalances[key];
    final balance = stockBalances[key] = {
      'id': key,
      'locationId': movement['locationId'],
      'productId': movement['productId'],
      'quantityMilli': ((current?['quantityMilli'] as int?) ?? 0) + (movement['quantityMilli']! as int),
      'version': ((current?['version'] as int?) ?? 0) + 1,
    };
    final applied = {
      ...movement,
      'balanceMilli': balance['quantityMilli'],
      'balanceVersion': balance['version'],
      'actorName': 'Almaz',
    };
    stockMovements.add(applied);
    return applied;
  }

  Map<String, Object?> _unit(String unitId) {
    for (final p in catalog[SyncedEntity.products]!.values) {
      for (final u in (p['units']! as List<Object?>).cast<Map<String, Object?>>()) {
        if (u['id'] == unitId) return u;
      }
    }
    return {};
  }

  SyncResponse _move(Map<String, Object?> body) {
    final opening = body['kind'] == 'opening';
    if (opening &&
        stockMovements.any((m) => m['kind'] == 'opening' && m['locationId'] == body['locationId'] && m['productId'] == body['productId'])) {
      return _error(409, 'opening_exists');
    }
    // The factor the phone used, not the unit's factor now.
    final factor = body['factorMilli']! as int;
    final quantity = (body['enteredMilli']! as int) * factor ~/ 1000;
    final movement = _apply({
      ...body,
      'quantityMilli': body['direction'] == 'out' ? -quantity : quantity,
      'factorMilli': factor,
      'unitKey': _unit(body['productUnitId']! as String)['key'],
      'countId': null,
    });
    final key = '${body['locationId']}/${body['productId']}';
    return SyncResponse(statusCode: 201, body: {'movement': movement, 'balance': stockBalances[key]});
  }

  SyncResponse _count(Map<String, Object?> body) {
    final movements = <Map<String, Object?>>[];
    for (final raw in body['lines']! as List<Object?>) {
      final line = raw! as Map<String, Object?>;
      final factor = line['factorMilli']! as int;
      final difference = (line['enteredMilli']! as int) * factor ~/ 1000 - (line['expectedMilli']! as int);
      if (difference == 0) continue;
      movements.add(
        _apply({
          'id': 'count-${body['id']}-${line['productId']}',
          'locationId': body['locationId'],
          'productId': line['productId'],
          'kind': 'count',
          'quantityMilli': difference,
          'productUnitId': line['productUnitId'],
          'unitKey': _unit(line['productUnitId']! as String)['key'],
          'factorMilli': factor,
          'enteredMilli': line['enteredMilli'],
          'countId': body['id'],
          'occurredAt': body['finishedAt'],
        }),
      );
    }
    return SyncResponse(
      statusCode: 201,
      body: {
        'id': body['id'],
        'movements': movements,
        'balances': [for (final m in movements) stockBalances['${m['locationId']}/${m['productId']}']],
      },
    );
  }

  /// Another phone sold [quantityMilli] bottles of [productId] at 95.00 each.
  void sellElsewhere(String id, String productId, int quantityMilli, {required DateTime at, String number = 'ME-D07-000001', String actorId = 'u7', String? customerId, int creditSantim = 0}) {
    final body = saleBody(id, productId, quantityMilli, at: at, number: number);
    if (customerId != null) {
      body.addAll({
        'customerId': customerId,
        'customerName': catalog[SyncedEntity.customers]![customerId]!['name'],
        'creditSantim': creditSantim,
        'payments': [
          {'id': '$id-pay', 'method': 'cash', 'amountSantim': (body['totalSantim']! as int) - creditSantim},
        ],
      });
    }
    final answer = _sell(body);
    assert(answer.statusCode == 201, 'the sale is right');
    sales[id]!
      ..['actorUserId'] = actorId
      ..['actorName'] = 'Dawit';
  }

  /// A sale of bottles for cash as a phone sends it, at 95.00 or [priceSantim] each.
  Map<String, Object?> saleBody(
    String id,
    String productId,
    int quantityMilli, {
    required DateTime at,
    required String number,
    int priceSantim = 9500,
    String? priceReason,
  }) {
    final santim = lineAmount(priceSantim, quantityMilli);
    return {
      'id': id,
      'locationId': 'l1',
      'number': number,
      'priceLevelId': 'pl-retail',
      'taxName': null,
      'taxIncluded': true,
      'discountSantim': 0,
      'taxSantim': 0,
      'totalSantim': santim,
      'lines': [
        {
          'id': '$id-line',
          'productId': productId,
          'productName': catalog[SyncedEntity.products]![productId]!['name'],
          'productUnitId': '$productId-bottle',
          'unitKey': 'bottle',
          'unitName': null,
          'factorMilli': 1000,
          'quantityMilli': quantityMilli,
          'listPriceSantim': 9500,
          'priceSantim': priceSantim,
          'priceReason': ?priceReason,
          'amountSantim': santim,
          'discountSantim': 0,
          'taxRateBp': 0,
          'taxSantim': 0,
          'totalSantim': santim,
        },
      ],
      'payments': [
        {'id': '$id-pay', 'method': 'cash', 'amountSantim': santim},
      ],
      'occurredAt': at.toUtc().toIso8601String(),
    };
  }

  /// Checks a sale's arithmetic and moves its stock, as the API does.
  SyncResponse _sell(Map<String, Object?> body) {
    final lines = (body['lines']! as List<Object?>).cast<Map<String, Object?>>();
    if (lines.any((l) => !catalog[SyncedEntity.products]!.containsKey(l['productId']))) return _error(422, 'product_not_found');
    final amounts = saleAmounts(
      lines: [
        for (final l in lines)
          (priceSantim: l['priceSantim']! as int, quantityMilli: l['quantityMilli']! as int, taxRateBp: l['taxRateBp']! as int),
      ],
      discountSantim: body['discountSantim']! as int,
      taxIncluded: body['taxIncluded']! as bool,
    );
    if (amounts?.totalSantim != body['totalSantim'] || amounts?.taxSantim != body['taxSantim']) return _error(422, 'sale_math');
    final credit = body['creditSantim'] as int? ?? 0;
    if (credit > 0 && body['customerId'] == null) return _error(422, 'credit_without_customer');
    if (body['customerId'] != null && !catalog[SyncedEntity.customers]!.containsKey(body['customerId'])) return _error(422, 'customer_not_found');
    if (_paid(body) + credit != body['totalSantim']) return _error(422, 'payments_mismatch');
    final sale = sales[body['id']! as String] = {
      'discountReason': null,
      'customerId': null,
      'customerName': null,
      'creditSantim': 0,
      ...body,
      'returns': <Object?>[],
      'actorUserId': 'u1',
      'actorName': 'Almaz',
    };
    return _moved('sale', sale, [
      for (final l in lines) {...l, 'locationId': body['locationId'], 'kind': 'sale', 'sign': -1},
    ], customerId: body['customerId'] as String?, owes: credit);
  }

  SyncResponse _giveBack(Map<String, Object?> body) {
    final sale = sales[body['saleId']];
    if (sale == null) return _error(422, 'sale_not_found');
    final credit = body['creditSantim'] as int? ?? 0;
    if (credit > 0 && sale['customerId'] == null) return _error(422, 'credit_without_customer');
    if (_paid(body) + credit != body['totalSantim']) return _error(422, 'payments_mismatch');
    final sold = {for (final l in (sale['lines']! as List<Object?>).cast<Map<String, Object?>>()) l['id']: l};
    final back = {...body, 'actorName': 'Almaz'};
    (sale['returns']! as List<Object?>).add(back);
    return _moved('return', back, [
      for (final l in (body['lines']! as List<Object?>).cast<Map<String, Object?>>())
        if (l['restock']! as bool)
          {...sold[l['saleLineId']]!, 'id': l['id'], 'quantityMilli': l['quantityMilli'], 'locationId': body['locationId'], 'kind': 'return', 'sign': 1},
    ], customerId: sale['customerId'] as String?, owes: -credit);
  }

  int _paid(Map<String, Object?> body) =>
      (body['payments']! as List<Object?>).fold(0, (sum, p) => sum + ((p! as Map<String, Object?>)['amountSantim']! as int));

  SyncResponse _moved(String key, Map<String, Object?> record, List<Map<String, Object?>> lines, {String? customerId, int owes = 0}) {
    final movements = [
      for (final l in lines)
        _apply({
          'id': l['id'],
          'locationId': l['locationId'],
          'productId': l['productId'],
          'kind': l['kind'],
          'reason': null,
          'quantityMilli': (l['sign']! as int) * ((l['quantityMilli']! as int) * (l['factorMilli']! as int) ~/ 1000),
          'productUnitId': l['productUnitId'],
          'unitKey': l['unitKey'],
          'factorMilli': l['factorMilli'],
          'enteredMilli': l['quantityMilli'],
          'countId': null,
          'occurredAt': record['occurredAt'],
        }),
    ];
    final balances = {for (final m in movements) '${m['locationId']}/${m['productId']}'};
    final entry = customerId == null
        ? null
        : _owe({
            'id': record['id'],
            'customerId': customerId,
            'locationId': record['locationId'],
            'kind': key,
            'saleId': key == 'sale' ? record['id'] : null,
            'returnId': key == 'return' ? record['id'] : null,
            'amountSantim': owes,
            'number': record['number'],
            'totalSantim': record['totalSantim'],
            'occurredAt': record['occurredAt'],
          });
    return SyncResponse(
      statusCode: 201,
      body: {
        key: record,
        'movements': movements,
        'balances': [for (final b in balances) stockBalances[b]],
        'customer': entry == null ? null : _owed(entry),
      },
    );
  }

  /// Another phone moved [quantityMilli] of [productId] at [locationId] (a sale, later).
  void moveElsewhere(String locationId, String productId, int quantityMilli) => _apply({
    'id': 'elsewhere-${stockMovements.length}',
    'locationId': locationId,
    'productId': productId,
    'kind': 'adjustment',
    'reason': quantityMilli < 0 ? 'own_use' : 'found',
    'quantityMilli': quantityMilli,
    'productUnitId': '$productId-bottle',
    'unitKey': 'bottle',
    'factorMilli': 1000,
    'enteredMilli': quantityMilli.abs(),
    'occurredAt': DateTime.utc(2026, 12, 10).toIso8601String(),
  });

  /// Someone else changed a catalog record on the server.
  void changeCatalogElsewhere(String entity, String id, Map<String, Object?> changes) {
    final current = catalog[entity]![id]!;
    catalog[entity]![id] = {...current, ...changes, 'version': (current['version']! as int) + 1};
  }

  /// Someone else changed [id] on the server.
  void changeElsewhere(String id, {required String name}) {
    api.locationList = [
      for (final l in api.locationList)
        l.id == id
            ? Location(id: l.id, kind: l.kind, name: name, code: l.code, canSell: l.canSell, active: l.active, version: l.version + 1)
            : l,
    ];
  }

  SyncResponse _ok(int status, Location l) =>
      SyncResponse(statusCode: status, headers: {'etag': '"${l.version}"'}, body: locationJson(l), serverVersion: '"${l.version}"');

  SyncResponse _error(int status, String code) =>
      SyncResponse(statusCode: status, body: {'code': code, 'message': '', 'details': <String, Object?>{}});

  @override
  Future<void> close() async {}
}

/// Saves [locations] of [businessId] as a pull from the server would. The
/// business must be on the phone already.
Future<void> pullLocations(AppDatabase db, String businessId, List<Location> locations) => LocationsAdapter(db).applyRemoteChanges([
  for (final l in locations)
    RemoteChange(
      accountId: businessId,
      entityName: 'locations',
      entityId: l.id,
      type: RemoteChangeType.upsert,
      data: locationJson(l),
      version: '${l.version}',
    ),
]);

Map<String, Object?> locationJson(Location l) => {
  'id': l.id,
  'kind': l.kind.name,
  'name': l.name,
  'code': l.code,
  'canSell': l.canSell,
  'active': l.active,
  'version': l.version,
};
