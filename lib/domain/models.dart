import 'package:flutter/material.dart';

/// Domain models — see DATA_MODEL.md. Immutable.
/// JSON keys use snake_case; enum values are parsed from their `json` name.

enum Gender {
  male,
  female,
  both;

  static Gender parse(String v) => Gender.values.byName(v);
}

/// Verification workflow (Phase 3):
/// draft → pending_verification → verified → approved, or rejected.
/// Only `approved` content is shown in store builds.
enum VerificationStatus {
  draft('draft'),
  pendingVerification('pending_verification'),
  verified('verified'),
  approved('approved'),
  rejected('rejected');

  const VerificationStatus(this.json);
  final String json;

  static VerificationStatus parse(String v) =>
      values.firstWhere((s) => s.json == v, orElse: () => throw FormatException('status: $v'));
}

/// Religious classification of an action.
enum Classification {
  fardKifayah('fard_kifayah'),
  wajib('wajib'),
  sunnah('sunnah'),
  mustahabb('mustahabb'),
  mubah('mubah'),
  makruh('makruh'),
  haram('haram');

  const Classification(this.json);
  final String json;

  static Classification parse(String v) =>
      values.firstWhere((s) => s.json == v, orElse: () => throw FormatException('classification: $v'));
}

/// Authenticity of a cited text.
enum Authenticity {
  quran('quran'),
  sahih('sahih'),
  hasan('hasan'),
  daif('daif'),
  athar('athar'),
  notApplicable('not_applicable');

  const Authenticity(this.json);
  final String json;

  static Authenticity parse(String v) =>
      values.firstWhere((s) => s.json == v, orElse: () => throw FormatException('authenticity: $v'));
}

enum School {
  hanafi('hanafi'),
  maliki('maliki'),
  shafii('shafii'),
  hanbali('hanbali'),
  majority('majority'),
  other('other');

  const School(this.json);
  final String json;

  static School parse(String v) =>
      values.firstWhere((s) => s.json == v, orElse: () => throw FormatException('school: $v'));
}

enum SourceType { quran, hadith, fiqh, other }

enum DuaContext {
  atDeath('at_death'),
  janazahPrayer('janazah_prayer'),
  burial('burial'),
  afterBurial('after_burial'),
  visitingGraves('visiting_graves'),
  condolence('condolence');

  const DuaContext(this.json);
  final String json;

  static DuaContext parse(String v) =>
      values.firstWhere((s) => s.json == v, orElse: () => throw FormatException('context: $v'));
}

/// Guidance categories. Whether the male/female choice is asked is derived
/// from the content (see ContentRepository.hasGenderVariants).
enum GuidanceCategory {
  preparation(Icons.volunteer_activism_outlined),
  ghusl(Icons.water_drop_outlined),
  kafan(Icons.layers_outlined),
  janazah(Icons.mosque_outlined),
  burial(Icons.landscape_outlined);

  const GuidanceCategory(this.icon);
  final IconData icon;

  static GuidanceCategory parse(String v) => values.byName(v);
}

@immutable
class LocalizedText {
  const LocalizedText({required this.so, required this.ar, required this.en});

  factory LocalizedText.fromJson(Map<String, dynamic> j) => LocalizedText(
        so: (j['so'] as String?) ?? '',
        ar: (j['ar'] as String?) ?? '',
        en: (j['en'] as String?) ?? '',
      );

  final String so;
  final String ar;
  final String en;

  bool get isComplete => so.trim().isNotEmpty && ar.trim().isNotEmpty && en.trim().isNotEmpty;

  /// Fallback order per DATA_MODEL.md §3.1.
  String resolve(String languageCode) {
    final order = switch (languageCode) {
      'ar' => [ar, en, so],
      'en' => [en, so, ar],
      _ => [so, en, ar],
    };
    return order.firstWhere((t) => t.trim().isNotEmpty, orElse: () => '');
  }
}

/// A citation of a specific place in a source.
@immutable
class SourceRef {
  const SourceRef({
    required this.sourceId,
    required this.reference,
    this.url,
    this.authenticity,
    this.grader,
    this.checkedOnline = false,
    this.book,
    this.volume,
  });

  factory SourceRef.fromJson(Map<String, dynamic> j) => SourceRef(
        sourceId: j['source_id'] as String,
        reference: j['reference'] as String,
        url: j['url'] as String?,
        authenticity: j['authenticity'] == null ? null : Authenticity.parse(j['authenticity'] as String),
        grader: j['grader'] as String?,
        checkedOnline: (j['checked_online'] as bool?) ?? false,
        book: j['book'] == null ? null : LocalizedText.fromJson(j['book'] as Map<String, dynamic>),
        volume: j['volume'] as int?,
      );

  final String sourceId;

  /// e.g. "1253", "2:156", "Kitab al-Jana'iz, bab 65".
  final String reference;
  final String? url;
  final Authenticity? authenticity;

  /// Who graded the narration (e.g. "al-Albani", "al-Tirmidhi").
  final String? grader;

  /// The reference number and text were checked against the online edition
  /// during research. This is NOT scholarly approval.
  final bool checkedOnline;

