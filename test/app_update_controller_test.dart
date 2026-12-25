import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/application/app_update_controller.dart';
import 'package:hagahajanazada/data/app_update_check.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const store = 'https://play.google.com/store/apps/details?id=com.hage.janaazo';

void main() {
  late AppSettings settings;
  late SharedPreferences prefs;
  late http.Client server;
  var time = DateTime(2026, 12, 24, 12);
  var calls = 0;

  http.Client answer(Object body, {int status = 200}) => MockClient((_) async {
        calls++;
        return http.Response(jsonEncode(body), status);
      });
  final offline = MockClient((_) async {
    calls++;
    throw http.ClientException('offline');
  });

  AppUpdateController controller({int build = 4}) => AppUpdateController(
        prefs: prefs,
        settings: settings,
        build: build,
        now: () => time,
        check: AppUpdateCheck(baseUrl: 'https://admin.example.test', platform: 'android', build: build, client: server),
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settings = AppSettings(PreferencesRepository(prefs), loadPack(showUnapproved: true));
    time = DateTime(2026, 12, 24, 12);
    calls = 0;
  });

  test('forced update is remembered and shown offline on the next launch', () async {
    server = answer({'min_build': 5, 'latest_build': 5, 'store_url': store, 'title': 'T'});
    await controller().refresh(force: true);
    expect(settings.appUpdate?.forced, isTrue);

    // Next launch, no network: still forced, with the admin's title.
    settings = AppSettings(PreferencesRepository(prefs), loadPack(showUnapproved: true));
    server = offline;
    final c = controller()..restore();
    expect(settings.appUpdate?.forced, isTrue);
    expect(settings.appUpdate?.title, 'T');
    await c.refresh(force: true);
    expect(settings.appUpdate?.forced, isTrue); // an error does not lift it
  });

  test('after updating, the remembered force is cleared', () async {
    server = answer({'min_build': 5, 'latest_build': 5, 'store_url': store});
    await controller(build: 4).refresh(force: true);
    settings = AppSettings(PreferencesRepository(prefs), loadPack(showUnapproved: true));
    controller(build: 5).restore();
    expect(settings.appUpdate, isNull);
    expect(prefs.getKeys().where((k) => k.startsWith('forcedUpdate.')), isEmpty);
  });

  test('admin turning force off lifts it at the next answer', () async {
    server = answer({'min_build': 5, 'latest_build': 5, 'store_url': store});
    await controller().refresh(force: true);
    server = answer({'min_build': 1, 'latest_build': 4, 'store_url': store});
    await controller().refresh(force: true);
    expect(settings.appUpdate, isNull);
    expect(prefs.getKeys().where((k) => k.startsWith('forcedUpdate.')), isEmpty);
  });

  test('coming back to the app checks again, at most every 10 minutes', () async {
    server = answer({'min_build': 1, 'latest_build': 4, 'store_url': store});
    final c = controller();
    await c.refresh(force: true);
    await c.refresh();
    expect(calls, 1);
    time = time.add(const Duration(minutes: 11));
    await c.refresh();
    expect(calls, 2);
  });

  test('while locked, coming back checks at once and lifts the lock', () async {
    var min = 6;
    server = MockClient((_) async => http.Response(jsonEncode({'min_build': min, 'latest_build': min, 'store_url': store}), 200));
    final c = controller(build: 5);
    await c.refresh(force: true);
    expect(settings.appUpdate?.forced, isTrue);
    min = 5; // the admin corrects the rule; no 10-minute wait
    await c.refresh();
    expect(settings.appUpdate, isNull);
  });

  test('a closed optional card stays closed for this session', () async {
    server = answer({'min_build': 1, 'latest_build': 5, 'store_url': store});
    final c = controller();
    await c.refresh(force: true);
    expect(settings.appUpdate?.forced, isFalse);
    settings.dismissOptionalUpdate();
    await c.refresh(force: true);
    expect(settings.appUpdate, isNull);
  });
}
