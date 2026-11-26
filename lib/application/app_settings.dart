import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/l10n/l10n.dart';
import '../data/content_repository.dart';
import '../data/preferences_repository.dart';
import '../domain/models.dart';

/// App-wide state: user settings + read-only content access.
/// Plain [ChangeNotifier] exposed via [AppScope] — no state package needed.
class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs, this.content)
      : _language = AppLanguage.fromCode(_prefs.localeCode),
        _themeMode = _prefs.themeMode,
        _textScale = _prefs.textScale.clamp(
          AppConstants.minTextScale,
          AppConstants.maxTextScale,
        ),
        _gender = _prefs.lastGender;

  final PreferencesRepository _prefs;
  final ContentRepository content;

  AppLanguage _language;
  ThemeMode _themeMode;
  double _textScale;
  Gender? _gender;

  /// Default language is Somali (owner requirement).
  AppLanguage get language => _language;
  ThemeMode get themeMode => _themeMode;
  double get textScale => _textScale;
  Gender? get gender => _gender;

  void setLanguage(AppLanguage l) {
    if (l == _language) return;
    _language = l;
    _prefs.setLocaleCode(l.code);
    notifyListeners();
  }

  void setThemeMode(ThemeMode m) {
    if (m == _themeMode) return;
    _themeMode = m;
    _prefs.setThemeMode(m);
    notifyListeners();
  }

  void setTextScale(double v) {
    _textScale = v.clamp(AppConstants.minTextScale, AppConstants.maxTextScale);
    _prefs.setTextScale(_textScale);
    notifyListeners();
  }

  void setGender(Gender g) {
    if (g == _gender) return;
    _gender = g;
    _prefs.setLastGender(g);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({super.key, required AppSettings settings, required super.child})
      : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Access without subscribing to rebuilds (for callbacks).
  static AppSettings read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
