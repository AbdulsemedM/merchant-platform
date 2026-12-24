import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/models.dart';
import '../../core/auth/biometrics.dart';
import '../../core/auth/device_id.dart';
import '../../core/auth/pin_vault.dart';
import '../../core/auth/session_store.dart';
import '../../core/db/app_database.dart';
import '../../core/db/identity_cache.dart';
import '../localization/app_settings.dart';
import 'sync_providers.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SecureSessionStore());
final pinVaultProvider = Provider<PinVault>((ref) => PinVault());
final biometricsProvider = Provider<Biometrics>((ref) => DeviceBiometrics());

/// The app's SQLite database. Tests override it with an in-memory one.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

/// The offline copy of businesses, locations and access (slice 1 spec §8).
final identityCacheProvider = Provider<IdentityCache>((ref) => IdentityCache(ref.watch(appDatabaseProvider)));

/// What bootstrap read from secure storage before the first frame.
@immutable
class StartupAccounts {
  const StartupAccounts({this.sessions = const [], this.withPin = const {}});

  final List<Session> sessions;

  /// Users who have set a PIN on this device.
  final Set<String> withPin;
}

final startupAccountsProvider = Provider<StartupAccounts>((ref) => const StartupAccounts());

final deviceIdProvider = Provider<String>((ref) => deviceId(ref.read(sharedPreferencesProvider)));

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: apiBaseUrl,
    store: ref.read(sessionStoreProvider),
    // The server refused this person's refresh token: they must sign in again.
    onSessionExpired: (userId) => ref.read(accountsProvider.notifier).expired(userId),
  );
});

/// Everyone signed in on this device, and who is using the app right now.
@immutable
class DeviceAccounts {
  const DeviceAccounts({this.sessions = const {}, this.withPin = const {}, this.activeUserId});

  final Map<String, Session> sessions;
  final Set<String> withPin;

  /// Null while the app is locked (or nobody is signed in).
  final String? activeUserId;

  Session? get active => activeUserId == null ? null : sessions[activeUserId];

  /// People who can unlock from the lock screen.
  List<Session> get lockable => [for (final s in sessions.values) if (withPin.contains(s.user.id)) s];

  DeviceAccounts copyWith({Map<String, Session>? sessions, Set<String>? withPin, String? Function()? activeUserId}) =>
      DeviceAccounts(
        sessions: sessions ?? this.sessions,
        withPin: withPin ?? this.withPin,
        activeUserId: activeUserId != null ? activeUserId() : this.activeUserId,
      );
}

final accountsProvider = NotifierProvider<AccountsController, DeviceAccounts>(AccountsController.new);

class AccountsController extends Notifier<DeviceAccounts> {
  ApiClient get _api => ref.read(apiClientProvider);
  SessionStore get _store => ref.read(sessionStoreProvider);
  PinVault get _pins => ref.read(pinVaultProvider);

  @override
  DeviceAccounts build() {
    final startup = ref.read(startupAccountsProvider);
    final sessions = {for (final s in startup.sessions) s.user.id: s};
    // Opening the app starts locked. The exception is one person still in
    // onboarding (no PIN yet): they continue where they left off.
    final withoutPin = sessions.keys.where((id) => !startup.withPin.contains(id)).toList();
    final resume = sessions.length == 1 && withoutPin.length == 1 ? withoutPin.single : null;
    for (final s in sessions.values) {
      _api.remember(s);
    }
    if (resume != null) _api.activate(resume);
    return DeviceAccounts(sessions: sessions, withPin: startup.withPin, activeUserId: resume);
  }

  /// After email/phone sign-in: the person is added (or refreshed) and becomes active.
  Future<void> signedIn(SignInResult result) async {
    final session = Session(tokens: result.tokens, user: result.user);
    await _store.write(session);
    _activate(session, {...state.sessions, session.user.id: session});
  }

  /// After the right PIN on the lock screen. The client keeps the newest tokens; ours may be older.
  void unlock(String userId) {
    final session = state.sessions[userId];
    if (session == null) return;
    _api.activate(userId, fallback: session);
    state = state.copyWith(activeUserId: () => userId);
  }

  void lock() {
    if (state.active == null || !state.withPin.contains(state.activeUserId)) return;
    _api.session = null;
    state = state.copyWith(activeUserId: () => null);
  }

  Future<void> pinSet(String userId, String pin) async {
    await _pins.setPin(userId, pin);
    // Changing an existing PIN changes nothing here; a new state would make
    // the router re-run its redirect and restore the page being closed.
    if (!state.withPin.contains(userId)) state = state.copyWith(withPin: {...state.withPin, userId});
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    final user = await _api.updateMe(name: name, phone: phone);
    // The client's copy has the latest tokens (refreshes rotate them).
    final session = (_api.session ?? state.active!).copyWith(user: user);
    await _store.write(session);
    _activate(session, {...state.sessions, user.id: session});
  }

  /// Signs the active person out of this device: their session, PIN and choices go.
  Future<void> signOut() async {
    final userId = state.activeUserId;
    if (userId == null) return;
    try {
      await _api.logout();
    } on Exception {
      // Offline: the server session expires on its own; local sign-out still happens.
    }
    await forget(userId);
  }

