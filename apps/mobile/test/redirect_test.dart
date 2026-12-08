import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/app/router/app_router.dart';

String? go(
  String location, {
  bool language = true,
  bool signedIn = true,
  bool canUnlock = false,
  bool name = true,
  bool business = true,
  bool pin = true,
}) => onboardingRedirect(
  location: location,
  hasLanguage: language,
  signedIn: signedIn,
  canUnlock: canUnlock,
  hasName: name,
  hasBusiness: business,
  hasPin: pin,
);

void main() {
  test('walks a new person through language, sign-in, profile and business', () {
    expect(go(Routes.home, language: false, signedIn: false, name: false, business: false), Routes.language);
    expect(go(Routes.home, signedIn: false, name: false, business: false), Routes.signIn);
    expect(go(Routes.home, name: false, business: false), Routes.profile);
    expect(go(Routes.home, business: false), Routes.businesses);
    expect(go(Routes.home, pin: false), Routes.setPin);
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
    for (final r in [
      Routes.language,
      Routes.lock,
      Routes.signIn,
      Routes.signInCode,
      Routes.profile,
      Routes.businesses,
      Routes.setPin,
    ]) {
      expect(go(r), Routes.home, reason: r);
    }
    expect(go(Routes.settings), isNull);
  });

  test('a locked phone shows the lock screen, and lets someone else sign in from it', () {
    expect(go(Routes.home, signedIn: false, canUnlock: true), Routes.lock);
    expect(go(Routes.settings, signedIn: false, canUnlock: true), Routes.lock);
    expect(go(Routes.signIn, signedIn: false, canUnlock: true), isNull);
    expect(go(Routes.signInCode, signedIn: false, canUnlock: true), isNull);
    expect(go(Routes.lock, signedIn: false), Routes.signIn, reason: 'nobody left to unlock');
  });

  test('creating a business is still allowed once one is chosen', () {
    expect(go(Routes.createBusiness), isNull);
  });
}
