import 'package:flutter/material.dart';

import 'app.dart';
import 'application/app_settings.dart';
import 'data/content_repository.dart';
import 'data/preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesRepository.create();
  final content = await ContentRepository.loadBundled();
  final settings = AppSettings(prefs, content);
  runApp(HagiddaApp(settings: settings));
}
