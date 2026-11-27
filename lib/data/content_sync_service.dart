import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'content_repository.dart';
import 'content_store.dart';
import 'content_validator.dart';
import 'versions.dart';

export 'versions.dart';

enum SyncStatus {
  /// No update URL compiled into this build — updates are switched off.
  notConfigured,

  /// Remote version is not newer than the active one.
  upToDate,

  /// A new pack was downloaded, verified and activated.
  updated,

  /// No connection, timeout or interrupted download. Nothing changed.
  offline,

  /// Server answered with an error. Nothing changed.
  serverError,

  /// Remote content failed verification (hash, schema, validator, approval,
  /// missing illustration, incompatible app version). Nothing changed.
  rejected,
}

@immutable
class SyncResult {
  const SyncResult(this.status, {this.version, this.detail});
  final SyncStatus status;
  final String? version;

  /// Technical reason (for logs/tests; not shown verbatim to users).
  final String? detail;

  @override
  String toString() => 'SyncResult(${status.name}, $version, $detail)';
}

class _Reject implements Exception {
  _Reject(this.reason);
  final String reason;
}

/// Downloads approved content updates from a static HTTPS location.
///
/// Remote layout (produced by `tool/publish/build_pack.js`):
/// ```
/// <base>/manifest.json            latest published manifest
/// <base>/<version>/steps.json ... versioned, immutable files
/// <base>/<version>/assets/illustrations/...
/// ```
/// Works with any static host (Supabase Storage public bucket, GitHub Pages,
/// S3/CloudFront). No API keys or user accounts are involved.
class ContentSyncService {
  ContentSyncService({
    required this.store,
    required this.baseUrl,
    required this.appVersion,
    http.Client? client,
    AssetBundle? bundle,
    this.timeout = const Duration(seconds: 20),
  })  : _client = client ?? http.Client(),
        _bundle = bundle ?? rootBundle;

  /// Set at build time: `--dart-define=CONTENT_BASE_URL=https://…`.
  /// Empty (the default) disables updates entirely.
  static const configuredBaseUrl = String.fromEnvironment('CONTENT_BASE_URL');

  static const supportedSchemas = {2};
  static const maxManifestBytes = 256 * 1024;
  static const maxFileBytes = 5 * 1024 * 1024;
  static const maxAssets = 300;

  final ContentStore store;
  final String baseUrl;
  final String appVersion;
  final Duration timeout;
  final http.Client _client;
  final AssetBundle _bundle;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Future<SyncResult> checkAndUpdate({required String currentVersion}) async {
    if (!isConfigured) return const SyncResult(SyncStatus.notConfigured);
    if (!baseUrl.startsWith('https://')) {
      return const SyncResult(SyncStatus.rejected, detail: 'base URL must be https');
    }

    // 1. Manifest
    final String manifestJson;
    final Map<String, dynamic> manifest;
    try {
      manifestJson = utf8.decode(await _get('manifest.json', maxManifestBytes));
      manifest = jsonDecode(manifestJson) as Map<String, dynamic>;
    } on _Offline catch (e) {
      return SyncResult(SyncStatus.offline, detail: e.reason);
    } on _HttpError catch (e) {
      return SyncResult(SyncStatus.serverError, detail: e.reason);
    } on _Reject catch (e) {
      return SyncResult(SyncStatus.rejected, detail: e.reason);
    } catch (e) {
      return SyncResult(SyncStatus.rejected, detail: 'manifest unreadable: $e');
    }

    // Any malformed value must end as `rejected`, never as an exception.
    final String version;
    final Directory staging;
    try {
      version = _checkManifest(manifest);
      if (compareContentVersions(version, currentVersion) <= 0) {
        return SyncResult(SyncStatus.upToDate, version: currentVersion);
      }
      staging = store.stagingDir(version);
    } on _Reject catch (e) {
      return SyncResult(SyncStatus.rejected, detail: e.reason);
    } catch (e) {
      return SyncResult(SyncStatus.rejected, detail: 'invalid manifest: $e');
    }

    // 2. Download into staging, verify, activate.
    try {
      if (await staging.exists()) await staging.delete(recursive: true);
      await staging.create(recursive: true);

      final files = manifest['files'] as Map<String, dynamic>;
      final docs = <String, String>{};
      final active = await _activePack();
      for (final name in ContentStore.contentFiles) {
        final meta = _fileMeta(files[name], name);
        final bytes = await _fetchVerified(meta, reuse: active?.dir, localName: name);
        await File('${staging.path}/$name').writeAsBytes(bytes, flush: true);
        docs[name] = utf8.decode(bytes);
      }

      final repo = ContentRepository.fromJson(
        manifestJson: manifestJson,
        stepsJson: docs['steps.json']!,
        duasJson: docs['duas.json']!,
        sourcesJson: docs['sources.json']!,
        illustrationsJson: docs['illustrations.json'],
        showUnapproved: false,
      );
      _checkContent(repo);
      await _fetchAssets(manifest, repo, staging, active?.dir);

      await File('${staging.path}/manifest.json').writeAsString(manifestJson, flush: true);
      await store.activate(version);
      return SyncResult(SyncStatus.updated, version: version);
    } on _Offline catch (e) {
      await _discard(staging);
      return SyncResult(SyncStatus.offline, detail: e.reason);
    } on _HttpError catch (e) {
      await _discard(staging);
      return SyncResult(SyncStatus.serverError, detail: e.reason);
    } on _Reject catch (e) {
      await _discard(staging);
      return SyncResult(SyncStatus.rejected, detail: e.reason);
    } catch (e) {
      await _discard(staging);
      return SyncResult(SyncStatus.rejected, detail: 'invalid content: $e');
    }
  }

