import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/devices_screen.dart';
import '../../features/admin/employees_screen.dart';
import '../../features/admin/locations_screen.dart';
import '../../features/auth/sign_in_screens.dart';
import '../../features/lock/change_pin_screen.dart';
import '../../features/business/business_details_screen.dart';
import '../../features/business/business_screens.dart';
import '../../features/catalog/catalog_settings_screens.dart';
import '../../features/catalog/prices_screen.dart';
import '../../features/catalog/products_screen.dart';
import '../../core/stock/stock.dart';
import '../../features/stock/stock_screen.dart';
import '../../features/customers/customers_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/lock/pin_screens.dart';
import '../../features/onboarding/language_screen.dart';
import '../../features/review/review_list_screen.dart';
import '../../features/sales/sales_screen.dart';
import '../../features/sales/sell_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/sync/sync_screen.dart';
import '../localization/app_settings.dart';
import '../session/session_providers.dart';
import 'routes.dart';

export 'routes.dart';

/// Where a person belongs, in order: choose a language, sign in (or unlock
/// with a PIN when people are already signed in on this phone), say who they
/// are, choose a password when a code asked for one, pick or create a
/// business, choose a PIN, then the app (slice 1 spec §3.1, §3.3; slice 1b
/// §3.2–3.4).
String? onboardingRedirect({
  required String location,
  required bool hasLanguage,
  required bool signedIn,
  required bool canUnlock,
  required bool hasProfile,
  required bool needsPassword,
  required bool hasBusiness,
  required bool hasPin,
}) {
  String? stage(String target, Set<String> allowed) => allowed.contains(location) ? null : target;

  if (!hasLanguage) return stage(Routes.language, {Routes.language});
  if (!signedIn) {
    const signingIn = {Routes.signIn, Routes.signInCode, Routes.createAccount, Routes.forgotPassword};
    // From the lock screen, "use another account" goes through sign-in.
    return canUnlock ? stage(Routes.lock, {Routes.lock, ...signingIn}) : stage(Routes.signIn, signingIn);
  }
  // The code screen stays open for a new code when a password step expired.
  if (!hasProfile) return stage(Routes.profile, {Routes.profile, Routes.signInCode});
  if (needsPassword) return stage(Routes.setPassword, {Routes.setPassword, Routes.signInCode});
  if (!hasBusiness) return stage(Routes.businesses, {Routes.businesses, Routes.createBusiness});
  if (!hasPin) return stage(Routes.setPin, {Routes.setPin});
  const onboarding = {
    Routes.language,
    Routes.lock,
    Routes.signIn,
    Routes.signInCode,
    Routes.createAccount,
    Routes.forgotPassword,
    Routes.profile,
    Routes.setPassword,
    Routes.businesses,
    Routes.setPin,
  };
  return onboarding.contains(location) ? Routes.home : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appSettingsProvider, (_, _) => refresh.value++);
  ref.listen(accountsProvider, (_, _) => refresh.value++);
  ref.listen(selectedBusinessProvider, (_, _) => refresh.value++);
  ref.listen(passwordStepProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final accounts = ref.read(accountsProvider);
      final session = accounts.active;
      return onboardingRedirect(
        location: state.matchedLocation,
        hasLanguage: ref.read(appSettingsProvider).hasChosenLanguage,
        signedIn: session != null,
        canUnlock: accounts.lockable.isNotEmpty,
        // A phone is required too (slice 1b §4.7).
        hasProfile: (session?.user.name?.isNotEmpty ?? false) && (session?.user.phone?.isNotEmpty ?? false),
        needsPassword: session != null && ref.read(passwordStepProvider)?.userId == session.user.id,
        hasBusiness: ref.read(selectedBusinessProvider) != null,
        hasPin: accounts.withPin.contains(accounts.activeUserId),
      );
    },
    routes: [
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.signInCode, builder: (_, _) => const CodeScreen()),
      GoRoute(path: Routes.createAccount, builder: (_, _) => const CodeRequestScreen(purpose: CodePurpose.createAccount)),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, state) => CodeRequestScreen(purpose: CodePurpose.forgotPassword, initial: state.extra as String?),
      ),
      GoRoute(path: Routes.setPassword, builder: (_, _) => const SetPasswordScreen()),
      GoRoute(path: Routes.changePassword, builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.businesses, builder: (_, _) => const BusinessesScreen()),
      GoRoute(path: Routes.createBusiness, builder: (_, _) => const CreateBusinessScreen()),
      GoRoute(path: Routes.lock, builder: (_, _) => const LockScreen()),
      GoRoute(path: Routes.setPin, builder: (_, _) => const SetPinScreen()),
      GoRoute(path: Routes.changePin, builder: (_, _) => const ChangePinScreen()),
      GoRoute(path: Routes.businessDetails, builder: (_, _) => const BusinessDetailsScreen()),
      GoRoute(path: Routes.locations, builder: (_, _) => const LocationsScreen()),
      GoRoute(path: Routes.employees, builder: (_, _) => const EmployeesScreen()),
      GoRoute(path: Routes.devices, builder: (_, _) => const DevicesScreen()),
      GoRoute(path: Routes.sync, builder: (_, _) => const SyncScreen()),
      GoRoute(path: Routes.products, builder: (_, _) => const ProductsScreen()),
      GoRoute(path: Routes.stock, builder: (_, state) => StockScreen(filter: (state.extra as StockFilter?) ?? StockFilter.all)),
      GoRoute(path: Routes.sell, builder: (_, _) => const SellScreen()),
      GoRoute(path: Routes.sales, builder: (_, _) => const SalesScreen()),
      GoRoute(path: Routes.customers, builder: (_, _) => const CustomersScreen()),
      GoRoute(path: Routes.review, builder: (_, _) => const ReviewListScreen()),
      GoRoute(path: Routes.prices, builder: (_, _) => const PricesScreen()),
      GoRoute(path: Routes.categories, builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: Routes.priceLevels, builder: (_, _) => const PriceLevelsScreen()),
      GoRoute(path: Routes.pricesTax, builder: (_, _) => const PricesTaxScreen()),
    ],
  );
});
