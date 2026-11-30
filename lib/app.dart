import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'application/app_settings.dart';
import 'core/l10n/fallback_localizations.dart';
import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';

class HagiddaApp extends StatelessWidget {
  const HagiddaApp({super.key, required this.settings, this.showSplash = true});

  final AppSettings settings;

  /// Tests skip the timed splash.
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (c) => c.l10n.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(arabic: settings.language == AppLanguage.arabic),
          darkTheme: AppTheme.dark(arabic: settings.language == AppLanguage.arabic),
          themeMode: settings.themeMode,
          locale: settings.language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            SomaliMaterialLocalizationsDelegate(),
            SomaliCupertinoLocalizationsDelegate(),
            SomaliWidgetsLocalizationsDelegate(),
          ],
          builder: (context, child) {
            // Combine the device text scale with the in-app setting, capped so
            // layouts stay usable.
            final mq = MediaQuery.of(context);
            final scale = (mq.textScaler.scale(1) * settings.textScale).clamp(0.8, 2.0);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            );
          },
          home: SplashScreen(skip: !showSplash),
        ),
      ),
    );
  }
}
