import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/sign_in_screens.dart';
import '../../features/business/business_screens.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/language_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../localization/app_settings.dart';
import '../session/session_providers.dart';
import 'routes.dart';

export 'routes.dart';

/// Where a person belongs, in order: choose a language, sign in, say who they
/// are, pick or create a business, then the app (slice 1 spec §3.1).
String? onboardingRedirect({
  required String location,
  required bool hasLanguage,
  required bool signedIn,
  required bool hasName,
  required bool hasBusiness,
}) {
  String? stage(String target, Set<String> allowed) => allowed.contains(location) ? null : target;

  if (!hasLanguage) return stage(Routes.language, {Routes.language});
  if (!signedIn) return stage(Routes.signIn, {Routes.signIn, Routes.signInCode});
  if (!hasName) return stage(Routes.profile, {Routes.profile});
  if (!hasBusiness) return stage(Routes.businesses, {Routes.businesses, Routes.createBusiness});
  const onboarding = {Routes.language, Routes.signIn, Routes.signInCode, Routes.profile, Routes.businesses, Routes.createBusiness};
  return onboarding.contains(location) ? Routes.home : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appSettingsProvider, (_, _) => refresh.value++);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(selectedBusinessProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      return onboardingRedirect(
        location: state.matchedLocation,
        hasLanguage: ref.read(appSettingsProvider).hasChosenLanguage,
        signedIn: session != null,
        hasName: session?.user.name?.isNotEmpty ?? false,
        hasBusiness: ref.read(selectedBusinessProvider) != null,
      );
    },
    routes: [
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.signInCode, builder: (_, _) => const CodeScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.businesses, builder: (_, _) => const BusinessesScreen()),
      GoRoute(path: Routes.createBusiness, builder: (_, _) => const CreateBusinessScreen()),
    ],
  );
});
