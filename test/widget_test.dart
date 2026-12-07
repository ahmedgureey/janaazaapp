import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/core/constants.dart';
import 'package:hagahajanazada/core/l10n/l10n.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hagahajanazada/presentation/components/content_widgets.dart';

import 'helpers.dart';

/// Phone sizes checked for overflow: small Android, iPhone SE, large phone, tablet.
const _sizes = <Size>[Size(320, 568), Size(375, 667), Size(430, 932), Size(800, 1280)];

Future<AppSettings> _settings({
  String? locale,
  bool withSample = true,
  Map<String, Object> extra = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    ...?locale == null ? null : {'locale': locale},
    ...extra,
  });
  final prefs = await PreferencesRepository.create();
  return AppSettings(
    prefs,
    loadPack(showUnapproved: withSample),
  );
}

Future<void> _pump(WidgetTester tester, AppSettings s, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
  await tester.pumpAndSettle();
}

void main() {
  group('Language & direction', () {
    testWidgets('defaults to Somali, LTR', (tester) async {
      final s = await _settings();
      await _pump(tester, s, _sizes[1]);
      expect(s.language, AppLanguage.somali);
      expect(find.text('Assalaamu calaykum'), findsOneWidget);
      expect(find.text('Dhaqida meydka'), findsOneWidget);
      final dir = Directionality.of(tester.element(find.text('Assalaamu calaykum')));
      expect(dir, TextDirection.ltr);
    });

    testWidgets('Arabic is RTL', (tester) async {
      final s = await _settings(locale: 'ar');
      await _pump(tester, s, _sizes[1]);
      expect(find.text('غُسْلُ الْمَيِّتِ'), findsOneWidget);
      final dir = Directionality.of(tester.element(find.text('غُسْلُ الْمَيِّتِ')));
      expect(dir, TextDirection.rtl);
    });

    testWidgets('switching language in Settings updates live', (tester) async {
      final s = await _settings();
      await _pump(tester, s, _sizes[2]);
      await tester.tap(find.text('Dejinta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(s.language, AppLanguage.english);
      expect(find.text('Settings'), findsWidgets);
    });
  });

  group('No layout overflow', () {
    for (final lang in AppLanguage.values) {
      for (final size in _sizes) {
        testWidgets('${lang.code} @ ${size.width.toInt()}x${size.height.toInt()}',
            (tester) async {
          final s = await _settings(locale: lang.code, extra: {'lastGender': 'female'});
          await _pump(tester, s, size);
          final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));

          // Home → tabs
          await tester.tap(find.text(l.navDuas));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.navSettings));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.navGuide));
          await tester.pumpAndSettle();

          // Category → overview → steps
          await _tapScrolled(tester, l.categoryGhuslTitle);
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.start));
          await tester.pumpAndSettle();
          final total = s.content.stepsFor(GuidanceCategory.ghusl, Gender.female).length;
          expect(find.text(l.stepOf(1, total)), findsOneWidget);
          await tester.tap(find.text(l.next));
          await tester.pumpAndSettle();
          expect(find.text(l.stepOf(2, total)), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('large text scale (Somali, small phone)', (tester) async {
      final s = await _settings(extra: {'textScale': 1.4});
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, s, _sizes[0]);
      await _tapScrolled(tester, 'Kafanidda meydka');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Navigation & gender', () {
    testWidgets('washing: Rag/Dumar on the list itself, no popup', (tester) async {
      final s = await _settings();
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Dhaqida meydka');
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Meydku nin miyaa mise dumar?'), findsOneWidget);
      expect(find.text('Yaa dhaqa ninka?'), findsOneWidget); // default: man
      await tester.tap(find.text('Dumar'));
      await tester.pumpAndSettle();
      expect(s.gender, Gender.female);
      expect(find.text('Yaa dhaqa haweeneyda?'), findsOneWidget);
      expect(find.text('Bilow'), findsOneWidget);
      // Bottom action bar must stay compact and the step list visible.
      expect(tester.getSize(find.byType(FilledButton)).height, lessThan(80));
      expect(find.text('Xukunka dhaqidda meydka'), findsOneWidget);
    });

    testWidgets('step viewer shows content and compact bottom bar', (tester) async {
      final s = await _settings(extra: {'lastGender': 'male'});
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Dhaqida meydka');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      expect(find.text('Xukunka dhaqidda meydka'), findsOneWidget);
      expect(find.text('Sugaya hubin'), findsNothing); // review status not shown
      expect(find.text('Farad kifaaya'), findsOneWidget);
      expect(tester.getSize(find.byType(FilledButton)).height, lessThan(80));
    });

    testWidgets('step shows graded references and expandable differences', (tester) async {
      final s = await _settings(extra: {'lastGender': 'male'});
      await _pump(tester, s, _sizes[2]);
      await _tapScrolled(tester, 'Dhaqida meydka');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      final vertical = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      await tester.scrollUntilVisible(find.text('Kala duwanaanshaha culimada'), 120,
          scrollable: vertical.last);
      await tester.tap(find.text('Kala duwanaanshaha culimada'));
      await tester.pumpAndSettle();
      expect(find.text('Inta badan culimada'), findsOneWidget);
      await tester.scrollUntilVisible(find.text("Saxiix al-Bukhaari · Kitaabka Janaa'izta · Xadiis 1253"), 120,
          scrollable: vertical.last);
      // Book and number only (no grade).
      expect(find.text("Saxiix al-Bukhaari · Kitaabka Janaa'izta · Xadiis 1253"), findsWidgets);
      expect(find.textContaining('· Saxiix'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('duas show Arabic RTL and meaning, no review banner', (tester) async {
      final s = await _settings();
      await _pump(tester, s, _sizes[1]);
      await tester.tap(find.text('Ducooyin'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Nooca dib-u-eegista'), findsNothing);
      expect(find.text('Ducada musiibada'), findsOneWidget);
      final arabic = find.textContaining('إِنَّا لِلَّهِ');
      expect(arabic, findsOneWidget);
      expect(Directionality.of(tester.element(arabic)), TextDirection.rtl);
    });

    for (final lang in AppLanguage.values) {
      testWidgets('illustration shows with caption, no review tag (${lang.code})', (tester) async {
        final s = await _settings(locale: lang.code, extra: {'lastGender': 'male'});
        await _pump(tester, s, _sizes[0]);
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await _tapScrolled(tester, l.categoryKafanTitle);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.start));
        await tester.pumpAndSettle();
        final step = s.content.stepsFor(GuidanceCategory.kafan, Gender.male).first;
        final ill = s.content.illustrationFor(step)!;
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.text(ill.caption.resolve(lang.code)), findsOneWidget);
        expect(find.text('Sawir lama ansixin'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    for (final lang in AppLanguage.values) {
      testWidgets('settings has no content-updates section (${lang.code})', (tester) async {
        final s = await _settings(locale: lang.code);
        await _pump(tester, s, _sizes[1]);
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await tester.tap(find.text(l.navSettings));
        await tester.pumpAndSettle();
        await _tapScrolledFind(tester, find.text(l.about));
        expect(find.text(l.updatesTitle), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    for (final lang in AppLanguage.values) {
      testWidgets('settings links to the privacy policy (${lang.code})', (tester) async {
        final s = await _settings(locale: lang.code);
        await _pump(tester, s, _sizes[1]);
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await tester.tap(find.text(l.navSettings));
        await tester.pumpAndSettle();
        // Fake the platform link opener: record the URL, report failure.
        final opened = <Object?>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('hagaha/external'),
          (call) async {
            opened.add(call.arguments);
            return false;
          },
        );
        addTearDown(() => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(const MethodChannel('hagaha/external'), null));
        await _tapScrolledFind(tester, find.text(l.privacyPolicy));
        await tester.tap(find.text(l.privacyPolicy));
        await tester.pumpAndSettle();
        expect(opened, [AppConstants.privacyPolicyUrl]);
        expect(find.text(l.linkOpenFailed), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('missing illustration asset falls back gracefully', (tester) async {
      final s = await _settings(extra: {'lastGender': 'male'});
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Marka qofku dhinto');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      // preparation.talqin has no illustration → no image and no empty box;
      // the instruction itself is shown at the top.
      expect(find.byType(SvgPicture), findsNothing);
      expect(find.byType(IllustrationFrame), findsNothing);
      expect(find.text('Ku xusuusi kalimada shahaadada'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no gender sheet for the at-death section', (tester) async {
      final s = await _settings();
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Marka qofku dhinto');
      await tester.pumpAndSettle();
      expect(find.text('Meydku nin miyaa mise dumar?'), findsNothing);
    });

    testWidgets('last step shows Finish and returns to Home', (tester) async {
      final s = await _settings(extra: {'lastGender': 'male'});
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Aasidda meydka');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      final n = s.content.stepsFor(GuidanceCategory.burial, Gender.male).length;
      for (var i = 0; i < n - 1; i++) {
        await tester.tap(find.text('Xiga'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Dhammee'));
      await tester.pumpAndSettle();
      // Back on Home (timeline visible), not on the step list of the stage.
      expect(find.text('Bilow'), findsNothing);
      expect(find.text('Marka qofku dhinto'), findsOneWidget);
    });
  });

  group('Release content gate', () {
    testWidgets('unapproved content is hidden; pending state shown', (tester) async {
      final s = await _settings(withSample: false, extra: {'lastGender': 'male'});
      await _pump(tester, s, _sizes[1]);
      await _tapScrolled(tester, 'Dhaqida meydka');
      await tester.pumpAndSettle();
      expect(find.text('Nuxurka waa la hubinayaa'), findsOneWidget);
    });

    test('LocalizedText falls back when a language is missing', () {
      const t = LocalizedText(so: '', ar: 'ع', en: 'E');
      expect(t.resolve('so'), 'E');
      expect(t.resolve('ar'), 'ع');
    });
  });
}

Future<void> _tapScrolled(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
}

Future<void> _tapScrolledFind(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 150,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last);
  await tester.pumpAndSettle();
}
