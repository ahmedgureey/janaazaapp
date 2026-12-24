import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/app_update_check.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const base = 'https://hagejanaazo.example.test';
const playUrl = 'https://play.google.com/store/apps/details?id=com.hage.janaazo';

void main() {
  late List<http.Request> requests;

  MockClient reply(Object body, {int status = 200}) => MockClient((req) async {
        requests.add(req);
        return http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
      });

  AppUpdateCheck check(http.Client c, {String url = base, String? platform = 'android', int build = 1}) =>
      AppUpdateCheck(baseUrl: url, platform: platform, build: build, client: c);

  Map<String, Object> rule(Object minBuild, [Object storeUrl = playUrl, Object? latestBuild]) =>
      {'platform': 'android', 'min_build': minBuild, 'latest_build': latestBuild ?? minBuild, 'store_url': storeUrl};

  setUp(() => requests = []);

  test('not configured: no network, no update', () async {
    final c = reply(rule(2));
    expect(await check(c, url: '').check(), isNull);
    expect(await check(c, platform: null).check(), isNull);
    expect(requests, isEmpty);
  });

  test('non-https URL is never called', () async {
    final c = reply(rule(2));
    expect(await check(c, url: 'http://hagejanaazo.example.test').check(), isNull);
    expect(requests, isEmpty);
  });

  test('build below min_build: update required, store URL returned', () async {
    final c = reply(rule(2));
    final update = await check(c, build: 1).check();
    expect(update?.storeUrl, playUrl);
    expect(update?.forced, isTrue);
    expect(update?.title, '');
    final req = requests.single;
    expect(req.url.host, 'hagejanaazo.example.test');
    expect(req.url.path, '/api/app-versions');
    expect(req.url.queryParameters, {'platform': 'android'});
  });

  test('sends nothing but the platform (no build number, no IDs, no keys)', () async {
    final c = reply(rule(2));
    await check(c, url: '$base/', platform: 'ios', build: 7).check();
    final req = requests.single;
    expect(req.url.toString(), '$base/api/app-versions?platform=ios');
    expect(req.headers.keys.where((h) => h.toLowerCase() == 'apikey' || h.toLowerCase() == 'authorization'), isEmpty);
  });

  test('build equal to or above min_build and latest_build: no update', () async {
    expect(await check(reply(rule(2)), build: 2).check(), isNull);
    expect(await check(reply(rule(2)), build: 3).check(), isNull);
  });

  test('below latest_build but not min_build: optional update', () async {
    final update = await check(reply(rule(2, playUrl, 5)), build: 3).check();
    expect(update?.forced, isFalse);
    expect(update?.storeUrl, playUrl);
    expect(await check(reply(rule(2, playUrl, 5)), build: 5).check(), isNull);
  });

  test('admin title and message are passed on, trimmed and capped', () async {
    final body = {...rule(4), 'title': '  Cusbooneysii  ', 'message': 'x' * 500};
    final update = await check(reply(body), build: 1).check();
    expect(update?.title, 'Cusbooneysii');
    expect(update?.message.length, 400);
    final noText = await check(reply({...rule(4), 'title': 7, 'message': null}), build: 1).check();
    expect(noText?.title, '');
    expect(noText?.message, '');
  });

  test('fails open: offline, errors, bad data or missing rule never block the app', () async {
    final offline = MockClient((_) async => throw http.ClientException('no network'));
    expect(await check(offline).check(), isNull);
    expect(await check(reply({'error': 'x'}, status: 500)).check(), isNull);
    expect(await check(reply({'error': 'no update rule'}, status: 404)).check(), isNull);
    expect(await check(reply([rule(9)])).check(), isNull);
    expect(await check(reply(rule('x'))).check(), isNull);
    expect(await check(reply(rule(9, 'http://insecure.example'))).check(), isNull);
    expect(await check(reply({'min_build': 9})).check(), isNull);
  });
}
