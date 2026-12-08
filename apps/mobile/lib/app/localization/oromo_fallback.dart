import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter ships no Material/Cupertino strings for Afaan Oromoo (`om`).
/// Without these delegates, built-in widgets (date pickers, text selection
/// menus, back-button tooltips) would fail under the `om` locale.
/// They load the English built-in strings; our own UI text comes from
/// AppLocalizations (app_om.arb). Replace with real Oromo strings later.
const oromoFallbackDelegates = <LocalizationsDelegate<dynamic>>[
  _OmMaterialFallback(),
  _OmCupertinoFallback(),
];

const _fallback = Locale('en');

class _OmMaterialFallback extends LocalizationsDelegate<MaterialLocalizations> {
  const _OmMaterialFallback();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<MaterialLocalizations> load(Locale locale) => GlobalMaterialLocalizations.delegate.load(_fallback);

  @override
  bool shouldReload(_OmMaterialFallback old) => false;
}

class _OmCupertinoFallback extends LocalizationsDelegate<CupertinoLocalizations> {
  const _OmCupertinoFallback();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<CupertinoLocalizations> load(Locale locale) => GlobalCupertinoLocalizations.delegate.load(_fallback);

  @override
  bool shouldReload(_OmCupertinoFallback old) => false;
}
