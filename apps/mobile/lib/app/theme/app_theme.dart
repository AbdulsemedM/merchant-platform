import 'package:flutter/material.dart';

/// Large touch targets, clear numbers, and an Ethiopic-capable font fallback
/// (spec §4.3). Latin text uses the platform font (Roboto on Android).
abstract final class AppTheme {
  static const _seed = Color(0xFF1B6B4A);
  static const _fontFallback = ['NotoSansEthiopic'];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: _seed);
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamilyFallback: _fontFallback),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamilyFallback: _fontFallback),
        ),
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 14),
    );
  }
}