  /// The chapter (kitab) of the collection, or the surah for the Qur'an,
  /// e.g. "Book of Funerals" — makes the reference easy to find.
  final LocalizedText? book;

  /// Volume (mujallad) in the edition named on the source ([Source.edition]).
  final int? volume;
}

@immutable
class Source {
  const Source({
    required this.id,
    required this.type,
    required this.title,
    this.author,
    this.url,
    this.edition,
  });

  factory Source.fromJson(Map<String, dynamic> j) => Source(
        id: j['id'] as String,
        type: SourceType.values.byName(j['type'] as String),
        title: LocalizedText.fromJson(j['title'] as Map<String, dynamic>),
        author: j['author'] as String?,
        url: j['url'] as String?,
        edition: j['edition'] == null ? null : LocalizedText.fromJson(j['edition'] as Map<String, dynamic>),
      );

  final String id;
  final SourceType type;
  final LocalizedText title;
  final String? author;
  final String? url;

  /// The printed edition the volume numbers refer to.
  final LocalizedText? edition;
}

@immutable
class SchoolOpinion {
  const SchoolOpinion({required this.school, required this.opinion});

  factory SchoolOpinion.fromJson(Map<String, dynamic> j) => SchoolOpinion(
        school: School.parse(j['school'] as String),
        opinion: LocalizedText.fromJson(j['opinion'] as Map<String, dynamic>),
      );

  final School school;
  final LocalizedText opinion;
}

/// Jurisprudential difference attached to a step.
@immutable
class Differences {
  const Differences({required this.summary, this.opinions = const [], this.sourceRefs = const []});

  factory Differences.fromJson(Map<String, dynamic> j) => Differences(
        summary: LocalizedText.fromJson(j['summary'] as Map<String, dynamic>),
        opinions: [
          for (final o in (j['opinions'] as List? ?? const [])) SchoolOpinion.fromJson(o as Map<String, dynamic>),
        ],
        sourceRefs: [
          for (final r in (j['sources'] as List? ?? const [])) SourceRef.fromJson(r as Map<String, dynamic>),
        ],
      );

  final LocalizedText summary;
  final List<SchoolOpinion> opinions;
  final List<SourceRef> sourceRefs;
}

@immutable
class Reviewer {
  const Reviewer({required this.name, required this.role, required this.date});

  factory Reviewer.fromJson(Map<String, dynamic> j) => Reviewer(
        name: j['name'] as String,
        role: j['role'] as String,
        date: j['date'] as String,
      );

  final String name;
  final String role;
  final String date;
}

@immutable
class Verification {
  const Verification({required this.status, this.reviewers = const [], this.notes});

  factory Verification.fromJson(Map<String, dynamic> j) => Verification(
        status: VerificationStatus.parse(j['status'] as String),
        reviewers: [
          for (final r in (j['reviewers'] as List? ?? const [])) Reviewer.fromJson(r as Map<String, dynamic>),
        ],
        notes: j['notes'] as String?,
      );

  final VerificationStatus status;
  final List<Reviewer> reviewers;

  /// Internal note for reviewers (not shown to end users).
  final String? notes;
}

@immutable
class GuidanceStep {
  const GuidanceStep({
    required this.id,
    required this.category,
    required this.stepNumber,
    required this.gender,
    required this.title,
    required this.description,
    required this.verification,
    this.originalText,
    this.classification,
    this.sourceRefs = const [],
    this.differences,
    this.note,
    this.illustrationId,
    this.contentVersion = 1,
    this.lastUpdated = '',
  });

  factory GuidanceStep.fromJson(Map<String, dynamic> j) => GuidanceStep(
        id: j['id'] as String,
        category: GuidanceCategory.parse(j['category'] as String),
        stepNumber: j['step_number'] as int,
        gender: Gender.parse(j['gender'] as String),
        title: LocalizedText.fromJson(j['title'] as Map<String, dynamic>),
        description: LocalizedText.fromJson(j['description'] as Map<String, dynamic>),
        originalText: j['original_text'] as String?,
        classification: j['classification'] == null ? null : Classification.parse(j['classification'] as String),
        sourceRefs: [
          for (final r in (j['sources'] as List? ?? const [])) SourceRef.fromJson(r as Map<String, dynamic>),
        ],
        differences: j['differences'] == null ? null : Differences.fromJson(j['differences'] as Map<String, dynamic>),
        note: j['note'] == null ? null : LocalizedText.fromJson(j['note'] as Map<String, dynamic>),
        illustrationId: j['illustration_id'] as String?,
        verification: Verification.fromJson(j['verification'] as Map<String, dynamic>),
        contentVersion: (j['content_version'] as int?) ?? 1,
        lastUpdated: (j['last_updated'] as String?) ?? '',
      );

  final String id;
  final GuidanceCategory category;
  final int stepNumber;
  final Gender gender;
  final LocalizedText title;
  final LocalizedText description;

  /// Quranic / hadith wording in Arabic, verbatim from the cited source.
  final String? originalText;
  final Classification? classification;
  final List<SourceRef> sourceRefs;
  final Differences? differences;
  final LocalizedText? note;
  final String? illustrationId;
  final Verification verification;
  final int contentVersion;
  final String lastUpdated;

