import 'package:dio/dio.dart';

import '../auth/session_store.dart';
import 'api_error.dart';
import 'models.dart';

/// The API base URL: `--dart-define=API_URL=…`. Defaults to the host's
/// localhost as seen from the Android emulator.
const apiBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

/// Typed calls for the slice 1 endpoints (packages/api-contract/openapi.json).
///
/// Holds the current session's tokens. On a 401 it refreshes once and
/// retries; refreshes are queued so two never run at the same time (reusing
/// a rotated refresh token would sign the person out everywhere). If the
/// refresh fails, [onSessionExpired] runs.
class ApiClient {
  ApiClient({required String baseUrl, required this.store, this.onSessionExpired, Dio? dio, Dio? refreshDio})
    : _dio = dio ?? Dio(_options(baseUrl)),
      _refreshDio = refreshDio ?? Dio(_options(baseUrl)) {
    _dio.interceptors.add(QueuedInterceptorsWrapper(onRequest: _onRequest, onError: _onError));
  }

  final SessionStore store;
  /// Called with the user whose refresh token the server refused.
  final void Function(String userId)? onSessionExpired;
  final Dio _dio;
  final Dio _refreshDio;
  /// The session the client signs requests with; set after sign-in and at
  /// startup. It holds the live tokens: refreshes rotate them here.
  Session? session;

  static BaseOptions _options(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    contentType: Headers.jsonContentType,
  );



  // ---- Sign-in ----

  Future<Challenge> startSignIn(String identifier, String language) async =>
      Challenge.fromJson(await _post('/auth/code/start', {'identifier': identifier, 'language': language}));

  Future<SignInResult> verifyCode({
    required String challengeId,
    required String code,
    required String deviceId,
    required String language,
  }) async {
    final json = await _post('/auth/code/verify', {
      'challengeId': challengeId,
      'code': code,
      'device': {'id': deviceId},
      'language': language,
    });
    return SignInResult(
      tokens: Tokens(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String),
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      isNewUser: json['isNewUser'] as bool,
    );
  }

  Future<void> logout() async {
    final refreshToken = session?.tokens.refreshToken;
    if (refreshToken != null) await _post('/auth/logout', {'refreshToken': refreshToken});
  }

  // ---- Profile ----

  Future<UserProfile> me() async => UserProfile.fromJson(await _get('/me'));

  /// Only the given fields change. Pass an empty [phone] to remove it.
  Future<UserProfile> updateMe({String? name, String? phone, String? language}) async {
    final body = <String, dynamic>{
      'name': ?name,
      if (phone != null) 'phone': phone.isEmpty ? null : phone,
      'language': ?language,
    };
    return UserProfile.fromJson(await _send('PATCH', '/me', body));
  }

  // ---- Businesses ----

  Future<MyBusinesses> myBusinesses() async => MyBusinesses.fromJson(await _get('/me/businesses'));

  Future<BusinessSummary> createBusiness({
    required String id,
    required String name,
    String? phone,
    BusinessType? type,
    required String firstLocationId,
    required String firstLocationName,
  }) async {
    final json = await _post('/businesses', {
      'id': id,
      'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'type': ?type?.wire,
      'firstLocation': {'id': firstLocationId, 'name': firstLocationName},
    });
    return BusinessSummary.fromJson(json);
  }

  Future<BusinessSummary> acceptInvitation(String membershipId) async {
    final json = await _post('/invitations/$membershipId/accept', null);
    return BusinessSummary.fromJson(json['business'] as Map<String, dynamic>);
  }

  /// The caller's roles, permissions per location and device code in a business.
  Future<BusinessAccess> access(String businessId) async => BusinessAccess.fromJson(await _get('/businesses/$businessId/access'));

  /// Owners only: the minutes without a touch before the app locks (1 to 60).
  Future<void> setLockAfter(String businessId, int minutes) =>
      _send('PATCH', '/businesses/$businessId', {'lockAfterMinutes': minutes});

  // ---- Locations ----

  Future<List<Location>> locations(String businessId) async =>
      [for (final l in await _getList('/businesses/$businessId/locations')) Location.fromJson(l)];

  /// [code] is suggested by the server from the name when omitted.
  Future<Location> createLocation(
    String businessId, {
    required String id,
    required LocationKind kind,
    required String name,
    String? code,
    bool? canSell,
  }) async => Location.fromJson(
    await _post('/businesses/$businessId/locations', {
      'id': id,
      'kind': kind.name,
      'name': name,
      if (code != null && code.isNotEmpty) 'code': code,
      'canSell': ?canSell,
    }),
  );

