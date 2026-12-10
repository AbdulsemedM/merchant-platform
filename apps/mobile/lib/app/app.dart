import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/sync/sync_widgets.dart';
import '../l10n/app_localizations.dart';
import 'localization/app_settings.dart';
import 'localization/oromo_fallback.dart';
import 'router/app_router.dart';
import 'session/auto_lock.dart';
import 'theme/app_theme.dart';

class StockApp extends ConsumerWidget {
  const StockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...oromoFallbackDelegates,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => SyncLifecycle(
        child: SyncNotices(child: AutoLock(child: child ?? const SizedBox.shrink())),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
