import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/app_update_check.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const base = 'https://example.supabase.co';
const playUrl = 'https://play.google.com/store/apps/details?id=com.hage.janaazo';

void main() {
  late List<http.Request> requests;

  MockClient reply(Object body, {int status = 200}) => MockClient((req) async {
        requests.add(req);
        return http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
      });

  AppUpdateCheck check(http.Client c, {String url = base, String key = 'pk', String? platform = 'android', int build = 1}) =>
      AppUpdateCheck(baseUrl: url, apiKey: key, platform: platform, build: build, client: c);

  setUp(() => requests = []);

  test('not configured: no network, no update', () async {
    final c = reply([]);
    expect(await check(c, url: '').requiredUpdateUrl(), isNull);
    expect(await check(c, key: '').requiredUpdateUrl(), isNull);
    expect(await check(c, platform: null).requiredUpdateUrl(), isNull);
    expect(requests, isEmpty);
  });

  test('non-https URL is never called', () async {
    final c = reply([]);
    expect(await check(c, url: 'http://example.supabase.co').requiredUpdateUrl(), isNull);
    expect(requests, isEmpty);
  });

  test('build below min_build: update required, store URL returned', () async {
    final c = reply([{'min_build': 2, 'store_url': playUrl}]);
    expect(await check(c, build: 1).requiredUpdateUrl(), playUrl);
    final req = requests.single;
    expect(req.url.path, '/rest/v1/app_versions');
    expect(req.url.queryParameters['platform'], 'eq.android');
    expect(req.headers['apikey'], 'pk');
  });

  test('build equal to or above min_build: no update', () async {
    expect(await check(reply([{'min_build': 2, 'store_url': playUrl}]), build: 2).requiredUpdateUrl(), isNull);
    expect(await check(reply([{'min_build': 2, 'store_url': playUrl}]), build: 3).requiredUpdateUrl(), isNull);
  });

  test('fails open: offline, errors, bad data or missing row never block the app', () async {
    final offline = MockClient((_) async => throw http.ClientException('no network'));
    expect(await check(offline).requiredUpdateUrl(), isNull);
    expect(await check(reply({'message': 'x'}, status: 500)).requiredUpdateUrl(), isNull);
    expect(await check(reply([])).requiredUpdateUrl(), isNull);
    expect(await check(reply([{'min_build': 'x', 'store_url': playUrl}])).requiredUpdateUrl(), isNull);
    expect(await check(reply([{'min_build': 9, 'store_url': 'http://insecure.example'}])).requiredUpdateUrl(), isNull);
    expect(await check(reply([{'min_build': 9}])).requiredUpdateUrl(), isNull);
  });
}
