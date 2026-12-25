import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_update_check.dart';
import 'app_settings.dart';

/// Runs the update check at launch and whenever the app comes back to the
/// front, and remembers a forced update so it cannot be skipped by opening
/// the app offline. Once this build is no longer below the remembered
/// minimum (the user updated) the memory is cleared.
class AppUpdateController {
  AppUpdateController({
    required this.prefs,
    required this.settings,
    required this.check,
    required this.build,
    DateTime Function()? now,
    this.minInterval = const Duration(minutes: 10),
  }) : _now = now ?? DateTime.now;

  final SharedPreferences prefs;
  final AppSettings settings;
  final AppUpdateCheck check;
  final int build;
  final Duration minInterval;
  final DateTime Function() _now;
  DateTime? _lastCheck;
  bool _running = false;

  static const _kMin = 'forcedUpdate.minBuild';
  static const _kUrl = 'forcedUpdate.storeUrl';
  static const _kTitle = 'forcedUpdate.title';
  static const _kMessage = 'forcedUpdate.message';

  /// Shows a remembered forced update right away (no network needed).
  void restore() {
    final min = _read(() => prefs.getInt(_kMin));
    final url = _read(() => prefs.getString(_kUrl));
    if (min == null || url == null || build >= min) {
      _forget();
      return;
    }
    settings.appUpdate = AppUpdate(
      storeUrl: url,
      forced: true,
      title: _read(() => prefs.getString(_kTitle)) ?? '',
      message: _read(() => prefs.getString(_kMessage)) ?? '',
    );
  }

  /// Asks the server. [force] skips the "checked recently" limit (launch).
  /// So does a forced update on screen: whoever is locked out must get back in
  /// as soon as the admin lifts it.
  Future<void> refresh({bool force = false}) async {
    if (_running) return;
    final now = _now();
    final locked = settings.appUpdate?.forced ?? false;
    if (!force && !locked && _lastCheck != null && now.difference(_lastCheck!) < minInterval) return;
    _running = true;
    try {
      final update = await check.check();
      _lastCheck = now;
      if (!check.answered) return; // offline or error: keep what we have
      if (update != null && update.forced) {
        await prefs.setInt(_kMin, build + 1);
        await prefs.setString(_kUrl, update.storeUrl);
        await prefs.setString(_kTitle, update.title);
        await prefs.setString(_kMessage, update.message);
      } else {
        _forget();
      }
      // A closed optional card stays closed until the next launch.
      if (update != null && !update.forced && settings.optionalUpdateDismissed) {
        settings.appUpdate = null;
        return;
      }
      settings.appUpdate = update;
    } finally {
      _running = false;
    }
  }

  void _forget() {
    prefs.remove(_kMin);
    prefs.remove(_kUrl);
    prefs.remove(_kTitle);
    prefs.remove(_kMessage);
  }

  static T? _read<T>(T? Function() read) {
    try {
      return read();
    } catch (_) {
      return null;
    }
  }
}
