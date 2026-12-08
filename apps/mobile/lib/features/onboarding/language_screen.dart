import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../l10n/app_localizations.dart';

/// First-launch language choice. Each option is written in its own language
/// so a user can find theirs without reading the others.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Icon(Icons.storefront, size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.welcomeTitle, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l10n.welcomeSubtitle, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
              const Spacer(),
              Text(l10n.chooseLanguage, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              for (final entry in supportedLanguages.entries) ...[
                FilledButton.tonal(
                  key: ValueKey('language-${entry.key}'),
                  onPressed: () => ref.read(appSettingsProvider.notifier).setLanguage(entry.key),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
                  child: Text(entry.value, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
