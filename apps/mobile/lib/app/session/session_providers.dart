import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/auth/device_id.dart';
import '../../core/auth/session_store.dart';
import '../localization/app_settings.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SecureSessionStore());

/// The session read from secure storage at startup (overridden in bootstrap).
final initialSessionProvider = Provider<Session?>((ref) => null);

final deviceIdProvider = Provider<String>((ref) => deviceId(ref.read(sharedPreferencesProvider)));

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    baseUrl: apiBaseUrl,
    store: ref.read(sessionStoreProvider),
    // The refresh token was rejected: back to sign-in.
    onSessionExpired: () => ref.read(sessionProvider.notifier).expired(),
  );
  client.session = ref.read(initialSessionProvider);
  return client;
});

/// Who is signed in on this device, or null.
final sessionProvider = NotifierProvider<SessionController, Session?>(SessionController.new);

class SessionController extends Notifier<Session?> {
  @override
  Session? build() => ref.read(initialSessionProvider);

  ApiClient get _api => ref.read(apiClientProvider);
  SessionStore get _store => ref.read(sessionStoreProvider);

  Future<void> signedIn(SignInResult result) async {
    final session = Session(tokens: result.tokens, user: result.user);
    await _store.write(session);
    _api.session = session;
    state = session;
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    final user = await _api.updateMe(name: name, phone: phone);
    // The client's copy has the latest tokens (refreshes rotate them).
    final session = (_api.session ?? state!).copyWith(user: user);
    _api.session = session;
    await _store.write(session);
    state = session;
  }

  Future<void> signOut() async {
    try {
      await _api.logout();
    } on Exception {
      // Offline: the server session expires on its own; local sign-out still happens.
    }
    await _clear();
  }

  /// The server refused the refresh token (revoked, expired or reused).
  void expired() => _clear();

  Future<void> _clear() async {
    await _store.clear();
    _api.session = null;
    await ref.read(selectedBusinessProvider.notifier).clear();
    state = null;
  }
}

/// The business the app is working in, remembered across restarts.
final selectedBusinessProvider = NotifierProvider<SelectedBusinessController, BusinessSummary?>(
  SelectedBusinessController.new,
);

class SelectedBusinessController extends Notifier<BusinessSummary?> {
  static const _key = 'business.selected';

  @override
  BusinessSummary? build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return null;
    try {
      return BusinessSummary.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> select(BusinessSummary business) async {
    state = business;
    await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(business.toJson()));
  }

  Future<void> clear() async {
    state = null;
    await ref.read(sharedPreferencesProvider).remove(_key);
  }
}
