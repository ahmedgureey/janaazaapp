import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'application/app_settings.dart';
import 'core/l10n/fallback_localizations.dart';
import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'data/app_update_check.dart';
import 'presentation/components/update_available_card.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/update_required_screen.dart';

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
          theme: AppTheme.forChoice(settings.themeChoice, arabic: settings.language == AppLanguage.arabic),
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
            final update = settings.appUpdate;
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(scale)),
              child: switch (update) {
                null => child!,
                AppUpdate(forced: true) =>
                  UpdateRequiredScreen(storeUrl: update.storeUrl, title: update.title, message: update.message),
                _ => Stack(children: [
                    child!,
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: UpdateAvailableCard(update: update, onClose: settings.dismissOptionalUpdate),
                    ),
                  ]),
              },
            );
          },
          home: SplashScreen(skip: !showSplash),
        ),
      ),
    );
  }
}