  // ---------------------------------------------------------------- checks

  String _checkManifest(Map<String, dynamic> m) {
    final schema = m['schema_version'];
    if (schema is! int || !supportedSchemas.contains(schema)) {
      throw _Reject('unsupported schema_version $schema');
    }
    if (m['published'] != true) throw _Reject('manifest is not marked published');
    final version = m['content_version'];
    if (version is! String || !RegExp(r'^\d{4}\.\d{2}\.\d{2}-\d{1,6}$').hasMatch(version)) {
      throw _Reject('bad content_version $version');
    }
    final minApp = m['min_app_version'];
    if (minApp != null && (minApp is! String || !RegExp(r'^\d{1,4}(\.\d{1,4}){0,3}$').hasMatch(minApp))) {
      throw _Reject('bad min_app_version $minApp');
    }
    if (minApp is String && compareAppVersions(appVersion, minApp) < 0) {
      throw _Reject('requires app $minApp (have $appVersion)');
    }
    if (m['files'] is! Map) throw _Reject('manifest has no files');
    return version;
  }

  /// Only approved, error-free content may be activated.
  void _checkContent(ContentRepository repo) {
    final errors = ContentValidator.validate(repo).where((i) => i.level == IssueLevel.error).toList();
    if (errors.isNotEmpty) throw _Reject('validator: ${errors.first}');
    final unapproved = [
      ...repo.allSteps.where((s) => !s.isApproved).map((s) => s.id),
      ...repo.allDuas.where((d) => !d.isApproved).map((d) => d.id),
      ...repo.allIllustrations.where((i) => !i.isApproved).map((i) => i.id),
    ];
    if (unapproved.isNotEmpty) throw _Reject('unapproved items: ${unapproved.take(3).join(', ')}');
    if (repo.allSteps.isEmpty) throw _Reject('empty content');
  }

  Future<void> _fetchAssets(
    Map<String, dynamic> manifest,
    ContentRepository repo,
    Directory staging,
    Directory? reuse,
  ) async {
    final assets = (manifest['assets'] as List?) ?? const [];
    if (assets.length > maxAssets) throw _Reject('too many assets');
    final listed = <String>{};
    final lowered = <String>{};
    for (final a in assets) {
      final meta = _fileMeta(a, '');
      final path = meta.path;
      if (!path.startsWith('assets/illustrations/') || path.contains('..') || path.contains('\\')) {
        throw _Reject('illegal asset path $path');
      }
      // Case-insensitive: iOS/APFS and Windows would map both to one file.
      if (!listed.add(path) || !lowered.add(path.toLowerCase())) throw _Reject('duplicate asset $path');
      // Unchanged bundled illustration → keep using the bundled copy.
      if (await _bundledMatches(path, meta.sha256)) continue;
      final bytes = await _fetchVerified(meta, reuse: reuse, localName: path);
      final out = File('${staging.path}/$path');
      await out.parent.create(recursive: true);
      await out.writeAsBytes(bytes, flush: true);
    }
    // Every illustration must be available: downloaded now or bundled.
    for (final ill in repo.allIllustrations) {
      if (listed.contains(ill.file)) continue;
      if (!await _bundledExists(ill.file)) throw _Reject('missing illustration ${ill.id}');
    }
  }

