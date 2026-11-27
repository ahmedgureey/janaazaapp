import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/content_loader.dart';
import 'package:hagahajanazada/data/content_store.dart';
import 'package:hagahajanazada/data/content_sync_service.dart';
import 'package:hagahajanazada/domain/models.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Serves real project assets as the "bundled" assets.
class DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final f = File(key);
    if (!f.existsSync()) throw StateError('missing asset $key');
    final bytes = f.readAsBytesSync();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }
}

const base = 'https://updates.example.org/content';

/// TEST-ONLY remote pack built from the real content, with every item marked
/// approved so it passes the publication gate. Never written to assets/.
class FakeRemote {
  FakeRemote({this.version = '2026.12.10-1'}) {
    Map<String, dynamic> j(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;
    steps = j('assets/content/steps.json');
    duas = j('assets/content/duas.json');
    sources = j('assets/content/sources.json');
    ills = j('assets/illustrations/illustrations.json');
    const approved = {
      'status': 'approved',
      'reviewers': [
        {'name': 'Test Scholar', 'role': 'scholar', 'date': '2026-12-01'},
      ],
    };
    void approve(Map<String, dynamic> item) {
      item['verification'] = approved;
      for (final r in [...?item['sources'] as List?, ...?(item['differences'] as Map?)?['sources'] as List?]) {
        (r as Map)['checked_online'] = true;
      }
    }

    for (final s in steps['steps'] as List) {
      approve(s as Map<String, dynamic>);
    }
    for (final d in duas['duas'] as List) {
      approve(d as Map<String, dynamic>);
    }
    for (final i in ills['illustrations'] as List) {
      (i as Map)['status'] = 'approved';
    }
  }

  final String version;
  late Map<String, dynamic> steps, duas, sources, ills;
  final Map<String, List<int>> files = {};
  final List<Map<String, dynamic>> assets = [];
  Map<String, dynamic> manifestOverrides = {};
  int requests = 0;

  List<int> _bytes(Object o) => utf8.encode(jsonEncode(o));
  String _sha(List<int> b) => sha256.convert(b).toString();

  /// Adds an asset that is NOT identical to the bundled one.
  void addAsset(String localPath, List<int> bytes) {
    files['$version/$localPath'] = bytes;
    assets.add({'path': localPath, 'url_path': '$version/$localPath', 'sha256': _sha(bytes), 'size': bytes.length});
  }

  Map<String, List<int>> build() {
    final out = <String, List<int>>{...files};
    final meta = <String, dynamic>{};
    for (final (name, obj) in [
      ('steps.json', steps),
      ('duas.json', duas),
      ('sources.json', sources),
      ('illustrations.json', ills),
    ]) {
      final b = _bytes(obj);
      out['$version/$name'] = b;
      meta[name] = {'url_path': '$version/$name', 'sha256': _sha(b), 'size': b.length};
    }
    final manifest = {
      'schema_version': 2,
      'content_version': version,
      'last_updated': '2026-12-10',
      'min_app_version': '1.0.0',
      'published': true,
      'files': meta,
      'assets': assets,
      ...manifestOverrides,
    };
    out['manifest.json'] = _bytes(manifest);
    return out;
  }

  /// [failOn]: request number (1-based) that throws a connection error.
  /// [corrupt]: path whose bytes are altered in transit.
  http.Client client({int? failOn, String? corrupt, int status = 200, Duration? delay}) {
    final served = build();
    return MockClient((req) async {
      requests++;
      if (delay != null) await Future<void>.delayed(delay);
      if (failOn != null && requests == failOn) throw http.ClientException('connection lost');
      if (status != 200) return http.Response('err', status);
      final rel = req.url.toString().substring(base.length + 1);
      final body = served[rel];
      if (body == null) return http.Response('not found', 404);
      final bytes = rel == corrupt ? [...body.take(body.length - 1), 0x20] : body;
      return http.Response.bytes(bytes, 200);
    });
  }
}

void main() {
  late Directory tmp;
  late ContentStore store;
  final bundle = DiskBundle();

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('hj_sync_');
    store = ContentStore(tmp);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  ContentSyncService svc(http.Client c, {String url = base, String app = '1.0.0'}) => ContentSyncService(
        store: store, baseUrl: url, appVersion: app, client: c, bundle: bundle,
        timeout: const Duration(milliseconds: 300),
      );

  // Read from the bundled manifest so content-version bumps don't break tests.
  final bundledVersion = (jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map)['content_version'] as String;

  Future<bool> noStaging() async => !(await Directory('${tmp.path}/content_packs').exists()) ||
      !(await Directory('${tmp.path}/content_packs').list().any((e) => e.path.contains('staging-')));

  group('offline-first startup', () {
    test('first launch without internet uses bundled content', () async {
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.origin, ContentOrigin.bundled);
      expect(loaded.repository.manifest.contentVersion, bundledVersion);
      expect(loaded.repository.allSteps, isNotEmpty);
    });

    test('no store (e.g. web) still loads bundled content', () async {
      final loaded = await ContentLoader.load(bundle: bundle);
      expect(loaded.origin, ContentOrigin.bundled);
    });
  });

