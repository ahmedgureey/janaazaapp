import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/core/theme/app_colors.dart';
import 'package:hagahajanazada/presentation/components/content_widgets.dart';
import 'package:hagahajanazada/presentation/components/step_progress_indicator.dart';
import 'package:hagahajanazada/presentation/screens/root_shell.dart';
import 'package:hagahajanazada/core/l10n/l10n.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Accessibility stress tests: system font scaling (200%), small and large
/// phones, Somali + Arabic (RTL), light + dark. Every screen is scrolled to
/// the end so lazily-built content is laid out too.

const _small = Size(320, 568);
const _large = Size(430, 932);

Future<AppSettings> _settings(String locale, {String theme = 'light', double appScale = 1.0}) async {
  SharedPreferences.setMockInitialValues({
    'locale': locale,
    'lastGender': 'female',
    'themeMode': theme,
    'textScale': appScale,
  });
  return AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
}

Future<void> _pump(WidgetTester tester, AppSettings s, Size size, {double systemScale = 1.0}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = systemScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
  await tester.pumpAndSettle();
}

final _vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);

/// Scrolls the front-most vertical list to its end, checking for layout errors.
Future<void> _scrollAll(WidgetTester tester, String where) async {
  for (var i = 0; i < 40; i++) {
    final scrollables = _vertical.hitTestable();
    if (scrollables.evaluate().isEmpty) break;
    final state = tester.state<ScrollableState>(scrollables.last);
    final before = state.position.pixels;
    await tester.drag(scrollables.last, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: where);
    _collectTruncated(tester, where);
    if (state.position.pixels == before) break;
  }
}

/// Brings [text] into the middle of the front-most list (clear of the bottom
/// navigation bar) and taps it.
Future<void> _tapInList(WidgetTester tester, String text) async {
  // Only inside the visible list (other tabs stay alive in an IndexedStack).
  final f = find.descendant(of: _vertical.hitTestable().last, matching: find.text(text));
  await tester.scrollUntilVisible(f, 200, scrollable: _vertical.hitTestable().last);
  await tester.pumpAndSettle();
  await Scrollable.ensureVisible(tester.element(f.last), alignment: 0.4);
  await tester.pumpAndSettle();
  await tester.tap(f.last);
  await tester.pumpAndSettle();
}

final truncated = <String>{};
void _collectTruncated(WidgetTester tester, String where) {
  for (final e in find.byType(RichText).hitTestable().evaluate()) {
    final r = e.renderObject;
    if (r is RenderParagraph && r.didExceedMaxLines) truncated.add('$where: ${r.text.toPlainText()}');
  }
}

