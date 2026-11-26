import 'dart:convert';
import 'dart:io';

import 'package:hagahajanazada/data/content_repository.dart';

/// Loads the real bundled content pack (and illustration manifest) from disk.
ContentRepository loadPack({required bool showUnapproved}) {
  String read(String f) => File('assets/content/$f').readAsStringSync();
  return ContentRepository.fromJson(
    manifestJson: read('manifest.json'),
    stepsJson: read('steps.json'),
    duasJson: read('duas.json'),
    sourcesJson: read('sources.json'),
    illustrationsJson: File(ContentRepository.illustrationManifest).readAsStringSync(),
    showUnapproved: showUnapproved,
  );
}

/// Raw decoded JSON of a content file.
Map<String, dynamic> rawJson(String file) =>
    jsonDecode(File('assets/content/$file').readAsStringSync()) as Map<String, dynamic>;
