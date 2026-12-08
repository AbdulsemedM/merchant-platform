import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_mobile/app/app.dart';
import 'package:stock_mobile/app/localization/app_settings.dart';
import 'package:stock_mobile/app/session/session_providers.dart';
import 'package:stock_mobile/core/api/api_client.dart';
import 'package:stock_mobile/core/api/api_error.dart';
import 'package:stock_mobile/core/api/models.dart';
import 'package:stock_mobile/core/auth/session_store.dart';

/// Stands in for the API in widget tests. Set the fields to shape answers.
class FakeApi extends ApiClient {
  FakeApi() : super(baseUrl: 'http://fake', store: InMemorySessionStore());

  String code = '123456';
  UserProfile user = const UserProfile(id: 'u1', email: 'almaz@example.com', language: 'am');
  MyBusinesses mine = const MyBusinesses(businesses: [], invitations: []);
  final List<String> calls = [];
  Map<String, dynamic>? lastCreate;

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

  @override
  Future<MyBusinesses> myBusinesses() async => mine;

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

  @override
  Future<void> logout() async => calls.add('logout');
}

const signedInUser = UserProfile(id: 'u1', email: 'almaz@example.com', name: 'Almaz', phone: '+251911000000', language: 'am');
const shop = BusinessSummary(id: 'b1', name: 'Almaz Trading');

/// Prefs and a session for someone already set up with [shop].
Map<String, Object> setUpPrefs(String language) => {
  'settings.language': language,
  'business.selected': jsonEncode(shop.toJson()),
};

Future<FakeApi> pumpApp(WidgetTester tester, Map<String, Object> prefs, {Session? session, FakeApi? api}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  final fake = api ?? FakeApi();
  final store = InMemorySessionStore(session);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(instance),
        sessionStoreProvider.overrideWithValue(store),
        initialSessionProvider.overrideWithValue(session),
        apiClientProvider.overrideWith((ref) => fake..session = session),
      ],
      child: const StockApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

const signedIn = Session(tokens: Tokens(accessToken: 'a', refreshToken: 'r'), user: signedInUser);