Future<void> _visitEverything(WidgetTester tester, AppSettings s) async {
  final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  Future<void> back() async {
    // pageBack() looks for the English "Back" tooltip; tap the widget instead.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  await _scrollAll(tester, 'home');
  await tester.tap(find.text(l.navDuas).last);
  await tester.pumpAndSettle();
  await _scrollAll(tester, 'duas');
  await tester.tap(find.text(l.navSettings).last);
  await tester.pumpAndSettle();
  await _scrollAll(tester, 'settings');
  for (final sheet in [l.about]) {
    await _tapInList(tester, sheet);
    await _scrollAll(tester, sheet);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(l.navGuide).last);
  await tester.pumpAndSettle();

  // References (from Home).
  await tester.drag(_vertical.hitTestable().last, const Offset(0, 3000));
  await tester.pumpAndSettle();
  await _tapInList(tester, l.references);
  await _scrollAll(tester, 'references');
  await back();

  // Every stage: list, then every step page.
  for (final c in GuidanceCategory.values) {
    await tester.drag(_vertical.hitTestable().last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    final title = switch (c) {
      GuidanceCategory.preparation => l.categoryPreparationTitle,
      GuidanceCategory.ghusl => l.categoryGhuslTitle,
      GuidanceCategory.kafan => l.categoryKafanTitle,
      GuidanceCategory.janazah => l.categoryJanazahTitle,
      GuidanceCategory.burial => l.categoryBurialTitle,
    };
    await _tapInList(tester, title);
    await _scrollAll(tester, '$c list');
    await tester.tap(find.text(l.start));
    await tester.pumpAndSettle();
    final n = s.content.stepsFor(c, Gender.female).length;
    for (var i = 0; i < n; i++) {
      await _scrollAll(tester, '$c step ${i + 1}');
      if (i < n - 1) {
        await tester.tap(find.text(l.next));
        await tester.pumpAndSettle();
      }
    }
    await back();
    await back();
  }
  expect(tester.takeException(), isNull);
  // No label may be cut with "…" at large text sizes (titles, buttons, options).
  final cut = truncated.toList();
  truncated.clear();
  expect(cut, isEmpty, reason: 'truncated text');
}

void main() {
  group('200% system text, every screen, no layout errors', () {
    for (final lang in ['so', 'ar']) {
      for (final size in [_small, _large]) {
        testWidgets('$lang @ ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
          final s = await _settings(lang);
          await _pump(tester, s, size, systemScale: 2.0);
          await _visitEverything(tester, s);
        });
      }
    }
    testWidgets('dark theme, app text size max (so, small phone)', (tester) async {
      final s = await _settings('so', theme: 'dark', appScale: 1.4);
      await _pump(tester, s, _small, systemScale: 1.5);
      await _visitEverything(tester, s);
    });
  });
  group('Colour contrast (WCAG 2.2 AA)', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

    for (final dark in [false, true]) {
      final c = dark ? AppColors.darkScheme : AppColors.lightScheme;
      final bg = AppColors.backgroundFor(c.brightness);
      final mode = dark ? 'dark' : 'light';
      test('$mode: text >= 4.5:1', () {
        final pairs = <String, (Color, Color)>{
          'body on background': (c.onSurface, bg),
          'body on card': (c.onSurface, c.surface),
          'muted on background': (c.onSurfaceVariant, bg),
          'muted on card': (c.onSurfaceVariant, c.surface),
          'link/reference on tinted row': (c.primary, c.surfaceContainerLow),
          'primary button label': (c.onPrimary, c.primary),
          'tag on tag': (c.onPrimaryContainer, c.primaryContainer),
          'review/status text': dark
              ? (AppColors.warningContainer, over(AppColors.warning.withValues(alpha: 0.25), c.surface))
              : (AppColors.warning, AppColors.warningContainer),
        };
        pairs.forEach((name, p) => expect(ratio(p.$1, p.$2), greaterThanOrEqualTo(4.5), reason: '$mode $name'));
      });
      test('$mode: controls and icons >= 3:1', () {
        final pairs = <String, (Color, Color)>{
          'control border (outlined button, radio, segment) on card': (c.outline, c.surface),
          'control border on background': (c.outline, bg),
          'chevrons / list icons': (c.onSurfaceVariant, c.surface),
          'filled button on background': (c.primary, bg),
          'progress value vs track': (c.primary, c.primaryContainer),
          'selected card border': (c.primary, c.primaryContainer),
        };
        pairs.forEach((name, p) => expect(ratio(p.$1, p.$2), greaterThanOrEqualTo(3.0), reason: '$mode $name'));
      });
    }
  });

  group('Touch targets, labels and text contrast in every mode', () {
    Future<void> check(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    for (final (lang, theme) in [('so', 'dark'), ('ar', 'light'), ('ar', 'dark')]) {
      testWidgets('$lang $theme: home, stage list, step, duas, settings', (tester) async {
        final s = await _settings(lang, theme: theme);
        await _pump(tester, s, const Size(390, 844));
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
        await check(tester);
        await _tapInList(tester, l.categoryJanazahTitle);
        await check(tester);
        await tester.tap(find.text(l.start));
        await tester.pumpAndSettle();
        await check(tester);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.navDuas).last);
        await tester.pumpAndSettle();
        await check(tester);
        await tester.tap(find.text(l.navSettings).last);
        await tester.pumpAndSettle();
        await check(tester);
      });
    }

    testWidgets('step buttons stay >= 48 px and full width at 200% text', (tester) async {
      final s = await _settings('so');
      await _pump(tester, s, _small, systemScale: 2.0);
      await _tapInList(tester, 'Salaadda janaasada');
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      final prev = tester.getRect(find.widgetWithText(OutlinedButton, 'Kii hore'));
      final next = tester.getRect(find.widgetWithText(FilledButton, 'Xiga'));
      expect(prev.height, greaterThanOrEqualTo(48));
      expect(next.height, greaterThanOrEqualTo(48));
      expect(prev.width, greaterThan(_small.width * 0.8)); // stacked, not squeezed
      expect(next.top, greaterThan(prev.bottom)); // Previous first, then Next
    });
  });

  testWidgets('theme choice becomes a radio list at large text (no tiny labels)', (tester) async {
    final s = await _settings('so');
    await _pump(tester, s, _small, systemScale: 2.0);
    await tester.tap(find.text('Dejinta').last);
    await tester.pumpAndSettle();
    await _tapInList(tester, 'Mugdi');
    expect(find.byType(SegmentedButton<ThemeMode>), findsNothing);
    expect(find.byType(Radio<ThemeMode>), findsNWidgets(3));
    expect(s.themeMode, ThemeMode.dark);
  });

  group('Screen reader', () {
    testWidgets('headings, Arabic voice, live progress, image description', (tester) async {
      final handle = tester.ensureSemantics();
      final s = await _settings('so');
      await _pump(tester, s, const Size(390, 844));
      expect(tester.getSemantics(find.text('Dooro qaybta aad u baahan tahay')), isSemantics(isHeader: true));
      await tester.tap(find.text('Ducooyinka').last);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(find.text('Ducooyinka').first), isSemantics(isHeader: true));
      // Arabic religious text is tagged as Arabic so TalkBack/VoiceOver use an Arabic voice.
      final arabic = tester.getSemantics(find.byType(ArabicText).first);
      final attrs = arabic.attributedLabel.attributes;
      expect(attrs.whereType<LocaleStringAttribute>().single.locale, const Locale('ar'));
      expect(arabic.attributedLabel.string, isNotEmpty);

      await tester.tap(find.text('Hagaha').last);
      await tester.pumpAndSettle();
      await _tapInList(tester, 'Salaadda janaasada');
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      expect(tester.getSemantics(find.byType(StepProgressIndicator)), isSemantics(isLiveRegion: true));
      final step = s.content.stepsFor(GuidanceCategory.janazah, Gender.female).first;
      expect(tester.getSemantics(find.text(step.title.resolve('so'))), isSemantics(isHeader: true));
      // Step 2 has an illustration: its description is announced as an image.
      await tester.tap(find.text('Xiga'));
      await tester.pumpAndSettle();
      final illStep = s.content.stepsFor(GuidanceCategory.janazah, Gender.female)[1];
      final ill = s.content.illustrationFor(illStep)!;
      // The description (plus the "not approved" tag, read with it) is announced.
      expect(find.bySemanticsLabel(RegExp(RegExp.escape(ill.alt.resolve('so')))), findsOneWidget);
      handle.dispose();
    });

    testWidgets('step reading order: progress, title, instruction, references, buttons', (tester) async {
      final handle = tester.ensureSemantics();
      final s = await _settings('so');
      await _pump(tester, s, const Size(390, 2400)); // tall: whole page on screen
      await _tapInList(tester, 'Salaadda janaasada');
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      final step = s.content.stepsFor(GuidanceCategory.janazah, Gender.female).first;
      final labels = tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label).toList();
      int at(String text) {
        final i = labels.indexWhere((l) => l.contains(text));
        expect(i, isNot(-1), reason: 'not announced: $text');
        return i;
      }

      final order = [
        at('Tallaabo 1 /'),
        at(step.title.resolve('so')),
        at(step.description.resolve('so').substring(0, 20)),
        at('Tixraacyada'),
        at('Kii hore'),
        at('Xiga'),
      ];
      expect(order, [...order]..sort());
      handle.dispose();
    });

    testWidgets('logo is decorative: app name announced once on Home', (tester) async {
      final handle = tester.ensureSemantics();
      final s = await _settings('so');
      await _pump(tester, s, const Size(390, 844));
      final labels = tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label);
      expect(labels.where((l) => l.contains('Hagaha Janaasada')).length, 1);
      handle.dispose();
    });
  });

  group('Reduced motion (system "remove animations")', () {
    testWidgets('splash, page and step changes happen without animation', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final s = await _settings('so');
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(HagiddaApp(settings: s));
      await tester.pump(); // post-frame callback: straight to Home
      await tester.pump();
      expect(find.byType(RootShell), findsOneWidget);
      await tester.pumpAndSettle();

      await _tapInList(tester, 'Salaadda janaasada');
      await tester.tap(find.text('Bilow'));
      // Two frames: a new route is built off-stage for its first frame.
      await tester.pump();
      await tester.pump();
      // Already at its final place (no slide/fade in progress).
      final progress = find.byType(StepProgressIndicator);
      final rectNow = tester.getRect(progress);
      await tester.pumpAndSettle();
      expect(tester.getRect(progress), rectNow);
      expect(find.text('Tallaabo 1 / 7'), findsOneWidget);

      // Next step: jumps instead of sliding.
      await tester.tap(find.text('Xiga'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Tallaabo 2 / 7'), findsOneWidget);
      final page = tester.state<ScrollableState>(find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection != AxisDirection.down).first);
      expect(page.position.pixels, page.position.viewportDimension); // exactly page 2, no in-between
    });
  });
}
