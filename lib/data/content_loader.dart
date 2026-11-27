import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/models.dart';
import 'content_repository.dart';
import 'content_store.dart';
import 'content_validator.dart';
import 'versions.dart';

/// Where the content in memory came from.
enum ContentOrigin { bundled, downloaded }

class LoadedContent {
  const LoadedContent(this.repository, this.origin);
  final ContentRepository repository;
  final ContentOrigin origin;
}

/// Startup loader (offline-first).
///
/// 1. If a downloaded pack is active, is NEWER than the bundled content, and
///    passes integrity + validation, use it.
/// 2. If the bundled content is the same or newer (e.g. after an app update),
///    use the bundled content and remove the outdated downloads.
/// 3. If the pack is damaged, roll back to the previous pack and try once more.
/// 4. Otherwise use the content bundled in the app — always available, even on
///    first launch without internet.
///
/// No network access happens here.
abstract final class ContentLoader {
  static Future<LoadedContent> load({ContentStore? store, AssetBundle? bundle}) async {
    final bundled = await ContentRepository.loadBundled(bundle);
    if (store != null) {
      try {
        await store.cleanStaging();
        for (var attempt = 0; attempt < 2; attempt++) {
          final pointer = await store.readPointer();
          if (pointer == null) break;
          if (compareContentVersions(bundled.manifest.contentVersion, pointer.version) >= 0) {
            debugPrint('ContentLoader: bundled ${bundled.manifest.contentVersion} '
                '>= downloaded ${pointer.version} — using bundled content');
            await store.resetToBundled();
            break;
          }
          final repo = await _fromStore(store, pointer.version);
          if (repo != null) return LoadedContent(repo, ContentOrigin.downloaded);
          debugPrint('ContentLoader: pack ${pointer.version} damaged — rolling back');
          await store.rollback();
        }
      } catch (e) {
        debugPrint('ContentLoader: store unavailable ($e) — using bundled content');
      }
    }
    return LoadedContent(bundled, ContentOrigin.bundled);
  }

  static Future<ContentRepository?> _fromStore(ContentStore store, String version) async {
    final pack = await store.readPack(version);
    if (pack == null) return null;
    try {
      final repo = ContentRepository.fromJson(
        manifestJson: pack.manifestJson,
        stepsJson: pack.docs['steps.json']!,
        duasJson: pack.docs['duas.json']!,
        sourcesJson: pack.docs['sources.json']!,
        illustrationsJson: pack.docs['illustrations.json'],
      );
      if (ContentValidator.validate(repo).any((i) => i.level == IssueLevel.error)) return null;
      return repo.withIllustrations([
        for (final ill in repo.allIllustrations) _resolve(ill, pack.dir),
      ]);
    } catch (e) {
      debugPrint('ContentLoader: pack $version invalid ($e)');
      return null;
    }
  }

  /// Use the downloaded copy if the pack contains it; otherwise keep the
  /// bundled asset path (unchanged illustrations are not re-downloaded).
  static Illustration _resolve(Illustration ill, Directory dir) {
    final local = File('${dir.path}/${ill.file}');
    return local.existsSync() ? ill.withFile(local.absolute.path) : ill;
  }
}