  // --------------------------------------------------------------- network

  Future<Uint8List> _fetchVerified(_FileMeta meta, {Directory? reuse, String? localName}) async {
    if (meta.size > maxFileBytes) throw _Reject('${meta.path} too large');
    // Avoid re-downloading files that are identical to the active pack.
    if (reuse != null) {
      final local = File('${reuse.path}/${localName ?? meta.path}');
      if (await local.exists()) {
        final bytes = await local.readAsBytes();
        if (sha256.convert(bytes).toString() == meta.sha256) return bytes;
      }
    }
    final bytes = await _get(meta.urlPath, maxFileBytes);
    if (bytes.length != meta.size) throw _Reject('${meta.path}: size mismatch');
    if (sha256.convert(bytes).toString() != meta.sha256) throw _Reject('${meta.path}: checksum mismatch');
    return bytes;
  }

  Future<Uint8List> _get(String relative, int maxBytes) async {
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final uri = Uri.parse(base).resolve(relative);
    if (uri.scheme != 'https') throw _Reject('non-https URL $uri');
    try {
      // Stream with a running byte count so an oversized or endless response
      // is aborted early instead of being buffered in memory.
      final res = await _client.send(http.Request('GET', uri)).timeout(timeout);
      if (res.statusCode != 200) throw _HttpError('HTTP ${res.statusCode} for $relative');
      if ((res.contentLength ?? 0) > maxBytes) throw _Reject('$relative exceeds $maxBytes bytes');
      final out = BytesBuilder(copy: false);
      await for (final chunk in res.stream.timeout(timeout)) {
        out.add(chunk);
        if (out.length > maxBytes) throw _Reject('$relative exceeds $maxBytes bytes');
      }
      return out.takeBytes();
    } on TimeoutException {
      throw _Offline('timeout fetching $relative');
    } on SocketException catch (e) {
      throw _Offline('socket: ${e.message}');
    } on http.ClientException catch (e) {
      throw _Offline('connection: ${e.message}');
    } on HandshakeException catch (e) {
      throw _Offline('TLS: ${e.message}');
    }
  }

  // ----------------------------------------------------------------- utils

  /// Manifest entry → metadata. `path` is the local relative path (defaults to
  /// [localDefault]); `url_path` is the location relative to the base URL.
  _FileMeta _fileMeta(Object? raw, String localDefault) {
    if (raw is! Map) throw _Reject('missing metadata for ${localDefault.isEmpty ? 'asset' : localDefault}');
    final path = raw['path'] ?? (localDefault.isEmpty ? null : localDefault);
    final url = raw['url_path'] ?? path;
    final sha = raw['sha256'];
    final size = raw['size'];
    if (path is! String || url is! String || sha is! String || size is! int ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
      throw _Reject('bad metadata for ${path ?? 'asset'}');
    }
    if (url.contains('..') || url.startsWith('/') || !RegExp(r'^[A-Za-z0-9._/-]+$').hasMatch(url)) {
      throw _Reject('illegal url_path $url');
    }
    return _FileMeta(path: path, urlPath: url, sha256: sha, size: size);
  }

  Future<StoredPack?> _activePack() async {
    final p = await store.readPointer();
    return p == null ? null : store.readPack(p.version);
  }

  Future<bool> _bundledMatches(String path, String sha) async {
    try {
      final data = await _bundle.load(path);
      return sha256.convert(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)).toString() == sha;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _bundledExists(String path) async {
    try {
      await _bundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _discard(Directory staging) async {
    try {
      if (await staging.exists()) await staging.delete(recursive: true);
    } catch (_) {}
  }
}

class _FileMeta {
  _FileMeta({required this.path, required this.urlPath, required this.sha256, required this.size});

  /// Local relative path (e.g. `steps.json`, `assets/illustrations/x.svg`).
  final String path;

  /// Path relative to the base URL (e.g. `2026.12.10-1/steps.json`).
  final String urlPath;
  final String sha256;
  final int size;
}

class _Offline implements Exception {
  _Offline(this.reason);
  final String reason;
}

class _HttpError implements Exception {
  _HttpError(this.reason);
  final String reason;
}