  /// Only the given fields change; refused with `version_conflict` if someone changed it since [version].
  Future<Location> updateLocation(
    String businessId,
    String locationId, {
    required int version,
    String? name,
    String? code,
    bool? canSell,
    bool? active,
  }) async => Location.fromJson(
    await _send('PATCH', '/businesses/$businessId/locations/$locationId', {
      'version': version,
      'name': ?name,
      'code': ?code,
      'canSell': ?canSell,
      'active': ?active,
    }),
  );

  // ---- Members ----

  Future<List<Member>> members(String businessId) async =>
      [for (final m in await _getList('/businesses/$businessId/members')) Member.fromJson(m)];

  Future<Member> inviteMember(
    String businessId, {
    required String id,
    required String email,
    required String name,
    Role? businessWideRole,
    Map<String, Role> locations = const {},
    Map<String, bool> overrides = const {},
  }) async => Member.fromJson(
    await _post('/businesses/$businessId/members', {
      'id': id,
      'email': email,
      'name': name,
      'businessWideRole': ?businessWideRole?.name,
      'locations': _assignments(locations),
      'overrides': _overrides(overrides),
    }),
  );

  /// Sends the full access picture: role, assignments and personal changes are replaced.
  Future<Member> updateMember(
    String businessId,
    String memberId, {
    required int version,
    String? name,
    /// Pass `() => null` to remove the business-wide role.
    Role? Function()? businessWideRole,
    Map<String, Role>? locations,
    Map<String, bool>? overrides,
    MemberStatus? status,
  }) async => Member.fromJson(
    await _send('PATCH', '/businesses/$businessId/members/$memberId', {
      'version': version,
      'name': ?name,
      if (businessWideRole != null) 'businessWideRole': businessWideRole()?.name,
      if (locations != null) 'locations': _assignments(locations),
      if (overrides != null) 'overrides': _overrides(overrides),
      'status': ?status?.name,
    }),
  );

  static List<Map<String, String>> _assignments(Map<String, Role> locations) => [
    for (final e in locations.entries) {'locationId': e.key, 'role': e.value.name},
  ];

  static List<Map<String, Object>> _overrides(Map<String, bool> overrides) => [
    for (final e in overrides.entries) {'permission': e.key, 'granted': e.value},
  ];

  // ---- Devices ----

  Future<List<Device>> devices(String businessId) async =>
      [for (final d in await _getList('/businesses/$businessId/devices')) Device.fromJson(d)];

  Future<void> revokeDevice(String businessId, String deviceId) =>
      _post('/businesses/$businessId/devices/$deviceId/revoke', null);

  // ---- Plumbing ----

  Future<Map<String, dynamic>> _get(String path) => _send('GET', path, null);

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    try {
      final response = await _dio.get<List<Object?>>(path);
      return (response.data ?? const []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
  Future<Map<String, dynamic>> _post(String path, Object? body) => _send('POST', path, body);

  Future<Map<String, dynamic>> _send(String method, String path, Object? body) async {
    try {
      final response = await _dio.request<Object?>(path, data: body, options: Options(method: method));
      final data = response.data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = session?.tokens.accessToken;
    if (token != null && !options.path.startsWith('/auth/code/')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(DioException error, ErrorInterceptorHandler handler) async {
    final request = error.requestOptions;
    final unauthorized = error.response?.statusCode == 401;
    final current = session;
    if (!unauthorized || current == null || request.extra['retried'] == true || request.path.startsWith('/auth/')) {
      return handler.next(error);
    }

    // Another queued request may already have refreshed: retry with the newer token.
    final sentWith = (request.headers['Authorization'] as String?)?.replaceFirst('Bearer ', '');
    if (sentWith != null && sentWith != current.tokens.accessToken) {
      return _retry(request, current.tokens.accessToken, handler);
    }

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': current.tokens.refreshToken},
      );
      final data = response.data!;
      final refreshed = current.copyWith(
        tokens: Tokens(accessToken: data['accessToken'] as String, refreshToken: data['refreshToken'] as String),
      );
      session = refreshed;
      await store.write(refreshed);
      return _retry(request, refreshed.tokens.accessToken, handler);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        session = null;
        await store.remove(current.user.id);
        onSessionExpired?.call(current.user.id);
        return handler.next(error);
      }
      // Offline or server trouble: keep the session, report the original failure.
      return handler.next(e);
    }
  }

  Future<void> _retry(RequestOptions request, String token, ErrorInterceptorHandler handler) async {
    request.headers['Authorization'] = 'Bearer $token';
    request.extra['retried'] = true;
    try {
      handler.resolve(await _refreshDio.fetch<Object?>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
