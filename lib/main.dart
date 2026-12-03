import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'application/app_settings.dart';
import 'application/content_update_controller.dart';
import 'core/constants.dart';
import 'data/app_update_check.dart';
import 'data/content_loader.dart';
import 'data/content_store.dart';
import 'data/content_sync_service.dart';
import 'data/preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesRepository.create();

  // Offline-first: content comes from disk/bundle only. No network here.
  final store = await _openStore();
  final loaded = await ContentLoader.load(store: store);
  final settings = AppSettings(prefs, loaded.repository, contentOrigin: loaded.origin);

  if (store != null) {
    settings.updates = ContentUpdateController(
      prefs: prefs.raw,
      settings: settings,
      store: store,
      service: ContentSyncService(
        store: store,
        baseUrl: ContentSyncService.configuredBaseUrl,
        appVersion: AppConstants.appVersion,
      ),
    );
  }

  runApp(HagiddaApp(settings: settings));

  // Optional background checks, after the first frame, never blocking the UI.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    settings.updates?.autoCheckIfDue();
    settings.requiredUpdateUrl = await AppUpdateCheck(
      baseUrl: AppUpdateCheck.configuredUrl,
      apiKey: AppUpdateCheck.configuredKey,
      platform: _storePlatform(),
      build: AppConstants.appBuild,
    ).requiredUpdateUrl();
  });
}

/// The store this build comes from; null where there is no store (web, desktop).
String? _storePlatform() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => null,
  };
}

/// Downloaded packs live in the app-support folder. Unavailable on web
/// (the web build is only used for previews), where bundled content is used.
Future<ContentStore?> _openStore() async {
  if (kIsWeb) return null;
  try {
    return ContentStore(await getApplicationSupportDirectory());
  } catch (e) {
    debugPrint('Content store unavailable: $e');
    return null;
  }
}
