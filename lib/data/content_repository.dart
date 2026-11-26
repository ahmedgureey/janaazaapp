// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/models.dart';

/// Read-only access to the bundled, offline content pack in `assets/content/`.
///
/// Visibility rule (FR-13):
/// * Store builds show **only `approved`** items.
/// * Reviewer builds (debug, or `--dart-define=SHOW_DRAFT_CONTENT=true`) show
///   everything except `rejected`, always with a visible status badge.
class ContentRepository {
  ContentRepository({
    List<GuidanceStep> steps = const [],
    List<Dua> duas = const [],
    List<Source> sources = const [],
    this.manifest = ContentManifest.empty,
    bool? showUnapproved,
  })  : _steps = steps,
        _duas = duas,
        _sources = sources,
        _showUnapproved = showUnapproved ?? reviewMode;

  /// Debug builds, or builds made with `--dart-define=SHOW_DRAFT_CONTENT=true`
  /// for content reviewers. Store builds must never set this flag.
  static const bool reviewMode = kDebugMode || bool.fromEnvironment('SHOW_DRAFT_CONTENT');

  static const assetDir = 'assets/content';

  final List<GuidanceStep> _steps;
  final List<Dua> _duas;
  final List<Source> _sources;
  final ContentManifest manifest;
  final bool _showUnapproved;

  bool get showsUnapproved => _showUnapproved;

  /// Parses the JSON documents of a content pack.
  factory ContentRepository.fromJson({
    required String manifestJson,
    required String stepsJson,
    required String duasJson,
    required String sourcesJson,
    bool? showUnapproved,
  }) {
    List<dynamic> list(String json, String key) =>
        (jsonDecode(json) as Map<String, dynamic>)[key] as List<dynamic>;
    return ContentRepository(
      manifest: ContentManifest.fromJson(jsonDecode(manifestJson) as Map<String, dynamic>),
      steps: [for (final s in list(stepsJson, 'steps')) GuidanceStep.fromJson(s as Map<String, dynamic>)],
      duas: [for (final d in list(duasJson, 'duas')) Dua.fromJson(d as Map<String, dynamic>)],
      sources: [for (final s in list(sourcesJson, 'sources')) Source.fromJson(s as Map<String, dynamic>)],
      showUnapproved: showUnapproved,
    );
  }

  /// Loads the bundled pack. On any error an empty repository is returned so
  /// the app still opens (screens then show "content under review").
  static Future<ContentRepository> loadBundled([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    try {
      return ContentRepository.fromJson(
        manifestJson: await b.loadString('$assetDir/manifest.json'),
        stepsJson: await b.loadString('$assetDir/steps.json'),
        duasJson: await b.loadString('$assetDir/duas.json'),
        sourcesJson: await b.loadString('$assetDir/sources.json'),
      );
    } catch (e, st) {
      debugPrint('Content pack failed to load: $e\n$st');
      return ContentRepository();
    }
  }

  // Raw access (for validation and tests).
  List<GuidanceStep> get allSteps => List.unmodifiable(_steps);
  List<Dua> get allDuas => List.unmodifiable(_duas);

  bool _visible(VerificationStatus s) =>
      s == VerificationStatus.approved ||
      (_showUnapproved && s != VerificationStatus.rejected);

  List<GuidanceStep> stepsFor(GuidanceCategory category, Gender gender) {
    final list = _steps
        .where((s) => s.category == category && s.appliesTo(gender) && _visible(s.status))
        .toList()
      ..sort((a, b) => a.stepNumber.compareTo(b.stepNumber));
    return List.unmodifiable(list);
  }

  /// True when the visible steps of [category] differ for men and women.
  bool hasGenderVariants(GuidanceCategory category) =>
      _steps.any((s) => s.category == category && s.gender != Gender.both && _visible(s.status));

  List<Dua> duas() => List.unmodifiable(_duas.where((d) => _visible(d.status)));

  List<Source> sources() => List.unmodifiable(_sources);

  Source? sourceById(String id) {
    for (final s in _sources) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// All references (from visible items) that cite [sourceId].
  List<SourceRef> refsFor(String sourceId) {
    final refs = <String, SourceRef>{};
    void add(Iterable<SourceRef> rs) {
      for (final r in rs) {
        if (r.sourceId == sourceId) refs.putIfAbsent(r.reference, () => r);
      }
    }

    for (final s in _steps.where((s) => _visible(s.status))) {
      add(s.sourceRefs);
      if (s.differences != null) add(s.differences!.sourceRefs);
    }
    for (final d in duas()) {
      add(d.sourceRefs);
    }
    return refs.values.toList();
  }
}
