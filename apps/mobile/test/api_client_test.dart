import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/session_store.dart';

/// Answers requests from a handler, recording what was sent.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handle);

  final ResponseBody Function(RequestOptions request) handle;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(int status, Map<String, dynamic> body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

const user = UserProfile(id: 'u1', email: 'a@example.com', name: 'Almaz', language: 'am');
Session session(String access, String refresh) =>
    Session(tokens: Tokens(accessToken: access, refreshToken: refresh), user: user);

void main() {
  late FakeServer server;
  late InMemorySessionStore store;
  late ApiClient api;
  var expired = 0;
  var refreshes = 0;

  ApiClient build(ResponseBody Function(RequestOptions) handle) {
    server = FakeServer(handle);
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server;
    final refreshDio = Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server;
    store = InMemorySessionStore([session('old-access', 'old-refresh')]);
    return ApiClient(baseUrl: 'http://api.test', store: store, dio: dio, refreshDio: refreshDio, onSessionExpired: (_) => expired++)
      ..session = store.sessions['u1'];
  }

  setUp(() {
    expired = 0;
    refreshes = 0;
  });

  /// `/me` accepts only `new-access`; `/auth/refresh` rotates once.
  ResponseBody rotatingServer(RequestOptions r) {
    if (r.path == '/auth/refresh') {
      refreshes++;
      final body = r.data as Map<String, dynamic>;
      return body['refreshToken'] == 'old-refresh'
          ? json(200, {'accessToken': 'new-access', 'expiresIn': 900, 'refreshToken': 'new-refresh'})
          : json(401, {'code': 'invalid_refresh_token', 'message': 'Sign in again.'});
    }
    return r.headers['Authorization'] == 'Bearer new-access'
        ? json(200, user.toJson())
        : json(401, {'code': 'unauthorized', 'message': 'expired'});
  }

  test('refreshes an expired access token once, retries, and stores the new tokens', () async {
    api = build(rotatingServer);
    final me = await api.me();
    expect(me.name, 'Almaz');
    expect(refreshes, 1);
    expect(store.sessions['u1']!.tokens.refreshToken, 'new-refresh');
    expect(api.session!.tokens.accessToken, 'new-access');
  });

  test('never refreshes twice for requests that fail together', () async {
    api = build(rotatingServer);
    final results = await Future.wait([api.me(), api.me(), api.me()]);
    expect(results, hasLength(3));
    expect(refreshes, 1, reason: 'a second refresh would reuse a rotated token and sign everyone out');
  });

  test('signs out when the refresh token is refused', () async {
    api = build((r) => r.path == '/auth/refresh'
        ? json(401, {'code': 'invalid_refresh_token', 'message': 'Sign in again.'})
        : json(401, {'code': 'unauthorized', 'message': 'expired'}));
    await expectLater(api.me(), throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)));
    expect(expired, 1);
    expect(store.sessions, isEmpty);
    expect(api.session, isNull);
  });

  test('maps error bodies and missing connections', () async {
    api = build((r) => json(400, {'code': 'code_invalid', 'message': 'no', 'details': {'attemptsLeft': 3}}));
    await expectLater(
      api.verifyCode(challengeId: 'c', code: '000000', deviceId: 'd', language: 'am'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'code_invalid').having((e) => e.details['attemptsLeft'], 'left', 3)),
    );

    api = build((r) => throw DioException.connectionError(requestOptions: r, reason: 'offline'));
    await expectLater(api.me(), throwsA(isA<NetworkException>()));
  });

  test('does not send a bearer token to the sign-in endpoints', () async {
    api = build((r) => json(202, {'challengeId': 'c', 'expiresIn': 600, 'resendAfter': 60}));
    await api.startSignIn('0911000000', 'om');
    expect(server.requests.single.headers['Authorization'], isNull);
    expect(server.requests.single.data, {'identifier': '0911000000', 'language': 'om'});
  });
}
