import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/application/app_settings.dart';
import 'package:hagahajanazada/application/content_update_controller.dart';
import 'package:hagahajanazada/data/content_loader.dart';
import 'package:hagahajanazada/data/content_store.dart';
import 'package:hagahajanazada/data/content_sync_service.dart';
import 'package:hagahajanazada/data/preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content_sync_test.dart' show DiskBundle, FakeRemote, base;

final bundled = (jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map)['content_version'] as String;

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('hj_ctrl_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<(ContentUpdateController, AppSettings, FakeRemote)> make({
    String url = base,
    Map<String, Object> prefs = const {},
    DateTime? now,
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final p = await PreferencesRepository.create();
    final store = ContentStore(tmp);
    final loaded = await ContentLoader.load(store: store, bundle: DiskBundle());
    final settings = AppSettings(p, loaded.repository, contentOrigin: loaded.origin);
    final remote = FakeRemote();
    final ctrl = ContentUpdateController(
      prefs: p.raw,
      settings: settings,
      store: store,
      service: ContentSyncService(
        store: store, baseUrl: url, appVersion: '1.0.0', client: remote.client(), bundle: DiskBundle(),
      ),
      clock: () => now ?? DateTime(2026, 12, 11, 10),
    );
    settings.updates = ctrl;
    return (ctrl, settings, remote);
  }

  test('not configured: auto check makes no requests', () async {
    final (ctrl, _, remote) = await make(url: '');
    expect(ctrl.isConfigured, isFalse);
    ctrl.autoCheckIfDue();
    await Future<void>.delayed(Duration.zero);
    expect(remote.requests, 0);
  });

  test('auto check is skipped when disabled or checked within 24 h', () async {
    final (a, _, ra) = await make(prefs: {'updates.auto': false});
    a.autoCheckIfDue();
    await Future<void>.delayed(Duration.zero);
    expect(ra.requests, 0);

    final (b, _, rb) = await make(prefs: {'updates.lastCheck': DateTime(2026, 12, 11, 2).toIso8601String()});
    b.autoCheckIfDue();
    await Future<void>.delayed(Duration.zero);
    expect(rb.requests, 0);
  });

  test('manual check applies new content immediately', () async {
    final (ctrl, settings, _) = await make();
    final r = await ctrl.check(applyNow: true);
    expect(r!.status, SyncStatus.updated, reason: r.detail);
    expect(settings.content.manifest.contentVersion, '2026.12.10-1');
    expect(settings.contentOrigin, ContentOrigin.downloaded);
    expect(ctrl.lastStatus, SyncStatus.updated);
    expect(ctrl.lastSuccess, isNotNull);
  });

  test('automatic update is applied on next launch, not mid-session', () async {
    final (ctrl, settings, _) = await make();
    await ctrl.check(applyNow: false);
    expect(settings.content.manifest.contentVersion, bundled);
    expect(ctrl.pendingVersion, '2026.12.10-1');
    // Next launch:
    final loaded = await ContentLoader.load(store: ContentStore(tmp), bundle: DiskBundle());
    expect(loaded.repository.manifest.contentVersion, '2026.12.10-1');
  });

  test('a stale pending flag (pack rolled back) does not block updates', () async {
    final (ctrl, settings, _) = await make(prefs: {'updates.pendingVersion': '2026.12.10-1'});
    // No pack on disk: the flag is stale. The check must still download.
    final r = await ctrl.check(applyNow: true);
    expect(r!.status, SyncStatus.updated, reason: r.detail);
    expect(settings.content.manifest.contentVersion, '2026.12.10-1');
    expect(ctrl.pendingVersion, isNull);
  });

  test('"Check now" applies a pack an automatic check already downloaded', () async {
    final (ctrl, settings, _) = await make();
    await ctrl.check(applyNow: false);
    expect(settings.content.manifest.contentVersion, bundled);
    final r = await ctrl.check(applyNow: true);
    expect(r!.status, SyncStatus.updated);
    expect(settings.content.manifest.contentVersion, '2026.12.10-1');
  });

  test('clear status removes the last result', () async {
    final (ctrl, _, _) = await make(url: base);
    await ctrl.check();
    await ctrl.clearStatus();
    expect(ctrl.lastStatus, isNull);
  });
}
