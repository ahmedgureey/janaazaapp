// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content_loader.dart';
import '../data/content_store.dart';
import '../data/content_sync_service.dart';
import 'app_settings.dart';

/// Coordinates optional online content updates for the Settings screen.
///
/// * Never blocks startup: the automatic check runs after the first frame,
///   at most once per [autoInterval], and only when enabled.
/// * No popups: results are shown only in Settings.
/// * Automatic updates are applied the next time the app opens (the user is
///   never switched to new content mid-reading). A manual "Check now" applies
///   the new content immediately.
class ContentUpdateController extends ChangeNotifier {
  ContentUpdateController({
    required SharedPreferences prefs,
    required this.settings,
    this.service,
    this.store,
    DateTime Function()? clock,
  })  : _prefs = prefs,
        _clock = clock ?? DateTime.now;

  static const autoInterval = Duration(hours: 24);
  static const _kAuto = 'updates.auto';
  static const _kLastCheck = 'updates.lastCheck';
  static const _kLastSuccess = 'updates.lastSuccess';
  static const _kLastStatus = 'updates.lastStatus';
  static const _kPending = 'updates.pendingVersion';

  final SharedPreferences _prefs;
  final AppSettings settings;
  final ContentSyncService? service;
  final ContentStore? store;
  final DateTime Function() _clock;

  bool _checking = false;

  bool get isConfigured => service?.isConfigured ?? false;
  bool get checking => _checking;
  bool get autoUpdate => _prefs.getBool(_kAuto) ?? true;
  DateTime? get lastCheck => _date(_kLastCheck);
  DateTime? get lastSuccess => _date(_kLastSuccess);

  /// Version downloaded by an automatic check, used from the next launch.
  String? get pendingVersion {
    final v = _prefs.getString(_kPending);
    return v == settings.content.manifest.contentVersion ? null : v;
  }

  SyncStatus? get lastStatus {
    final n = _prefs.getString(_kLastStatus);
    if (n == null) return null;
    for (final s in SyncStatus.values) {
      if (s.name == n) return s;
    }
    return null;
  }

  Future<void> setAutoUpdate(bool v) async {
    await _prefs.setBool(_kAuto, v);
    notifyListeners();
  }

  Future<void> clearStatus() async {
    await _prefs.remove(_kLastStatus);
    notifyListeners();
  }

  /// Called once after startup. Does nothing unless enabled, configured and due.
  void autoCheckIfDue() {
    if (!autoUpdate || !isConfigured) return;
    final last = lastCheck;
    if (last != null && _clock().difference(last) < autoInterval) return;
    check(applyNow: false);
  }

  Future<SyncResult?> check({bool applyNow = true}) async {
    final svc = service;
    if (svc == null || _checking) return null;
    _checking = true;
    notifyListeners();
    try {
      // The pointer on disk is the truth; a stale "pending" flag (e.g. after a
      // rollback) must not block future updates.
      final onDisk = (await store?.readPointer())?.version;
      if (_prefs.getString(_kPending) != onDisk) await _prefs.remove(_kPending);
      final inMemory = settings.content.manifest.contentVersion;
      final current =
          onDisk != null && compareContentVersions(onDisk, inMemory) > 0 ? onDisk : inMemory;

      SyncResult result;
      try {
        result = await svc.checkAndUpdate(currentVersion: current);
      } catch (e) {
        result = SyncResult(SyncStatus.rejected, detail: 'unexpected: $e');
      }
      // "Check now" also applies a pack that an automatic check already
      // downloaded but that is not yet in memory.
      if (result.status == SyncStatus.upToDate && applyNow && current != inMemory) {
        result = SyncResult(SyncStatus.updated, version: current);
      }
      await _prefs.setString(_kLastCheck, _clock().toIso8601String());
      await _prefs.setString(_kLastStatus, result.status.name);
      if (result.status == SyncStatus.updated || result.status == SyncStatus.upToDate) {
        await _prefs.setString(_kLastSuccess, _clock().toIso8601String());
      }
      if (result.status == SyncStatus.updated) {
        if (applyNow) {
          final loaded = await ContentLoader.load(store: store);
          settings.replaceContent(loaded.repository, loaded.origin);
          await _prefs.remove(_kPending);
        } else {
          await _prefs.setString(_kPending, result.version!);
        }
      }
      debugPrint('Content update: $result');
      return result;
    } finally {
      _checking = false;
      notifyListeners();
    }
  }

  DateTime? _date(String key) {
    final v = _prefs.getString(key);
    return v == null ? null : DateTime.tryParse(v);
  }
}
