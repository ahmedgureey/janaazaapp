import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/core/constants.dart';
import 'package:hagahajanazada/core/l10n/l10n.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:hagahajanazada/presentation/components/selection_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<AppSettings> _settings({String? locale, Map<String, Object> extra = const {}}) async {
  SharedPreferences.setMockInitialValues({...?locale == null ? null : {'locale': locale}, ...extra});
  return AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
}

Future<void> _pump(WidgetTester tester, AppSettings s) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
  await tester.pumpAndSettle();
}

Future<void> _expectA11y(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  group('Localization', () {
    Map<String, dynamic> arb(String code) =>
        jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;
    Set<String> keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();

    test('so, ar and en have exactly the same message keys', () {
      final so = keys(arb('so')), ar = keys(arb('ar')), en = keys(arb('en'));
      expect(ar.difference(so), isEmpty, reason: 'only in ar');
      expect(en.difference(so), isEmpty, reason: 'only in en');
      expect(so.difference(ar), isEmpty, reason: 'missing in ar');
      expect(so.difference(en), isEmpty, reason: 'missing in en');
    });

    test('no message is empty or identical to its key', () {
      for (final code in ['so', 'ar', 'en']) {
        final m = arb(code);
        for (final k in keys(m)) {
          final v = m[k] as String;
          expect(v.trim(), isNotEmpty, reason: '$code.$k');
          expect(v == k, isFalse, reason: '$code.$k looks untranslated');
        }
      }
    });

    test('Arabic strings contain Arabic script (except brand name)', () {
      final m = arb('ar');
      final arabic = RegExp(r'[؀-ۿ]');
      for (final k in keys(m)) {
        if (k == 'appName' || k == 'appVersion' || k == 'contentVersion' || k == 'stepOf') continue;
        expect(arabic.hasMatch(m[k] as String), isTrue, reason: 'ar.$k');
      }
    });

    testWidgets('selected language survives an app restart', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesRepository.create();
      final first = AppSettings(prefs, loadPack(showUnapproved: true));
      first.setLanguage(AppLanguage.arabic);
      // "Restart": new settings object over the same persisted preferences.
      final restarted = AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
      expect(restarted.language, AppLanguage.arabic);
      await _pump(tester, restarted);
      expect(Directionality.of(tester.element(find.byType(Scaffold).first)), TextDirection.rtl);
    });
  });

  group('Privacy policy in app (store requirement)', () {
    for (final lang in AppLanguage.values) {
      testWidgets('reachable from Settings (${lang.code})', (tester) async {
        final s = await _settings(locale: lang.code);
        await _pump(tester, s);
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await tester.tap(find.text(l.navSettings));
        await tester.pumpAndSettle();
        final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
        await tester.scrollUntilVisible(find.text(l.privacyPolicyTitle), 150, scrollable: vertical.last);
        // Scroll a little further so the tile is clear of the bottom navigation bar.
        await tester.drag(vertical.last, const Offset(0, -200));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.privacyPolicyTitle));
        await tester.pumpAndSettle();
        expect(find.text(l.privacyPolicyBody), findsOneWidget);
        // Tapping outside the sheet (on the dimmed barrier) closes it.
        await tester.tapAt(const Offset(20, 20));
        await tester.pumpAndSettle();
        expect(find.text(l.privacyPolicyBody), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Home step counts', () {
    testWidgets('no misleading count before the man/woman choice', (tester) async {
      final s = await _settings();
      await _pump(tester, s);
      final female = s.content.stepsFor(GuidanceCategory.ghusl, Gender.female).length;
      final male = s.content.stepsFor(GuidanceCategory.ghusl, Gender.male).length;
      expect(male == female, isFalse, reason: 'precondition: counts differ');
      CategoryTile tile(String title) =>
          tester.widget<CategoryTile>(find.widgetWithText(CategoryTile, title));
      // Ghusl has gender variants → no count yet; preparation has none → count shown.
      expect(tile('Maydhidda meydka').trailingLabel, isNull);
      expect(tile('Marka qofku dhinto').trailingLabel, isNotNull);
      s.setGender(Gender.female);
      await tester.pumpAndSettle();
      expect(tile('Maydhidda meydka').trailingLabel, '$female tallaabo');
    });
  });

  group('Robustness', () {
    test('corrupted stored preferences never crash startup', () async {
      SharedPreferences.setMockInitialValues({
        'lastGender': 'unknown-value',
        'themeMode': 'neon',
        'locale': 'xx',
      });
      final s = AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
      expect(s.gender, isNull);
      expect(s.themeMode, ThemeMode.system);
      expect(s.language, AppLanguage.somali);
    });
  });

  group('Release configuration', () {
    test('app version constant matches pubspec.yaml', () {
      final pub = File('pubspec.yaml').readAsStringSync();
      final m = RegExp(r'^version:\s*([0-9.]+)\+(\d+)', multiLine: true).firstMatch(pub)!;
      expect(AppConstants.appVersion, m.group(1));
    });

    test('no debug banner and no hard-coded update URL', () {
      final app = File('lib/app.dart').readAsStringSync();
      expect(app.contains('debugShowCheckedModeBanner: false'), isTrue);
      final sync = File('lib/data/content_sync_service.dart').readAsStringSync();
      expect(sync.contains("String.fromEnvironment('CONTENT_BASE_URL')"), isTrue);
    });

    test('no secrets in source', () {
      final pattern = RegExp(r'(service_role|sb_secret_|-----BEGIN|AIza[0-9A-Za-z_\-]{30})');
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        expect(pattern.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
      }
    });
  });

  group('Accessibility (tap targets, labels, contrast)', () {
    for (final lang in AppLanguage.values) {
      testWidgets('home, duas and settings (${lang.code})', (tester) async {
        final s = await _settings(locale: lang.code);
        await _pump(tester, s);
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await _expectA11y(tester);
        await tester.tap(find.text(l.navDuas));
        await tester.pumpAndSettle();
        await _expectA11y(tester);
        await tester.tap(find.text(l.navSettings));
        await tester.pumpAndSettle();
        await _expectA11y(tester);
      });
    }

    testWidgets('step viewer and gender sheet', (tester) async {
      final s = await _settings();
      await _pump(tester, s);
      await tester.tap(find.text('Kafanidda meydka'));
      await tester.pumpAndSettle();
      await _expectA11y(tester); // gender sheet
      await tester.tap(find.text('Nin'));
      await tester.pumpAndSettle();
      await _expectA11y(tester); // overview
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      await _expectA11y(tester); // step viewer (top)
      // Scroll to the references so the source chips are checked too.
      final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
      await tester.scrollUntilVisible(find.text('Tixraacyada'), 150, scrollable: vertical.last);
      await tester.pumpAndSettle();
      await _expectA11y(tester); // step viewer (references)
    });
  });
}
