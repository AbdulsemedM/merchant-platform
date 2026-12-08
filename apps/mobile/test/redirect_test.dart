import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/app/router/app_router.dart';

String? go(
  String location, {
  bool language = true,
  bool signedIn = true,
  bool name = true,
  bool business = true,
}) => onboardingRedirect(location: location, hasLanguage: language, signedIn: signedIn, hasName: name, hasBusiness: business);

void main() {
  test('walks a new person through language, sign-in, profile and business', () {
    expect(go(Routes.home, language: false, signedIn: false, name: false, business: false), Routes.language);
    expect(go(Routes.home, signedIn: false, name: false, business: false), Routes.signIn);
    expect(go(Routes.home, name: false, business: false), Routes.profile);
    expect(go(Routes.home, business: false), Routes.businesses);
    expect(go(Routes.home), isNull);
  });

  test('allows the steps within a stage', () {
    expect(go(Routes.signInCode, signedIn: false, name: false, business: false), isNull);
    expect(go(Routes.createBusiness, business: false), isNull);
  });

  test('keeps people out of later stages', () {
    expect(go(Routes.settings, signedIn: false, name: false, business: false), Routes.signIn);
    expect(go(Routes.createBusiness, name: false, business: false), Routes.profile);
  });

  test('sends a fully set-up person away from onboarding screens', () {
    for (final r in [Routes.language, Routes.signIn, Routes.signInCode, Routes.profile, Routes.businesses, Routes.createBusiness]) {
      expect(go(r), Routes.home, reason: r);
    }
    expect(go(Routes.settings), isNull);
  });
}
