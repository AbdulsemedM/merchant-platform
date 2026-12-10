import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';
import 'package:stock_mobile/app/session/session_providers.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/auth/session_store.dart';

import 'api_client_test.dart' show FakeServer, json, session, user;
import 'test_app.dart' show memoryDatabase, testVault;

/// Refresh tokens rotate, and reusing an old one signs the person out
/// everywhere (ADR 0004). Whoever holds tokens must always use the newest.
void main() {
  late FakeServer server;
  var refreshedWith = <String>[];
  var validAccess = '';

  /// `/me` accepts only [validAccess]; `/auth/refresh` rotates `r<n>` → `a<n+1>`/`r<n+1>` and refuses a reused token.
  ResponseBody rotating(RequestOptions r) {
    if (r.path == '/auth/refresh') {
      final token = (r.data as Map<String, dynamic>)['refreshToken'] as String;
      if (refreshedWith.contains(token)) return json(401, {'code': 'invalid_refresh_token', 'message': 'reused'});
      refreshedWith.add(token);
      final n = int.parse(token.substring(1)) + 1;
      validAccess = 'a$n';
      return json(200, {'accessToken': 'a$n', 'expiresIn': 900, 'refreshToken': 'r$n'});
    }
    return r.headers['Authorization'] == 'Bearer $validAccess'
        ? json(200, user.toJson())
        : json(401, {'code': 'unauthorized', 'message': 'expired'});
  }

  Future<ProviderContainer> start() async {
    refreshedWith = [];
    validAccess = 'none';
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    server = FakeServer(rotating);
    final store = InMemorySessionStore([session('stale', 'r0')]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionStoreProvider.overrideWithValue(store),
        pinVaultProvider.overrideWithValue(testVault()),
        appDatabaseProvider.overrideWithValue(memoryDatabase()),
        startupAccountsProvider.overrideWithValue(StartupAccounts(sessions: [store.sessions['u1']!], withPin: const {'u1'})),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            baseUrl: 'http://api.test',
            store: store,
            dio: Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server,
            onSessionExpired: (id) => ref.read(accountsProvider.notifier).expired(id),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('locking and unlocking keeps the tokens a refresh rotated', () async {
    final container = await start();
    final accounts = container.read(accountsProvider.notifier);
    final api = container.read(apiClientProvider);

    accounts.unlock('u1');
    await api.me(); // a0 is stale: refreshes with r0 → a1/r1
    accounts.lock();
    accounts.unlock('u1');
    validAccess = 'none'; // a1 expires
    await api.me();

    expect(refreshedWith, ['r0', 'r1'], reason: 'the second refresh must use r1, not the rotated r0');
    expect(container.read(accountsProvider).sessions.keys, ['u1'], reason: 'reusing r0 would have signed Almaz out');
  });

  test('two callers refreshing the same person at once refresh once', () async {
    final container = await start();
    container.read(accountsProvider.notifier).unlock('u1');
    final api = container.read(apiClientProvider);
    final results = await Future.wait([api.refreshSession('u1', sentWith: 'stale'), api.refreshSession('u1', sentWith: 'stale')]);
    expect(refreshedWith, ['r0']);
    expect(results.map((s) => s?.tokens.refreshToken), ['r1', 'r1']);
    // A caller that sent the old token after the refresh finished gets the new session without another refresh.
    expect((await api.refreshSession('u1', sentWith: 'stale'))?.tokens.accessToken, 'a1');
    expect(refreshedWith, ['r0']);
  });
}
