import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/localization/app_settings.dart';
import 'app/session/session_providers.dart';
import 'core/auth/pin_vault.dart';
import 'core/auth/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = SecureSessionStore();
  final pins = PinVault();
  // Read before the first frame, so the router knows at once who is signed in
  // on this phone and whether to show the lock screen.
  final sessions = await store.readAll();
  final withPin = {
    for (final s in sessions)
      if (await pins.hasPin(s.user.id)) s.user.id,
  };
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionStoreProvider.overrideWithValue(store),
        pinVaultProvider.overrideWithValue(pins),
        startupAccountsProvider.overrideWithValue(StartupAccounts(sessions: sessions, withPin: withPin)),
      ],
      child: const StockApp(),
    ),
  );
}
