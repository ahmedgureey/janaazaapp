import '../core/constants.dart';
import '../core/theme/app_theme.dart';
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

  /// Reads a value, treating a wrong stored type (TypeError) as "not set".
  static T? _read<T>(T? Function() read) {
    try {
      return read();
    } catch (_) {
      return null;
    }
  }

  String? get localeCode => _read(() => _prefs.getString(_kLocale));
  Future<void> setLocaleCode(String code) => _prefs.setString(_kLocale, code);

  /// Stored as the [AppThemeChoice] name. Older installs stored 'system';
  /// that and any unknown value fall back to light.
  AppThemeChoice get themeChoice {
    final v = _read(() => _prefs.getString(_kTheme));
    return AppThemeChoice.values.firstWhere((m) => m.name == v, orElse: () => AppThemeChoice.light);
  }

  Future<void> setThemeChoice(AppThemeChoice m) => _prefs.setString(_kTheme, m.name);

  double get textScale => _read(() => _prefs.getDouble(_kTextScale)) ?? AppConstants.defaultTextScale;
  Future<void> setTextScale(double v) => _prefs.setDouble(_kTextScale, v);

  Gender? get lastGender {
    // A corrupted or outdated stored value must never crash startup.
    final v = _read(() => _prefs.getString(_kGender));
    for (final g in Gender.values) {
      if (g.name == v) return g;
    }
    return null;
  }

  Future<void> setLastGender(Gender g) => _prefs.setString(_kGender, g.name);
}
