import 'dart:convert';

import 'package:http/http.dart' as http;

/// What the admin server says about this build.
class AppUpdate {
  const AppUpdate({required this.storeUrl, required this.forced, this.title = '', this.message = ''});

  final String storeUrl;

  /// true: below `min_build`, the app shows only the update screen.
  /// false: below `latest_build`, the app shows a card the user can close.
  final bool forced;

  /// Admin's own words; empty means "use the app's translated text".
  final String title;
  final String message;
}

/// Asks the admin server whether this build is too old.
///
/// Calls `GET <base>/api/app-versions?platform=android|ios` on the Hage
/// Janaazo admin (admin/app/api/app-versions/route.ts), which answers
/// `{"min_build": 4, "latest_build": 5, "store_url": "https://…", "title": "", "message": ""}`.
/// The request carries only the platform name: no build number, no IDs.
///
/// It fails open: when the check is not configured, the phone is offline or
/// the answer is unusable, the app keeps working. People may need the guide
/// urgently, so a network problem must never lock them out.
class AppUpdateCheck {
  AppUpdateCheck({
    required this.baseUrl,
    required this.platform,
    required this.build,
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  /// Set at build time:
  /// `--dart-define=UPDATE_API_URL=https://hagejanaazo.taagerso.com`.
  /// Empty (the default) turns the check off.
  static const configuredUrl = String.fromEnvironment('UPDATE_API_URL');

  final String baseUrl;

  /// `android` or `ios`; null on other platforms (no check).
  final String? platform;

  /// This app's build number (the `+N` in pubspec.yaml).
  final int build;
  final Duration timeout;
  final http.Client _client;

  /// True when the last [check] got a real answer from the server (a valid
  /// rule, or "no rule" 404). False when offline or on any error, so callers
  /// can keep a remembered forced update instead of dropping it.
  bool get answered => _answered;
  bool _answered = false;

  /// The update to show, or null when this build is current (or on any problem).
  Future<AppUpdate?> check() async {
    _answered = false;
    var base = baseUrl.trim();
    if (base.isEmpty || platform == null) return null;
    if (!base.startsWith('https://')) return null;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    try {
      final uri = Uri.parse('$base/api/app-versions').replace(queryParameters: {'platform': platform});
      final res = await _client.get(uri).timeout(timeout);
      if (res.statusCode == 404) {
        _answered = true; // no rule for this platform: nothing to show
        return null;
      }
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      if (body is! Map) return null;
      final minBuild = body['min_build'];
      final latestBuild = body['latest_build'];
      final storeUrl = body['store_url'];
      if (minBuild is! int || storeUrl is! String || !storeUrl.startsWith('https://')) return null;
      _answered = true;
      final forced = build < minBuild;
      final optional = latestBuild is int && build < latestBuild;
      if (!forced && !optional) return null;
      return AppUpdate(
        storeUrl: storeUrl,
        forced: forced,
        title: _text(body['title'], 80),
        message: _text(body['message'], 400),
      );
    } catch (_) {
      return null;
    }
  }

  static String _text(Object? v, int max) {
    if (v is! String) return '';
    final t = v.trim();
    return t.length > max ? t.substring(0, max) : t;
  }
}
