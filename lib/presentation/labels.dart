import '../core/l10n/l10n.dart';
import '../domain/models.dart';

/// Maps domain enums to localized UI labels (kept out of the domain layer).
extension GuidanceCategoryLabels on GuidanceCategory {
  String title(AppLocalizations l) => switch (this) {
        GuidanceCategory.preparation => l.categoryPreparationTitle,
        GuidanceCategory.ghusl => l.categoryGhuslTitle,
        GuidanceCategory.kafan => l.categoryKafanTitle,
        GuidanceCategory.janazah => l.categoryJanazahTitle,
        GuidanceCategory.burial => l.categoryBurialTitle,
      };

  String subtitle(AppLocalizations l) => switch (this) {
        GuidanceCategory.preparation => l.categoryPreparationSubtitle,
        GuidanceCategory.ghusl => l.categoryGhuslSubtitle,
        GuidanceCategory.kafan => l.categoryKafanSubtitle,
        GuidanceCategory.janazah => l.categoryJanazahSubtitle,
        GuidanceCategory.burial => l.categoryBurialSubtitle,
      };
}

extension GenderLabels on Gender {
  String label(AppLocalizations l) => switch (this) {
        Gender.male => l.genderMale,
        Gender.female => l.genderFemale,
        Gender.both => '',
      };
}

extension DuaContextLabels on DuaContext {
  String label(AppLocalizations l) => switch (this) {
        DuaContext.atDeath => l.duaContextAtDeath,
        DuaContext.janazahPrayer => l.duaContextJanazahPrayer,
        DuaContext.burial => l.duaContextBurial,
        DuaContext.afterBurial => l.duaContextAfterBurial,
        DuaContext.visitingGraves => l.duaContextVisitingGraves,
        DuaContext.condolence => l.duaContextCondolence,
      };
}

extension StatusLabels on VerificationStatus {
  String label(AppLocalizations l) => switch (this) {
        VerificationStatus.draft => l.statusDraft,
        VerificationStatus.pendingVerification => l.statusPending,
        VerificationStatus.verified => l.statusVerified,
        VerificationStatus.approved => l.statusApproved,
        VerificationStatus.rejected => l.statusRejected,
      };
}

extension ClassificationLabels on Classification {
  String label(AppLocalizations l) => switch (this) {
        Classification.fardKifayah => l.classFardKifayah,
        Classification.wajib => l.classWajib,
        Classification.sunnah => l.classSunnah,
        Classification.mustahabb => l.classMustahabb,
        Classification.mubah => l.classMubah,
        Classification.makruh => l.classMakruh,
        Classification.haram => l.classHaram,
      };
}

extension AuthenticityLabels on Authenticity {
  String? label(AppLocalizations l) => switch (this) {
        Authenticity.quran => l.authQuran,
        Authenticity.sahih => l.authSahih,
        Authenticity.hasan => l.authHasan,
        Authenticity.daif => l.authDaif,
        Authenticity.athar => l.authAthar,
        Authenticity.notApplicable => null,
      };
}

extension SchoolLabels on School {
  String label(AppLocalizations l) => switch (this) {
        School.hanafi => l.schoolHanafi,
        School.maliki => l.schoolMaliki,
        School.shafii => l.schoolShafii,
        School.hanbali => l.schoolHanbali,
        School.majority => l.schoolMajority,
        School.other => l.schoolOther,
      };
}

/// Where to find it: book and number only, e.g. "Sahih al-Bukhari 1253" or
/// "Qur'an 2:156".
String sourceRefLabel(AppLocalizations l, Source? source, SourceRef ref, String lang) {
  final title = source?.title.resolve(lang) ?? ref.sourceId;
  final book = ref.book?.resolve(lang);
  if (book == null) return '$title ${ref.reference}';
  final number = source?.type == SourceType.quran
      ? l.refVerse(ref.reference.split(':').last)
      : l.refHadith(ref.reference);
  return '$title · $book · $number';
}

/// Heading for a step's Arabic text: what kind of evidence it is and where it
/// comes from, e.g. "Daliilka xadiiska · Saxiix Muslim 916a".
String evidenceLabel(AppLocalizations l, Source? source, SourceRef? ref, String lang) {
  if (ref == null) return l.originalText;
  if (source?.type == SourceType.quran) {
    final where = ref.book?.resolve(lang);
    final verse = l.refVerse(ref.reference.split(':').last);
    return where == null ? '${l.evidenceQuran} · ${ref.reference}' : '${l.evidenceQuran} · $where · $verse';
  }
  final kind = ref.authenticity == Authenticity.athar ? l.evidenceAthar : l.evidenceHadith;
  return '$kind · ${source?.title.resolve(lang) ?? ref.sourceId} ${ref.reference}';
}
