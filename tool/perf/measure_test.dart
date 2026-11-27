// Indicative performance measurements (JIT test VM — a release AOT build is
// faster). Run:  flutter test tool/perf/measure_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/content_loader.dart';
import 'package:hagahajanazada/data/content_repository.dart';
import 'package:hagahajanazada/data/content_store.dart';
import 'package:hagahajanazada/data/content_validator.dart';
import 'package:hagahajanazada/domain/models.dart';

import '../../test/content_sync_test.dart' show DiskBundle;

int _median(List<int> xs) => (xs..sort())[xs.length ~/ 2];

void main() {
  test('measure', () async {
    String read(String f) => File(f).readAsStringSync();
    final docs = {
      for (final f in ['manifest', 'steps', 'duas', 'sources']) f: read('assets/content/$f.json'),
    };
    final ills = read(ContentRepository.illustrationManifest);

    ContentRepository parse() => ContentRepository.fromJson(
          manifestJson: docs['manifest']!, stepsJson: docs['steps']!, duasJson: docs['duas']!,
          sourcesJson: docs['sources']!, illustrationsJson: ills, showUnapproved: true,
        );

    for (var i = 0; i < 5; i++) {
      parse(); // warm-up
    }
    final parseUs = <int>[], validateUs = <int>[], loadUs = <int>[], filterUs = <int>[];
    final tmp = Directory.systemTemp.createTempSync('hj_perf_');
    for (var i = 0; i < 30; i++) {
      final sw = Stopwatch()..start();
      final repo = parse();
      parseUs.add(sw.elapsedMicroseconds);
      sw.reset();
      ContentValidator.validate(repo);
      validateUs.add(sw.elapsedMicroseconds);
      sw.reset();
      for (final c in GuidanceCategory.values) {
        repo.stepsFor(c, Gender.female);
      }
      filterUs.add(sw.elapsedMicroseconds);
      sw.reset();
      await ContentLoader.load(store: ContentStore(tmp), bundle: DiskBundle());
      loadUs.add(sw.elapsedMicroseconds);
    }
    tmp.deleteSync(recursive: true);

    final bytes = docs.values.fold<int>(0, (s, d) => s + d.length) + ills.length;
    // ignore: avoid_print
    print('PERF content_json_chars=$bytes '
        'parse_median_us=${_median(parseUs)} validate_median_us=${_median(validateUs)} '
        'filter_all_categories_median_us=${_median(filterUs)} startup_load_median_us=${_median(loadUs)}');
  });
}
