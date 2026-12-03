import 'dart:convert';

import 'package:http/http.dart' as http;

/// Asks the backend whether this build is too old and must be updated.
///
/// Reads one row of the `app_versions` table (backend/supabase/app_versions.sql)
/// through the Supabase REST API with the public (publishable) key.
///
/// It fails open: when the check is not configured, the phone is offline or
/// the answer is unusable, the app keeps working. People may need the guide
/// urgently, so a network problem must never lock them out.
class AppUpdateCheck {
  AppUpdateCheck({
    required this.baseUrl,
    required this.apiKey,
    required this.platform,
    required this.build,
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  /// Set at build time, for example
  /// `--dart-define=UPDATE_API_URL=https://<project>.supabase.co`
  /// `--dart-define=UPDATE_API_KEY=<publishable key>`.
  /// Empty (the default) turns the check off.
  static const configuredUrl = String.fromEnvironment('UPDATE_API_URL');
  static const configuredKey = String.fromEnvironment('UPDATE_API_KEY');

  final String baseUrl;
  final String apiKey;

  /// `android` or `ios`; null on other platforms (no check).
  final String? platform;

  /// This app's build number (the `+N` in pubspec.yaml).
  final int build;
  final Duration timeout;
  final http.Client _client;

  /// The store link to open when an update is required, otherwise null.
  Future<String?> requiredUpdateUrl() async {
    final base = baseUrl.trim();
    if (base.isEmpty || apiKey.isEmpty || platform == null) return null;
    if (!base.startsWith('https://')) return null;
    try {
      final uri = Uri.parse('$base/rest/v1/app_versions').replace(queryParameters: {
        'platform': 'eq.$platform',
        'select': 'min_build,store_url',
      });
      final res = await _client.get(uri, headers: {'apikey': apiKey}).timeout(timeout);
      if (res.statusCode != 200) return null;
      final rows = jsonDecode(res.body);
      if (rows is! List || rows.isEmpty || rows.first is! Map) return null;
      final row = rows.first as Map;
      final minBuild = row['min_build'];
      final storeUrl = row['store_url'];
      if (minBuild is! int || storeUrl is! String || !storeUrl.startsWith('https://')) return null;
      return build < minBuild ? storeUrl : null;
    } catch (_) {
      return null;
    }
  }
}
