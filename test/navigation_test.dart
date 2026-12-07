import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:hagahajanazada/presentation/navigation.dart';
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

  testWidgets('next stage opens directly, no man/woman popup (default man)', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    await _tap(tester, find.text(_home)); // preparation: no gender variants
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _next(tester, s.content.stepsFor(GuidanceCategory.preparation, Gender.male).length - 1);
    await _scrollTo(tester, find.text('Qaybta xigta'));
    await _tap(tester, find.text('Dhaqida meydka'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(StepViewerScreen), findsOneWidget);
    expect(find.text('Yaa dhaqa ninka?'), findsNothing); // step 1 shown first
    expect(find.text('Xukunka dhaqidda meydka'), findsOneWidget);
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

  testWidgets('Home has no Information/References block; Settings has the contact card', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    await tester.drag(_vertical.last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Tixraacyada'), findsNothing);
    expect(find.text('Macluumaad'), findsNothing);
    await tester.tap(find.text('Dejinta'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('0612341376'));
    expect(find.text('Xiriirka'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('ahmedgureey2018@gmail.com'), findsOneWidget);
    expect(find.textContaining('Walaal'), findsNothing); // old message removed
  });

  testWidgets('system Back on Duas returns to the Guide tab instead of closing', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    int selected() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    await tester.tap(find.text('Ducooyin'));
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
    for (final title in ['Marka qofku dhinto', 'Dhaqida meydka', 'Kafanidda meydka', 'Salaadda janaasada', 'Aasidda meydka']) {
      await _tap(tester, find.text(title));
      expect(find.text('Bilow'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_home), findsOneWidget);
    }
  });

  testWidgets('step references are plain text: book and number, not tappable', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Salaadda janaasada'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    const ref = "Saxiix al-Bukhaari · Kitaabka Janaa'izta · Xadiis 1325";
    await _scrollTo(tester, find.text(ref));
    await tester.tap(find.text(ref), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget); // still on the step: tapping opened nothing
    expect(find.byType(StepViewerScreen), findsOneWidget);
    expect(find.text('Ducooyinka la xiriira'), findsNothing);
  });

  testWidgets('Duas: Rag / Dumar switches the wording where it differs', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await tester.tap(find.text('Ducooyin'));
    await tester.pumpAndSettle();
    final awf = s.content.duas().firstWhere((d) => d.id == 'dua.janazah_awf');
    final istirja = s.content.duas().firstWhere((d) => d.id == 'dua.istirja');
    expect(find.text('Rag'), findsOneWidget);
    expect(find.text('Dumar'), findsOneWidget);
    await _scrollTo(tester, find.byWidgetPredicate((w) => w is Semantics && w.properties.attributedLabel?.string == awf.arabicText));

    await tester.drag(_vertical.last, const Offset(0, 5000)); // back to the top
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dumar'));
    await tester.pumpAndSettle();
    expect(s.gender, Gender.female); // same choice as the guide
    await _scrollTo(tester, find.byWidgetPredicate((w) => w is Semantics && w.properties.attributedLabel?.string == awf.arabicTextFemale));
    expect(find.text(awf.translationFemale!.resolve('so')), findsOneWidget);
    // A dua that is the same for both keeps its single wording.
    expect(istirja.hasFemaleWording, isFalse);
  });

  test('female wording only swaps the masculine pronoun; Abu Salamah uses (fulan)', () {
    final repo = loadPack(showUnapproved: true);
    Dua d(String id) => repo.allDuas.firstWhere((x) => x.id == id);
    final awf = d('dua.janazah_awf');
    expect(awf.arabicText, contains('اغْفِرْ لَهُ'));
    expect(awf.arabicTextFemale, contains('اغْفِرْ لَهَا'));
    expect(awf.arabicTextFemale!.split(' ').length, awf.arabicText.split(' ').length);
    expect(d('dua.child').arabicTextFemale, contains('اجْعَلْهَا'));
    expect(d('dua.janazah_general').arabicTextFemale, endsWith('بَعْدَهَا'));
    final abu = d('dua.abu_salamah');
    expect(abu.arabicText, contains('لِـ(فُلَانٍ)'));
    expect(abu.arabicTextFemale, contains('لِـ(فُلَانَةَ)'));
    expect(abu.arabicText, isNot(contains('سَلَمَةَ')));
    for (final x in repo.allDuas.where((x) => !x.hasFemaleWording)) {
      expect(x.arabicFor(Gender.female), x.arabicText);
    }
  });

  testWidgets('no review banner, status tags or "not set up" message anywhere', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    expect(find.textContaining('Nooca dib-u-eegista'), findsNothing);
    await _tap(tester, find.text('Kafanidda meydka'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    expect(find.text('Sugaya hubin'), findsNothing);
    expect(find.text('Sawir lama ansixin'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dejinta').last);
    await tester.pumpAndSettle();
    await tester.drag(_vertical.last, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.textContaining('weli lama diyaarin'), findsNothing);
    expect(find.text('Cusboonaysiinta nuxurka'), findsNothing); // section removed
    // Re-added 2026-12-03: Google Play requires an in-app privacy policy link.
    expect(find.text('Siyaasadda asturnaanta'), findsOneWidget);
    expect(find.text('Ku saabsan'), findsOneWidget);
  });

  test('men/women differences come straight from the gender-specific steps', () {
    final repo = loadPack(showUnapproved: true);
    GuidanceStep step(String id) => repo.allSteps.firstWhere((x) => x.id == id);
    expect(repo.counterpart(step('ghusl.who_washes.male'))?.id, 'ghusl.who_washes.female');
    expect(repo.counterpart(step('kafan.female'))?.id, 'kafan.male');
    expect(repo.counterpart(step('janazah.position.male'))?.id, 'janazah.position.female');
    expect(repo.counterpart(step('ghusl.ruling')), isNull); // same for both
    final ghusl = repo.genderDifferences(GuidanceCategory.ghusl);
    expect(ghusl.length, 2); // who washes; hair (women only)
    expect(ghusl[1].$1, isNull);
    expect(ghusl[1].$2!.id, 'ghusl.female_hair');
    expect(repo.genderDifferences(GuidanceCategory.preparation), isEmpty);
  });

  testWidgets('step "who washes a man" also shows who washes a woman', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Dhaqida meydka'));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _next(tester, 1);
    expect(find.text('Yaa dhaqa ninka?'), findsOneWidget);
    await _scrollTo(tester, find.text('Haddii ay haweeney tahay'));
    expect(find.text('Yaa dhaqa haweeneyda?'), findsOneWidget);
  });

  testWidgets('stage list shows where men and women differ, side by side', (tester) async {
    final s = await _settings(prefs: {'lastGender': 'male'});
    await _pump(tester, s);
    await _tap(tester, find.text('Kafanidda meydka'));
    await _tap(tester, find.text('Farqiga ragga iyo dumarka'));
    expect(find.text('Kafanka ninka: saddex maro'), findsWidgets);
    expect(find.text('Kafanka haweeneyda: shan maro'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text(_home));
    expect(find.text('Farqiga ragga iyo dumarka'), findsNothing); // no differences here
  });

  testWidgets('Arabic text is labelled as Qur\'an or hadith evidence', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    await _tap(tester, find.text(_home));
    await tester.tap(find.text('Bilow'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Daliilka xadiiska'));
    expect(find.text('Qoraalka asalka ah'), findsNothing);
    final steps = s.content.stepsFor(GuidanceCategory.preparation, Gender.male);
    await _next(tester, steps.indexWhere((x) => x.id == 'preparation.istirja'));
    await _scrollTo(tester, find.text('Daliilka aayadda'));
    expect(find.text("Qur'aanka Kariimka · Suuradda Al-Baqara · Aayadda 156"), findsOneWidget);
  });

  testWidgets('Home shows Qur\'an 3:185 and the new section title', (tester) async {
    final s = await _settings();
    await _pump(tester, s);
    expect(find.text('كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ'), findsOneWidget);
    expect(find.text('Aal-Cimraan: 185'), findsOneWidget);
    expect(find.text('Dooro sida ay u kala horeeyaan'), findsOneWidget);
    expect(find.text('Qaybaha'), findsNothing);
  });

  test('first launch uses 120% text size; the user can still change it', () async {
    final s = await _settings();
    expect(s.textScale, 1.2);
    s.setTextScale(1.0);
    expect(s.textScale, 1.0);
  });
}
