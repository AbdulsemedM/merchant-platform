import 'package:dio/dio.dart';

import '../auth/session_store.dart';
import '../customers/customers.dart';
import '../review/held_command.dart';
import '../sales/sales.dart';
import '../stock/stock.dart';
import 'api_error.dart';
import 'models.dart';

/// The API base URL: `--dart-define=API_URL=…`. Defaults to the host's
/// localhost as seen from the Android emulator.
const apiBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

/// Typed calls for the slice 1 endpoints (packages/api-contract/openapi.json).
///
/// Holds the live tokens of everyone signed in on the phone, and signs
/// requests as the person using the app ([session]). On a 401 it refreshes
/// once and retries. Refreshes run one at a time per person, whoever asks
/// ([refreshSession]): reusing a rotated refresh token signs the person out
/// everywhere (ADR 0004). If the refresh is refused, [onSessionExpired] runs.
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
  /// Everyone's newest tokens. Refreshes rotate them here; nobody else keeps a copy to sign with.
  final Map<String, Session> _sessions = {};
  final Map<String, Future<Session?>> _refreshing = {};
  String? _activeUserId;

  /// The session requests are signed with: the person using the app, or null while locked.
  Session? get session => _activeUserId == null ? null : _sessions[_activeUserId];

  /// Makes [value] the person using the app, with these tokens (after sign-in). Null locks.
  set session(Session? value) {
    if (value != null) _sessions[value.user.id] = value;
    _activeUserId = value?.user.id;
  }

  /// Adds someone signed in on this phone without making them the person using the app.
  void remember(Session value) => _sessions[value.user.id] = value;

  /// Makes [userId] the person using the app, keeping the newest tokens this client holds.
  void activate(String userId, {Session? fallback}) {
    if (!_sessions.containsKey(userId) && fallback != null) _sessions[userId] = fallback;
    _activeUserId = _sessions.containsKey(userId) ? userId : null;
  }

  /// Drops [userId]'s tokens (signed out or forgotten).
  void forgetSession(String userId) {
    _sessions.remove(userId);
    if (_activeUserId == userId) _activeUserId = null;
  }

  /// [userId]'s newest session, if they are signed in on this phone.
  Session? sessionFor(String userId) => _sessions[userId];

  /// Everyone signed in on this phone, with their newest tokens.
  Iterable<Session> get sessions => _sessions.values;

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
    return SignInResult.fromJson(json);
  }

  /// Email or phone, and password (slice 1b §3.1). No email is sent.
  Future<SignInResult> signInWithPassword({required String identifier, required String password, required String deviceId}) async {
    final json = await _post('/auth/password/sign-in', {
      'identifier': identifier,
      'password': password,
      'device': {'id': deviceId},
    });
    return SignInResult.fromJson(json);
  }

  /// Sets the active person's password, proven by [currentPassword] or by the
  /// [passwordToken] a correct code gave (slice 1b §4.6).
  Future<void> setPassword({required String password, String? currentPassword, String? passwordToken}) async {
    await _send('PUT', '/me/password', {
      'password': password,
      'currentPassword': ?currentPassword,
      'passwordToken': ?passwordToken,
    });
  }

  Future<void> logout() async {
    final refreshToken = session?.tokens.refreshToken;
    if (refreshToken != null) await _post('/auth/logout', {'refreshToken': refreshToken});
  }

  // ---- Profile ----

  Future<UserProfile> me() async => UserProfile.fromJson(await _get('/me'));

  /// Only the given fields change. The phone can be changed, not removed (slice 1b §4.7).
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

  /// Owners only: what receipts say about the business. Only the given fields
  /// change; an empty city, address or TIN is removed. Answers the business.
  Future<BusinessSummary> updateBusiness(
    String businessId, {
    String? name,
    String? phone,
    String? city,
    String? address,
    String? tin,
  }) async {
    String? orNull(String value) => value.isEmpty ? null : value;
    return BusinessSummary.fromJson(
      await _send('PATCH', '/businesses/$businessId', {
        'name': ?name,
        'phone': ?phone,
        if (city != null) 'city': orNull(city),
        if (address != null) 'address': orNull(address),
        if (tin != null) 'tin': orNull(tin),
      }),
    );
  }

  /// Owners only: prices by location and the sales tax (slice 3 spec §4.5,
  /// §4.11). A null [tax] turns the tax off. Answers the business.
  Future<Map<String, dynamic>> setPricing(
    String businessId, {
    required bool pricesPerLocation,
    required ({String name, int rateBp, bool included})? tax,
  }) => _send('PATCH', '/businesses/$businessId', {
    'pricesPerLocation': pricesPerLocation,
    'tax': tax == null ? null : {'name': tax.name, 'rateBp': tax.rateBp, 'included': tax.included},
  });

  // ---- Members ----

  /// A product's stock movements at a location, newest first, a page at a
  /// time (slice 4 spec §3.5). [before] is the `next` of the previous page.
  Future<StockHistoryPage> stockHistory(String businessId, {required String locationId, required String productId, String? before, int limit = 50}) async {
    final query = Uri(queryParameters: {'locationId': locationId, 'productId': productId, 'before': ?before, 'limit': '$limit'}).query;
    final json = await _get('/businesses/$businessId/stock/movements?$query');
    return (
      movements: [for (final m in json['movements'] as List) StockMove.fromJson(m as Map<String, dynamic>)],
      next: json['next'] as String?,
    );
  }

  /// Sales at a location, newest first, a page at a time (slice 5 spec §3.5):
  /// one's own, or everyone's for people who may see them. [before] is the
  /// `next` of the previous page; [number] is part of a sale number.
  Future<SalesPage> sales(String businessId, {required String locationId, DateTime? from, DateTime? to, String? number, String? before}) async {
    final query = Uri(
      queryParameters: {
        'locationId': locationId,
        'from': ?from?.toUtc().toIso8601String(),
        'to': ?to?.toUtc().toIso8601String(),
        'number': ?number,
        'before': ?before,
      },
    ).query;
    final json = await _get('/businesses/$businessId/sales?$query');
    return (
      sales: [for (final s in json['sales'] as List) SaleSummary.fromJson(s as Map<String, dynamic>)],
      next: json['next'] as String?,
    );
  }

  /// A sale with its lines, payments and returns.
  Future<Sale> sale(String businessId, String id) async => Sale.fromJson(await _get('/businesses/$businessId/sales/$id'));

  /// What a customer bought, paid and owed, newest first, a page at a time
  /// (slice 6 spec §7): made at or after [from] and before [to]. [before] is
  /// the `next` of the previous page.
  Future<CustomerHistoryPage> customerEntries(String businessId, String customerId, {DateTime? from, DateTime? to, String? before, int limit = 50}) async {
    final query = Uri(
      queryParameters: {
        'from': ?from?.toUtc().toIso8601String(),
        'to': ?to?.toUtc().toIso8601String(),
        'before': ?before,
        'limit': '$limit',
      },
    ).query;
    final json = await _get('/businesses/$businessId/customers/$customerId/entries?$query');
    return (
      entries: [for (final e in json['entries'] as List) CustomerEntry.fromJson(e as Map<String, dynamic>)],
      startSantim: json['startSantim'] as int,
      next: json['next'] as String?,
    );
  }

  /// Gives a payment recorded by mistake back (slice 6 spec §4.4). Answers
  /// what the customer owes now, as the `customer-balances` feed has it.
  Future<Map<String, Object?>> cancelCustomerPayment(String businessId, String paymentId, {required String reason}) async {
    final json = await _post('/businesses/$businessId/customer-payments/$paymentId/cancel', {'reason': reason});
    return (json['customer'] as Map<String, dynamic>)['balance'] as Map<String, dynamic>;
  }

  /// Owners only: what the server held back for them to decide on (slice 5 spec §3.6).
  Future<HeldCommands> heldCommands(String businessId) async => HeldCommands.fromJson(await _get('/businesses/$businessId/quarantine'));

  /// Records a held command as it was made ([accept]), or dismisses it, which
  /// needs a [note]. Once only. Answers how many of a sale's waiting returns
  /// got the same decision (§4.7).
  Future<int> reviewHeld(String businessId, String id, {required bool accept, String? note}) async {
    final json = await _post('/businesses/$businessId/quarantine/$id/review', {
      'decision': accept ? 'accept' : 'dismiss',
      'note': ?note,
    });
    return (json['alsoReviewed'] as List).length;
  }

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
    if (token != null && !options.path.startsWith('/auth/code/') && !options.path.startsWith('/auth/password/')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(DioException error, ErrorInterceptorHandler handler) async {
    final request = error.requestOptions;
    final body = error.response?.data;
    // A wrong password is a 401 too, but the token was fine: refreshing and
    // retrying would only count the wrong try twice (slice 1b §4.3).
    final wrongPassword = body is Map && body['code'] == 'invalid_credentials';
    final unauthorized = error.response?.statusCode == 401 && !wrongPassword;
    final current = session;
    if (!unauthorized || current == null || request.extra['retried'] == true || request.path.startsWith('/auth/')) {
      return handler.next(error);
    }

    final sentWith = (request.headers['Authorization'] as String?)?.replaceFirst('Bearer ', '');
    try {
      final refreshed = await refreshSession(current.user.id, sentWith: sentWith);
      if (refreshed == null) return handler.next(error);
      return _retry(request, refreshed.tokens.accessToken, handler);
    } on DioException catch (e) {
      // Offline or server trouble: keep the session, report the failure.
      return handler.next(e);
    }
  }

  /// Gets [userId] new tokens, or returns the newer ones another caller
  /// already got: when [sentWith] (the access token a request was refused
  /// with) is no longer the newest, nothing is refreshed. Concurrent callers
  /// share one refresh. Returns null when the server refuses the refresh
  /// token (the person is signed out); throws a [DioException] when offline.
  Future<Session?> refreshSession(String userId, {String? sentWith}) async {
    final inFlight = _refreshing[userId];
    if (inFlight != null) return inFlight;
    final current = _sessions[userId];
    if (current == null) return null;
    if (sentWith != null && sentWith != current.tokens.accessToken) return current;
    final refresh = _refresh(current);
    _refreshing[userId] = refresh;
    try {
      return await refresh;
    } finally {
      _refreshing.remove(userId);
    }
  }

  Future<Session?> _refresh(Session current) async {
    final userId = current.user.id;
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': current.tokens.refreshToken},
      );
      final data = response.data!;
      final refreshed = current.copyWith(
        tokens: Tokens(accessToken: data['accessToken'] as String, refreshToken: data['refreshToken'] as String),
      );
      // Someone may have signed out meanwhile: don't bring them back.
      if (_sessions.containsKey(userId)) {
        _sessions[userId] = refreshed;
        await store.write(refreshed);
      }
      return refreshed;
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      forgetSession(userId);
      await store.remove(userId);
      onSessionExpired?.call(userId);
      return null;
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
