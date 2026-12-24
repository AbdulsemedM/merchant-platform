import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/app_settings.dart';
import 'session_providers.dart';

/// The location a screen works at: the one last chosen in this business,
/// remembered on the phone, else the first where the person may ([allows]). It depends on the person's access only, not on the location
/// list, which changes with every rename.
abstract class ChosenLocation extends Notifier<String?> {
  /// What the choice is saved under.
  String get name;

  /// Whether someone with [permissions] at a location may work there.
  bool allows(Set<String> permissions);

  String _key(String businessId) => '$name.location.$businessId';

  @override
  String? build() {
    final business = ref.watch(selectedBusinessProvider);
    final allowed = ref.watch(
      knownAccessProvider.select(
        (a) => [
          for (final e in (a?.permissionsByLocation ?? const <String, Set<String>>{}).entries)
            if (allows(e.value)) e.key,
        ].join(','),
      ),
    );
    if (business == null || allowed.isEmpty) return null;
    final ids = allowed.split(',');
    final saved = ref.read(sharedPreferencesProvider).getString(_key(business.id));
    return ids.contains(saved) ? saved : ids.first;
  }

  void choose(String locationId) {
    state = locationId;
    final business = ref.read(selectedBusinessProvider);
    if (business != null) unawaited(ref.read(sharedPreferencesProvider).setString(_key(business.id), locationId));
  }
}
