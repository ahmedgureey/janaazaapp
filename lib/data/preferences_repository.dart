import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';

/// Thin wrapper around [SharedPreferences] — the only local persistence used.
class PreferencesRepository {
  PreferencesRepository(this._prefs);

  final SharedPreferences _prefs;

  /// Underlying store, for components that keep their own keys.
  SharedPreferences get raw => _prefs;

  static Future<PreferencesRepository> create() async =>
      PreferencesRepository(await SharedPreferences.getInstance());

  static const _kLocale = 'locale';
  static const _kTheme = 'themeMode';
  static const _kTextScale = 'textScale';
  static const _kGender = 'lastGender';

  String? get localeCode => _prefs.getString(_kLocale);
  Future<void> setLocaleCode(String code) => _prefs.setString(_kLocale, code);

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_kTheme),
        orElse: () => ThemeMode.system,
      );
  Future<void> setThemeMode(ThemeMode m) => _prefs.setString(_kTheme, m.name);

  double get textScale => _prefs.getDouble(_kTextScale) ?? 1.0;
  Future<void> setTextScale(double v) => _prefs.setDouble(_kTextScale, v);

  Gender? get lastGender {
    final v = _prefs.getString(_kGender);
    return v == null ? null : Gender.values.firstWhere((g) => g.name == v);
  }

  Future<void> setLastGender(Gender g) => _prefs.setString(_kGender, g.name);
}
