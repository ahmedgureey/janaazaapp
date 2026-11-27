import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// On-device storage for downloaded content packs (Phase 5).
///
/// Layout under [root]:
/// ```
/// content_packs/
///   active.json                 {"version": "...", "previous": "..."}
///   <version>/                  one folder per installed pack
///     manifest.json             remote manifest (with sha256 per file)
///     steps.json duas.json sources.json illustrations.json
///     assets/illustrations/...  downloaded illustration files
///   staging-<version>/          temporary, deleted on success or failure
/// ```
///
/// Activation swaps `active.json` with write-temp-then-rename, so a crash at
/// any point leaves either the old or the new pack active, never a mix. The
/// bundled pack inside the app is always the final fallback.
class ContentStore {
  ContentStore(this.root);

  final Directory root;

  static const contentFiles = ['steps.json', 'duas.json', 'sources.json', 'illustrations.json'];

  Directory get _packs => Directory('${root.path}/content_packs');
  File get _pointer => File('${_packs.path}/active.json');

  Directory packDir(String version) => Directory('${_packs.path}/${_safe(version)}');
  Directory stagingDir(String version) => Directory('${_packs.path}/staging-${_safe(version)}');

  /// Version strings come from the network: allow only safe characters so a
  /// malicious value can never escape the packs folder.
  static String _safe(String v) {
    if (!RegExp(r'^[0-9A-Za-z.\-]{1,40}$').hasMatch(v)) {
      throw FormatException('unsafe version string: $v');
    }
    return v;
  }

  /// Currently active downloaded version, or null (= bundled content).
  Future<ActivePointer?> readPointer() async {
    try {
      if (!await _pointer.exists()) return null;
      final j = jsonDecode(await _pointer.readAsString()) as Map<String, dynamic>;
      return ActivePointer(version: j['version'] as String, previous: j['previous'] as String?);
    } catch (e) {
      debugPrint('ContentStore: unreadable pointer ($e) — using bundled content');
      return null;
    }
  }

  Future<void> _writePointer(ActivePointer? p) async {
    await _packs.create(recursive: true);
    if (p == null) {
      if (await _pointer.exists()) await _pointer.delete();
      return;
    }
    final tmp = File('${_pointer.path}.tmp');
    await tmp.writeAsString(jsonEncode({'version': p.version, 'previous': p.previous}), flush: true);
    await tmp.rename(_pointer.path); // atomic replace on the same volume
  }

  /// Reads the JSON documents of an installed pack after re-verifying every
  /// file against the sha256 recorded in its manifest. Returns null if the
  /// pack is missing or damaged.
  Future<StoredPack?> readPack(String version) async {
    try {
      final dir = packDir(version);
      final manifestFile = File('${dir.path}/manifest.json');
      if (!await manifestFile.exists()) return null;
      final manifestJson = await manifestFile.readAsString();
      final manifest = jsonDecode(manifestJson) as Map<String, dynamic>;
      final files = (manifest['files'] as Map<String, dynamic>);
      final docs = <String, String>{};
      for (final name in contentFiles) {
        final meta = files[name] as Map<String, dynamic>?;
        if (meta == null) return null;
        final f = File('${dir.path}/$name');
        if (!await f.exists()) return null;
        final bytes = await f.readAsBytes();
        if (sha256.convert(bytes).toString() != meta['sha256']) return null;
        docs[name] = utf8.decode(bytes);
      }
      // Downloaded illustrations are re-verified too. (Assets that matched the
      // bundled copy were never downloaded and are served from the bundle.)
      for (final a in (manifest['assets'] as List? ?? const [])) {
        final meta = a as Map<String, dynamic>;
        final f = File('${dir.path}/${meta['path']}');
        if (!await f.exists()) continue;
        if (sha256.convert(await f.readAsBytes()).toString() != meta['sha256']) return null;
      }
      return StoredPack(version: version, dir: dir, manifestJson: manifestJson, docs: docs);
    } catch (e) {
      debugPrint('ContentStore: pack $version unreadable ($e)');
      return null;
    }
  }

  /// Moves a fully verified staging folder into place and activates it.
  /// Keeps exactly one previous pack for rollback; older ones are removed.
  Future<void> activate(String version) async {
    final staging = stagingDir(version);
    final target = packDir(version);
    if (await target.exists()) await target.delete(recursive: true);
    await staging.rename(target.path);

    final old = await readPointer();
    await _writePointer(ActivePointer(version: version, previous: old?.version));

    // Housekeeping: keep active + previous only. Best-effort: the new pack is
    // already active, so a locked folder must not turn success into failure.
    final keep = {_safe(version), if (old != null) _safe(old.version)};
    try {
      await for (final e in _packs.list()) {
        final name = _name(e);
        if (e is Directory && !keep.contains(name)) {
          try {
            await e.delete(recursive: true);
          } catch (err) {
            debugPrint('ContentStore: could not remove old pack $name ($err)');
          }
        }
      }
    } catch (err) {
      debugPrint('ContentStore: housekeeping skipped ($err)');
    }
  }

  static String _name(FileSystemEntity e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last;

  /// Falls back to the previous pack (or bundled content if none).
  Future<void> rollback() async {
    final p = await readPointer();
    if (p == null) return;
    final prev = p.previous;
    if (prev != null && await readPack(prev) != null) {
      await _writePointer(ActivePointer(version: prev, previous: null));
    } else {
      await _writePointer(null);
    }
  }

  /// Removes downloaded packs and returns to the bundled content.
  Future<void> resetToBundled() async {
    await _writePointer(null);
    if (await _packs.exists()) await _packs.delete(recursive: true);
  }

  /// Deletes leftover staging folders from interrupted updates.
  Future<void> cleanStaging() async {
    if (!await _packs.exists()) return;
    await for (final e in _packs.list()) {
      if (e is Directory && _name(e).startsWith('staging-')) {
        await e.delete(recursive: true);
      }
    }
  }
}

@immutable
class ActivePointer {
  const ActivePointer({required this.version, this.previous});
  final String version;
  final String? previous;
}

@immutable
class StoredPack {
  const StoredPack({required this.version, required this.dir, required this.manifestJson, required this.docs});
  final String version;
  final Directory dir;
  final String manifestJson;
  final Map<String, String> docs;
}
