import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/l10n/l10n.dart';
import '../data/app_update_check.dart';
import '../data/content_loader.dart';
import '../data/content_repository.dart';
import 'content_update_controller.dart';
import '../data/preferences_repository.dart';
import '../domain/models.dart';

/// App-wide state: user settings + read-only content access.
/// Plain [ChangeNotifier] exposed via [AppScope] — no state package needed.
class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs, this._content, {this.contentOrigin = ContentOrigin.bundled})
      : _language = AppLanguage.fromCode(_prefs.localeCode),
        _themeChoice = _prefs.themeChoice,
        _textScale = _prefs.textScale.clamp(
          AppConstants.minTextScale,
          AppConstants.maxTextScale,
        ),
        _gender = _prefs.lastGender;

  final PreferencesRepository _prefs;
  ContentRepository _content;
  ContentOrigin contentOrigin;

  /// Content currently in memory (bundled or downloaded).
  ContentRepository get content => _content;

  /// Swaps in newly activated content (after a user-initiated update).
  void replaceContent(ContentRepository repo, ContentOrigin origin) {
    _content = repo;
    contentOrigin = origin;
    notifyListeners();
  }

  /// Online update controls; null when updates are unavailable (e.g. web).
  ContentUpdateController? updates;

  /// Result of the update check (see AppUpdateCheck). Forced: the app shows
  /// only the update screen. Optional: a card the user can close.
  AppUpdate? get appUpdate => _appUpdate;
  AppUpdate? _appUpdate;
  set appUpdate(AppUpdate? update) {
    if (update == _appUpdate) return;
    _appUpdate = update;
    notifyListeners();
  }

  /// Closes the optional update card (until the next launch). A forced update stays.
  void dismissOptionalUpdate() {
    if (_appUpdate == null || _appUpdate!.forced) return;
    _appUpdate = null;
    _optionalUpdateDismissed = true;
    notifyListeners();
  }

  /// The user closed the optional card in this session.
  bool get optionalUpdateDismissed => _optionalUpdateDismissed;
  bool _optionalUpdateDismissed = false;

  AppLanguage _language;
  AppThemeChoice _themeChoice;
  double _textScale;
  Gender? _gender;

  /// Default language is Somali (owner requirement).
  AppLanguage get language => _language;
  AppThemeChoice get themeChoice => _themeChoice;
  double get textScale => _textScale;
  Gender? get gender => _gender;

  void setLanguage(AppLanguage l) {
    if (l == _language) return;
    _language = l;
    _prefs.setLocaleCode(l.code);
    notifyListeners();
  }

  void setThemeChoice(AppThemeChoice m) {
    if (m == _themeChoice) return;
    _themeChoice = m;
    _prefs.setThemeChoice(m);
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

  /// The stage highlighted on Home: the last one the user opened. Kept in
  /// memory only, so every app launch starts again at the first stage.
  GuidanceCategory _currentStage = GuidanceCategory.values.first;
  GuidanceCategory get currentStage => _currentStage;

  void setCurrentStage(GuidanceCategory c) {
    if (c == _currentStage) return;
    _currentStage = c;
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
