import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/app.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/data/app_update_check.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  testWidgets('a required update replaces the whole app', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final s = AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
    tester.view.physicalSize = const Size(320, 568); // smallest phone: no overflow
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
    await tester.pumpAndSettle();
    expect(find.text('Update needed'), findsNothing);

    s.appUpdate = const AppUpdate(storeUrl: 'https://play.google.com/store/apps/details?id=com.hage.janaazo', forced: true);
    await tester.pumpAndSettle();
    expect(find.text('Update needed'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Guide'), findsNothing); // home navigation is hidden

    // The phone could not open the store: the hint shows.
    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('hagaha/external'), (call) async {
      opened.add(call.arguments);
      return false;
    });
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(opened, ['https://play.google.com/store/apps/details?id=com.hage.janaazo']);
    expect(find.textContaining('Could not open the store'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin text replaces the default text on the update screen', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final s = AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
    await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
    await tester.pumpAndSettle();
    s.appUpdate = const AppUpdate(storeUrl: 'https://example.test', forced: true, title: 'Custom title', message: 'Custom message');
    await tester.pumpAndSettle();
    expect(find.text('Custom title'), findsOneWidget);
    expect(find.text('Custom message'), findsOneWidget);
    expect(find.text('Update needed'), findsNothing);
    s.dismissOptionalUpdate(); // a forced update cannot be closed
    await tester.pumpAndSettle();
    expect(find.text('Custom title'), findsOneWidget);
  });

  testWidgets('an optional update shows a card that can be closed', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final s = AppSettings(await PreferencesRepository.create(), loadPack(showUnapproved: true));
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(HagiddaApp(settings: s, showSplash: false));
    await tester.pumpAndSettle();

    s.appUpdate = const AppUpdate(storeUrl: 'https://example.test', forced: false);
    await tester.pumpAndSettle();
    expect(find.text('New version available'), findsOneWidget);
    expect(find.text('Guide'), findsWidgets); // the app stays usable
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('New version available'), findsNothing);
    expect(s.appUpdate, isNull);
    expect(tester.takeException(), isNull);
  });
}
