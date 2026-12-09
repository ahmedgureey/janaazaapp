import 'dart:convert';

import 'package:http/http.dart' as http;

/// Asks the admin server whether this build is too old and must be updated.
///
/// Calls `GET <base>/api/app-versions?platform=android|ios` on the Hage
/// Janaazo admin (admin/app/api/app-versions/route.ts), which answers
/// `{"min_build": 4, "latest_build": 5, "store_url": "https://…"}`.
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

  /// The store link to open when an update is required, otherwise null.
  Future<String?> requiredUpdateUrl() async {
    var base = baseUrl.trim();
    if (base.isEmpty || platform == null) return null;
    if (!base.startsWith('https://')) return null;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    try {
      final uri = Uri.parse('$base/api/app-versions').replace(queryParameters: {'platform': platform});
      final res = await _client.get(uri).timeout(timeout);
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      if (body is! Map) return null;
      final minBuild = body['min_build'];
      final storeUrl = body['store_url'];
      if (minBuild is! int || storeUrl is! String || !storeUrl.startsWith('https://')) return null;
      return build < minBuild ? storeUrl : null;
    } catch (_) {
      return null;
    }
  }
}