  /// Too many wrong PINs, "forgot PIN", or a refused refresh token.
  Future<void> forget(String userId) async {
    await _store.remove(userId);
    await _pins.remove(userId);
    await clearUserPrefs(ref, userId);
    await ref.read(identityCacheProvider).forgetUser(userId);
    _api.forgetSession(userId);
    state = DeviceAccounts(
      sessions: {...state.sessions}..remove(userId),
      withPin: {...state.withPin}..remove(userId),
      activeUserId: state.activeUserId == userId ? null : state.activeUserId,
    );
  }

  void expired(String userId) => forget(userId);

  void _activate(Session session, Map<String, Session> sessions) {
    _api.session = session;
    state = state.copyWith(sessions: sessions, activeUserId: () => session.user.id);
  }
}

/// The person using the app right now, or null while locked.
final sessionProvider = Provider<Session?>((ref) => ref.watch(accountsProvider).active);

/// Removes what the app remembers for [userId] (selected business, cached access).
Future<void> clearUserPrefs(Ref ref, String userId) async {
  final prefs = ref.read(sharedPreferencesProvider);
  for (final key in prefs.getKeys().where((k) => k.endsWith('.$userId') || k.contains('.$userId.')).toList()) {
    await prefs.remove(key);
  }
}

/// The business the active person is working in, remembered per person.
final selectedBusinessProvider = NotifierProvider<SelectedBusinessController, BusinessSummary?>(
  SelectedBusinessController.new,
);

class SelectedBusinessController extends Notifier<BusinessSummary?> {
  String? get _userId => ref.read(accountsProvider).activeUserId;
  String _key(String userId) => 'business.selected.$userId';

  @override
  BusinessSummary? build() {
    final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
    if (userId == null) return null;
    final raw = ref.read(sharedPreferencesProvider).getString(_key(userId));
    if (raw == null) return null;
    try {
      return BusinessSummary.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> select(BusinessSummary business) async {
    final userId = _userId;
    if (userId == null) return;
    state = business;
    await ref.read(sharedPreferencesProvider).setString(_key(userId), jsonEncode(business.toJson()));
  }

  Future<void> clear() async {
    final userId = _userId;
    state = null;
    if (userId != null) await ref.read(sharedPreferencesProvider).remove(_key(userId));
  }
}

/// Why the app left a business on its own (access removed, device revoked).
final businessNoticeProvider = NotifierProvider<BusinessNotice, ({String business, String code})?>(BusinessNotice.new);

class BusinessNotice extends Notifier<({String business, String code})?> {
  @override
  ({String business, String code})? build() => null;

  void show(String business, String code) => state = (business: business, code: code);
  void dismiss() => state = null;
}

/// The active person's access in the selected business: fresh from the API
/// when online, the cached copy when not. If the server says the person or
/// this device no longer belongs, that local data is dropped (slice 1 spec
/// §4.9–4.10). Locations are not fetched here: they arrive through sync.
final accessProvider = FutureProvider<BusinessAccess?>((ref) async {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final business = ref.watch(selectedBusinessProvider);
  if (userId == null || business == null) return null;
  final cache = ref.read(identityCacheProvider);
  try {
    final access = await ref.read(apiClientProvider).access(business.id);
    await cache.saveAccess(userId, business, access);
    return access;
  } on NetworkException {
    return cache.access(userId, business.id);
  } on ApiException catch (e) {
    switch (e.code) {
      case 'device_revoked':
        // Its unsent changes go too (slice 2 spec §4.14).
        await removedFromBusiness(ref, business.id);
        return null;
      case 'access_removed' || 'business_not_found':
        await cache.removeMembership(userId, business.id);
      default:
        rethrow;
    }
    ref.read(businessNoticeProvider.notifier).show(business.name, e.code);
    await ref.read(selectedBusinessProvider.notifier).clear();
    return null;
  }
});

/// What the active person may do, as far as this phone knows: [accessProvider]'s
/// answer, and until it comes, or when it fails, the copy saved here. So a
/// slow connection doesn't hold up a sale. Never someone else's: while the
/// answer for a new person loads, [accessProvider] still has the last one's.
final knownAccessProvider = Provider<BusinessAccess?>((ref) {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final businessId = ref.watch(selectedBusinessProvider.select((b) => b?.id));
  if (userId == null || businessId == null) return null;
  final saved = ref.watch(_savedAccessProvider((userId: userId, businessId: businessId)));
  final fresh = ref.watch(accessProvider);
  return fresh.isLoading || fresh.hasError ? saved.value : fresh.value;
});

final _savedAccessProvider = StreamProvider.autoDispose.family<BusinessAccess?, ({String userId, String businessId})>(
  (ref, k) => ref.read(identityCacheProvider).watchAccess(k.userId, k.businessId),
);

/// How long without a touch before the app locks: the selected business's
/// setting (from access, saved for offline), 5 minutes until it is known.
final lockAfterProvider = Provider<Duration>(
  (ref) => Duration(minutes: ref.watch(accessProvider.select((a) => a.value?.lockAfterMinutes)) ?? 5),
);
