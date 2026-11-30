// End-to-end flow on a real device / emulator (offline).
//
//   flutter test integration_test --dart-define=SHOW_DRAFT_CONTENT=true -d <device>
//
// With SHOW_DRAFT_CONTENT the unapproved (labelled) content is visible, so the
// full guidance flow can be exercised. Without it (store build) the test checks
// that only the "content under review" state is shown.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/content_repository.dart';
import 'package:hagahajanazada/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline: splash → home → guidance → settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Start from bundled content: remove packs left by earlier runs.
    final packs = Directory('${(await getApplicationSupportDirectory()).path}/content_packs');
    if (packs.existsSync()) packs.deleteSync(recursive: true);
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3)); // splash

    expect(find.text('Assalaamu calaykum'), findsOneWidget);

    // Open washing; choose woman if asked.
    await tester.tap(find.text('Dhaqida meydka'));
    await tester.pumpAndSettle();
    if (find.text('Haweeney').evaluate().isNotEmpty) {
      await tester.tap(find.text('Haweeney'));
      await tester.pumpAndSettle();
    }

    if (ContentRepository.reviewMode) {
      await tester.tap(find.text('Bilow'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xiga'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    } else {
      expect(find.text('Nuxurka waa la hubinayaa'), findsOneWidget);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Settings → switch to Arabic → RTL.
    await tester.tap(find.text('Dejinta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الْعَرَبِيَّةُ'));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(Scaffold).first)), TextDirection.rtl);
  });
}