  VerificationStatus get status => verification.status;
  bool appliesTo(Gender g) => gender == Gender.both || gender == g;
  bool get isApproved => status == VerificationStatus.approved;
}

@immutable
class Dua {
  const Dua({
    required this.id,
    required this.context,
    required this.title,
    required this.arabicText,
    required this.translation,
    required this.verification,
    this.gender = Gender.both,
    this.classification,
    this.sourceRefs = const [],
    this.note,
    this.arabicTextFemale,
    this.translationFemale,
    this.contentVersion = 1,
    this.lastUpdated = '',
  });

  factory Dua.fromJson(Map<String, dynamic> j) => Dua(
        id: j['id'] as String,
        context: DuaContext.parse(j['context'] as String),
        gender: Gender.parse((j['gender'] as String?) ?? 'both'),
        title: LocalizedText.fromJson(j['title'] as Map<String, dynamic>),
        arabicText: j['arabic_text'] as String,
        translation: LocalizedText.fromJson(j['translation'] as Map<String, dynamic>),
        classification: j['classification'] == null ? null : Classification.parse(j['classification'] as String),
        sourceRefs: [
          for (final r in (j['sources'] as List? ?? const [])) SourceRef.fromJson(r as Map<String, dynamic>),
        ],
        note: j['note'] == null ? null : LocalizedText.fromJson(j['note'] as Map<String, dynamic>),
        arabicTextFemale: j['arabic_text_female'] as String?,
        translationFemale: j['translation_female'] == null
            ? null
            : LocalizedText.fromJson(j['translation_female'] as Map<String, dynamic>),
        verification: Verification.fromJson(j['verification'] as Map<String, dynamic>),
        contentVersion: (j['content_version'] as int?) ?? 1,
        lastUpdated: (j['last_updated'] as String?) ?? '',
      );

  final String id;
  final DuaContext context;
  final Gender gender;
  final LocalizedText title;
  final String arabicText;
  final LocalizedText translation;
  final Classification? classification;
  final List<SourceRef> sourceRefs;
  final LocalizedText? note;

  /// Optional wording for a female deceased (feminine pronouns). Absent when
  /// the dua is the same for a man and a woman.
  final String? arabicTextFemale;
  final LocalizedText? translationFemale;
  final Verification verification;
  final int contentVersion;
  final String lastUpdated;

  VerificationStatus get status => verification.status;
  bool get isApproved => status == VerificationStatus.approved;

  /// True when the wording differs for a man and a woman.
  bool get hasFemaleWording => arabicTextFemale != null;

  String arabicFor(Gender g) => g == Gender.female ? (arabicTextFemale ?? arabicText) : arabicText;

  LocalizedText translationFor(Gender g) =>
      g == Gender.female ? (translationFemale ?? translation) : translation;
}

/// Metadata of the bundled content pack.
@immutable
class ContentManifest {
  const ContentManifest({
    required this.schemaVersion,
    required this.contentVersion,
    required this.lastUpdated,
  });

  factory ContentManifest.fromJson(Map<String, dynamic> j) => ContentManifest(
        schemaVersion: j['schema_version'] as int,
        contentVersion: j['content_version'] as String,
        lastUpdated: j['last_updated'] as String,
      );

  static const empty = ContentManifest(schemaVersion: 1, contentVersion: '—', lastUpdated: '');

  final int schemaVersion;
  final String contentVersion;
  final String lastUpdated;
}

/// An educational illustration linked to one or more steps (Phase 4).
/// Shares the verification workflow of the content: store builds only show
/// `approved` illustrations.
@immutable
class Illustration {
  const Illustration({
    required this.id,
    required this.file,
    required this.stepIds,
    required this.caption,
    required this.alt,
    required this.status,
  });

  factory Illustration.fromJson(Map<String, dynamic> j) => Illustration(
        id: j['id'] as String,
        file: j['file'] as String,
        stepIds: [for (final s in j['step_ids'] as List) s as String],
        caption: LocalizedText.fromJson(j['caption'] as Map<String, dynamic>),
        alt: LocalizedText.fromJson(j['alt'] as Map<String, dynamic>),
        status: VerificationStatus.parse(j['status'] as String),
      );

  final String id;

  /// Asset path, e.g. `assets/illustrations/ghusl/common/ghusl_privacy.svg`.
  final String file;
  final List<String> stepIds;
  final LocalizedText caption;

  /// Screen-reader description.
  final LocalizedText alt;
  final VerificationStatus status;

  bool get isSvg => file.toLowerCase().endsWith('.svg');
  bool get isApproved => status == VerificationStatus.approved;
}

extension IllustrationLocalFile on Illustration {
  /// Same illustration, served from a downloaded file instead of the bundle.
  Illustration withFile(String path) => Illustration(
        id: id, file: path, stepIds: stepIds, caption: caption, alt: alt, status: status,
      );

  /// True when [file] is an absolute path on disk (a downloaded asset).
  bool get isLocalFile => file.startsWith('/') || RegExp(r'^[A-Za-z]:[\\/]').hasMatch(file);
}