  group('sync', () {
    test('not configured → no network at all', () async {
      final remote = FakeRemote();
      final r = await svc(remote.client(), url: '').checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.notConfigured);
      expect(remote.requests, 0);
    });

    test('non-https base URL is rejected', () async {
      final remote = FakeRemote();
      final r = await svc(remote.client(), url: 'http://insecure.example.org').checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(remote.requests, 0);
    });

    test('successful update activates and survives restart', () async {
      final remote = FakeRemote();
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.updated, reason: r.detail);
      expect((await store.readPointer())!.version, '2026.12.10-1');
      expect(await noStaging(), isTrue);

      // "Restart": a fresh store + loader reads the activated pack.
      final loaded = await ContentLoader.load(store: ContentStore(tmp), bundle: bundle);
      expect(loaded.origin, ContentOrigin.downloaded);
      expect(loaded.repository.manifest.contentVersion, '2026.12.10-1');
      expect(loaded.repository.allSteps.every((s) => s.isApproved), isTrue);
    });

    test('unchanged illustrations are not downloaded (only manifest + 4 files)', () async {
      final remote = FakeRemote();
      for (final i in remote.ills['illustrations'] as List) {
        final path = (i as Map)['file'] as String;
        final b = File(path).readAsBytesSync();
        remote.assets.add({'path': path, 'url_path': '${remote.version}/$path', 'sha256': sha256.convert(b).toString(), 'size': b.length});
      }
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.updated, reason: r.detail);
      expect(remote.requests, 5);
    });

    test('changed illustration is downloaded and used from disk', () async {
      final remote = FakeRemote();
      final svg = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360"><rect width="640" height="360" fill="#F1F7F4"/></svg>');
      remote.addAsset('assets/illustrations/burial/burial_soil.svg', svg);
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.updated, reason: r.detail);
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      final soil = loaded.repository.allIllustrations.firstWhere((i) => i.id == 'burial_soil');
      expect(loaded.origin, ContentOrigin.downloaded);
      expect(soil.isLocalFile, isTrue, reason: soil.file);
      expect(File(soil.file).readAsBytesSync(), svg);
      final other = loaded.repository.allIllustrations.firstWhere((i) => i.id == 'ghusl_privacy');
      expect(other.isLocalFile, isFalse, reason: 'unchanged → bundled asset');
    });

    test('same or older remote version → up to date, nothing downloaded', () async {
      final remote = FakeRemote(version: bundledVersion);
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.upToDate);
      expect(remote.requests, 1);
    });

    test('corrupted file (checksum mismatch) is rejected', () async {
      final remote = FakeRemote();
      final r = await svc(remote.client(corrupt: '2026.12.10-1/steps.json')).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(await store.readPointer(), isNull);
      expect(await noStaging(), isTrue);
    });

    test('invalid JSON in manifest is rejected', () async {
      final client = MockClient((_) async => http.Response('{not json', 200));
      final r = await svc(client).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
    });

    test('unapproved religious content is never synchronized', () async {
      final remote = FakeRemote();
      ((remote.steps['steps'] as List).first as Map)['verification'] = {'status': 'pending_verification', 'reviewers': <Object>[]};
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(r.detail, contains('unapproved'));
      expect(await store.readPointer(), isNull);
    });

    test('unpublished manifest is rejected', () async {
      final remote = FakeRemote()..manifestOverrides = {'published': false};
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
    });

    test('duplicate IDs (validator error) are rejected', () async {
      final remote = FakeRemote();
      final list = remote.steps['steps'] as List;
      list.add(jsonDecode(jsonEncode(list.first)));
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(r.detail, contains('validator'));
    });

    test('incompatible schema or app version is rejected', () async {
      final a = FakeRemote()..manifestOverrides = {'schema_version': 99};
      expect((await svc(a.client()).checkAndUpdate(currentVersion: bundledVersion)).status, SyncStatus.rejected);
      final b = FakeRemote()..manifestOverrides = {'min_app_version': '9.0.0'};
      expect((await svc(b.client()).checkAndUpdate(currentVersion: bundledVersion)).status, SyncStatus.rejected);
    });

    test('missing remote illustration is rejected', () async {
      final remote = FakeRemote();
      ((remote.ills['illustrations'] as List).first as Map)['file'] = 'assets/illustrations/burial/does_not_exist.svg';
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(r.detail, contains('missing illustration'));
    });

    test('path traversal in asset path is rejected', () async {
      final remote = FakeRemote()..addAsset('assets/illustrations/../../evil.svg', utf8.encode('<svg/>'));
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
    });

    test('backend unavailable (HTTP 503) → serverError, content unchanged', () async {
      final r = await svc(FakeRemote().client(status: 503)).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.serverError);
      expect(await store.readPointer(), isNull);
    });

    test('no connection → offline', () async {
      final r = await svc(FakeRemote().client(failOn: 1)).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.offline);
    });

    test('slow connection beyond timeout → offline, nothing changed', () async {
      final r = await svc(FakeRemote().client(delay: const Duration(seconds: 1))).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.offline);
      expect(await store.readPointer(), isNull);
    });

    test('interruption during download keeps the previous working version', () async {
      // First a good update to v1 …
      final v1 = FakeRemote(version: '2026.12.10-1');
      expect((await svc(v1.client()).checkAndUpdate(currentVersion: bundledVersion)).status, SyncStatus.updated);
      // … then v2 drops the connection on its 3rd request.
      final v2 = FakeRemote(version: '2026.12.20-1');
      // Change two files so they must really be downloaded (identical files
      // are reused from the active pack without any request).
      (((v2.steps['steps'] as List).first as Map)['title'] as Map)['en'] = 'Changed title';
      (((v2.duas['duas'] as List).first as Map)['title'] as Map)['en'] = 'Changed title';
      final r = await svc(v2.client(failOn: 3)).checkAndUpdate(currentVersion: '2026.12.10-1');
      expect(r.status, SyncStatus.offline);
      expect((await store.readPointer())!.version, '2026.12.10-1');
      expect(await noStaging(), isTrue);
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.repository.manifest.contentVersion, '2026.12.10-1');
    });

    test('a later successful update keeps one previous version for rollback', () async {
      await svc(FakeRemote(version: '2026.12.10-1').client()).checkAndUpdate(currentVersion: bundledVersion);
      await svc(FakeRemote(version: '2026.12.20-1').client()).checkAndUpdate(currentVersion: '2026.12.10-1');
      final p = (await store.readPointer())!;
      expect(p.version, '2026.12.20-1');
      expect(p.previous, '2026.12.10-1');
    });
  });

  group('recovery', () {
    test('damaged active pack rolls back to the previous one', () async {
      await svc(FakeRemote(version: '2026.12.10-1').client()).checkAndUpdate(currentVersion: bundledVersion);
      await svc(FakeRemote(version: '2026.12.20-1').client()).checkAndUpdate(currentVersion: '2026.12.10-1');
      File('${store.packDir('2026.12.20-1').path}/steps.json').writeAsStringSync('tampered');
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.origin, ContentOrigin.downloaded);
      expect(loaded.repository.manifest.contentVersion, '2026.12.10-1');
    });

    test('damaged only pack falls back to bundled content', () async {
      await svc(FakeRemote().client()).checkAndUpdate(currentVersion: bundledVersion);
      File('${store.packDir('2026.12.10-1').path}/duas.json').deleteSync();
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.origin, ContentOrigin.bundled);
      expect(loaded.repository.manifest.contentVersion, bundledVersion);
    });

    test('corrupt pointer file falls back to bundled content', () async {
      Directory('${tmp.path}/content_packs').createSync(recursive: true);
      File('${tmp.path}/content_packs/active.json').writeAsStringSync('{{{');
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.origin, ContentOrigin.bundled);
    });

    test('leftover staging from a crash is cleaned at startup', () async {
      final s = store.stagingDir('2026.12.10-1')..createSync(recursive: true);
      File('${s.path}/steps.json').writeAsStringSync('partial');
      await ContentLoader.load(store: store, bundle: bundle);
      expect(s.existsSync(), isFalse);
    });

    test('unsafe version strings cannot escape the packs folder', () {
      expect(() => store.packDir('../../etc'), throwsFormatException);
    });
  });

  test('version comparison', () {
    expect(compareContentVersions('2026.12.10-1', '2026.11.26-1'), greaterThan(0));
    expect(compareContentVersions('2026.11.26-2', '2026.11.26-1'), greaterThan(0));
    expect(compareContentVersions('2026.11.26-1', '2026.11.26-1'), 0);
    expect(compareAppVersions('1.0.0', '1.2.0'), lessThan(0));
    expect(Gender.both, isNotNull); // models import used
    // Absurdly long numbers must not throw.
    expect(compareContentVersions('2026.12.10-${'9' * 40}', '2026.11.26-1'), greaterThan(0));
  });

  group('independent audit regressions', () {
    test('newer bundled content (app update) beats an older downloaded pack', () async {
      await svc(FakeRemote(version: '2026.12.10-1').client()).checkAndUpdate(currentVersion: bundledVersion);
      final newer = _ManifestOverrideBundle('2027.01.15-1');
      final loaded = await ContentLoader.load(store: store, bundle: newer);
      expect(loaded.origin, ContentOrigin.bundled);
      expect(loaded.repository.manifest.contentVersion, '2027.01.15-1');
      expect(await store.readPointer(), isNull, reason: 'outdated packs removed');
    });

    test('malformed manifest values end as rejected, never throw', () async {
      for (final o in <Map<String, dynamic>>[
        {'content_version': '2026.12.10-${'9' * 40}'},
        {'content_version': '2026.12.10-1234567'},
        {'min_app_version': '1.${'9' * 40}'},
        {'min_app_version': 7},
      ]) {
        final r = await svc((FakeRemote()..manifestOverrides = o).client()).checkAndUpdate(currentVersion: bundledVersion);
        expect(r.status, SyncStatus.rejected, reason: '$o → ${r.detail}');
      }
    });

    test('oversized response is aborted while streaming', () async {
      final huge = MockClient.streaming((req, _) async => http.StreamedResponse(
            Stream.fromIterable(List.generate(400, (_) => List<int>.filled(1024, 32))),
            200,
          ));
      final r = await svc(huge).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(r.detail, contains('exceeds'));
    });

    test('url_path with odd characters is rejected', () async {
      final remote = FakeRemote();
      final b = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360"/>');
      remote.assets.add({
        'path': 'assets/illustrations/burial/burial_soil.svg',
        'url_path': '${remote.version}/assets/%2e%2e/x.svg?y',
        'sha256': sha256.convert(b).toString(),
        'size': b.length,
      });
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
    });

    test('assets differing only by letter case are rejected', () async {
      final b = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360"/>');
      final remote = FakeRemote()
        ..addAsset('assets/illustrations/burial/a.svg', b)
        ..addAsset('assets/illustrations/burial/A.svg', b);
      final r = await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion);
      expect(r.status, SyncStatus.rejected);
      expect(r.detail, contains('duplicate'));
    });

    test('a tampered downloaded illustration invalidates the pack at startup', () async {
      final remote = FakeRemote();
      final svg = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360"><rect width="1" height="1"/></svg>');
      remote.addAsset('assets/illustrations/burial/burial_soil.svg', svg);
      expect((await svc(remote.client()).checkAndUpdate(currentVersion: bundledVersion)).status, SyncStatus.updated);
      File('${store.packDir(remote.version).path}/assets/illustrations/burial/burial_soil.svg')
          .writeAsStringSync('<svg>tampered</svg>');
      final loaded = await ContentLoader.load(store: store, bundle: bundle);
      expect(loaded.origin, ContentOrigin.bundled);
    });
  });
}

/// Serves real assets, but reports a newer bundled content_version.
class _ManifestOverrideBundle extends DiskBundle {
  _ManifestOverrideBundle(this.version);
  final String version;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'assets/content/manifest.json') {
      final m = jsonDecode(File(key).readAsStringSync()) as Map<String, dynamic>;
      m['content_version'] = version;
      return jsonEncode(m);
    }
    return super.loadString(key, cache: cache);
  }
}
