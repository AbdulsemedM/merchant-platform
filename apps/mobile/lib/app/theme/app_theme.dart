import 'package:flutter/material.dart';

import 'vexon_brand.dart';

/// The Vexon look (brand kit): teal used sparingly on light, uncluttered
/// screens; large touch targets and clear numbers (spec §4.3). Latin text is
/// Plus Jakarta Sans; Ethiopic falls back to Noto Sans Ethiopic.
abstract final class AppTheme {
  static const _font = 'PlusJakartaSans';
  static const _fontFallback = ['NotoSansEthiopic'];
  static const _cardRadius = 16.0;
  static const _controlRadius = 12.0;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: VexonColors.primary).copyWith(
      primary: VexonColors.primary,
      secondary: VexonColors.accent,
      tertiaryContainer: VexonColors.light,
      onTertiaryContainer: VexonColors.text,
      surface: Colors.white,
      onSurface: VexonColors.text,
      error: VexonColors.error,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: _font, fontFamilyFallback: _fontFallback);
    final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_controlRadius));
    OutlineInputBorder inputBorder(Color color, {double width = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(_controlRadius),
      borderSide: BorderSide(color: color, width: width),
    );

    return base.copyWith(
      scaffoldBackgroundColor: VexonColors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: VexonColors.background,
        foregroundColor: VexonColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
          side: const BorderSide(color: VexonColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: inputBorder(VexonColors.border),
        enabledBorder: inputBorder(VexonColors.border),
        focusedBorder: inputBorder(VexonColors.primary, width: 2),
        errorBorder: inputBorder(VexonColors.error),
        focusedErrorBorder: inputBorder(VexonColors.error, width: 2),
        disabledBorder: inputBorder(VexonColors.border),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: controlShape,
          textStyle: const TextStyle(fontFamily: _font, fontSize: 18, fontWeight: FontWeight.w600, fontFamilyFallback: _fontFallback),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: controlShape)),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: VexonColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_cardRadius)),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_controlRadius)),
        selectedColor: VexonColors.light,
        side: const BorderSide(color: VexonColors.border),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: VexonColors.deep),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 14),
    );
  }
}
