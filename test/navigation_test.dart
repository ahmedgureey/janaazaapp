import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:hagahajanazada/presentation/navigation.dart';
import 'package:hagahajanazada/presentation/screens/duas_screen.dart';
import 'package:hagahajanazada/presentation/screens/references_screen.dart';
import 'package:hagahajanazada/presentation/screens/step_viewer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// User-journey tests: forward and back navigation through the guidance,
/// links between steps and duas, the next-stage link, and tab Back behaviour.

Future<AppSettings> _settings({Map<String, Object> prefs = const {}, bool reviewer = true}) async {
  SharedPreferences.setMockInitialValues(prefs);
  return AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: reviewer));
}

Future<void> _pump(WidgetTester tester, AppSettings s) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
  await tester.pumpAndSettle();
}

final _vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 150, scrollable: _vertical.last);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await _scrollTo(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.text('Xiga'));
    await tester.pumpAndSettle();
  }
}

const _home = 'Marka qofku dhinto'; // first stage on the Home timeline

void main() {
  test('stage order follows the funeral procedure', () {
    expect(nextStage(GuidanceCategory.preparation), GuidanceCategory.ghusl);
    expect(nextStage(GuidanceCategory.ghusl), GuidanceCategory.kafan);
    expect(nextStage(GuidanceCategory.kafan), GuidanceCategory.janazah);
    expect(nextStage(GuidanceCategory.janazah), GuidanceCategory.burial);
    expect(nextStage(GuidanceCategory.burial), isNull);
  });

  test('related duas come from a shared reference, never invented', () {
    final repo = loadPack(showUnapproved: true);
    Set<String> ids(String stepId) =>
        repo.relatedDuas(repo.allSteps.firstWhere((s) => s.id == stepId)).map((d) => d.id).toSet();
    expect(ids('janazah.takbir3'), {'dua.janazah_awf', 'dua.janazah_general'});
    expect(ids('preparation.istirja'), {'dua.istirja'});
    expect(ids('burial.placing'), {'dua.burial_placing'});
    expect(ids('ghusl.ruling'), isEmpty);
    // Store build with nothing approved: no links to hidden duas.
    final store = loadPack(showUnapproved: false);
    for (final s in store.allSteps) {
      expect(store.relatedDuas(s), isEmpty);
    }
  });

  testWidgets('stage list links to its duas; Back returns to the list', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Salaadda janaasada'));
    final awf = s.content.duas().firstWhere((d) => d.id == 'dua.janazah_awf');
    await _tap(tester, find.text(awf.title.resolve('so')));
    expect(find.byType(DuasScreen), findsOneWidget);
    expect(find.text(awf.arabicText), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Bilow'), findsOneWidget);
  });

  testWidgets('a step links to the dua of the same hadith', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Salaadda janaasada'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    final steps = s.content.stepsFor(GuidanceCategory.janazah, Gender.male);
    final i = steps.indexWhere((x) => x.id == 'janazah.takbir3');
    await _next(tester, i);
    await _scrollTo(tester, find.text('Ducooyinka la xiriira'));
    final awf = s.content.duas().firstWhere((d) => d.id == 'dua.janazah_awf');
    await _tap(tester, find.text(awf.title.resolve('so')));
    expect(find.text(awf.arabicText), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Back on the same step, progress kept.
    expect(find.text('Tallaabo ${i + 1} / ${steps.length}'), findsOneWidget);
  });

  testWidgets('end of a stage continues to the next; Back goes list → Home', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Kafanidda meydka'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _next(tester, s.content.stepsFor(GuidanceCategory.kafan, Gender.male).length - 1);
    await _scrollTo(tester, find.text('Qaybta xigta'));
    await _tap(tester, find.text('Salaadda janaasada'));

    // Directly on step 1 of the funeral prayer (no Home trip, no extra Start tap).
    final n = s.content.stepsFor(GuidanceCategory.janazah, Gender.male).length;
    expect(find.byType(StepViewerScreen), findsOneWidget);
    expect(find.text('Tallaabo 1 / $n'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Bilow'), findsOneWidget); // funeral-prayer step list
    expect(find.text('Salaadda janaasada'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(_home), findsOneWidget); // Home — the shrouding stage is not left behind
    expect(tester.takeException(), isNull);
  });

  testWidgets('next stage asks for man/woman first when not chosen yet', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    await _tap(tester, find.text(_home)); // preparation: no gender variants
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _next(tester, s.content.stepsFor(GuidanceCategory.preparation, Gender.male).length - 1);
    await _scrollTo(tester, find.text('Qaybta xigta'));
    await _tap(tester, find.text('Maydhidda meydka'));
    expect(find.text('Nin'), findsOneWidget); // gender sheet
    await tester.tap(find.text('Nin'));
    await tester.pumpAndSettle();
    expect(s.gender, Gender.male);
    expect(find.byType(StepViewerScreen), findsOneWidget);
  });

  testWidgets('burial is the last stage: no next-stage link', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'female'});
    await _pump(tester, s);
    await _tap(tester, find.text('Aasidda meydka'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _next(tester, s.content.stepsFor(GuidanceCategory.burial, Gender.female).length - 1);
    await _scrollTo(tester, find.text('Tixraacyada'));
    expect(find.text('Qaybta xigta'), findsNothing);
  });

  testWidgets('references open from Home and are no longer duplicated in Settings', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    await _tap(tester, find.text('Tixraacyada'));
    expect(find.byType(ReferencesScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dejinta'));
    await tester.pumpAndSettle();
    await tester.drag(_vertical.last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Tixraacyada'), findsNothing);
  });

  testWidgets('system Back on Duas returns to the Guide tab instead of closing', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    int selected() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    await tester.tap(find.text('Ducooyinka').last);
    await tester.pumpAndSettle();
    expect(selected(), 1);
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue); // the app did not close
    expect(selected(), 0);
    // A second Back on the Guide tab is left to the system (closes the app).
    expect(await tester.binding.handlePopRoute(), isFalse);
  });

  testWidgets('store build (nothing approved): every stage opens a clear pending page', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'}, reviewer: false);
    await _pump(tester, s);
    for (final title in ['Marka qofku dhinto', 'Maydhidda meydka', 'Kafanidda meydka', 'Salaadda janaasada', 'Aasidda meydka']) {
      await _tap(tester, find.text(title));
      expect(find.text('Bilow'), findsNothing);
      expect(find.text('Ducooyinka la xiriira'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_home), findsOneWidget);
    }
  });
}
