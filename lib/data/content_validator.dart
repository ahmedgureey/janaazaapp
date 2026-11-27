import '../domain/models.dart';
import 'content_repository.dart';

enum IssueLevel { error, warning }

class ContentIssue {
  const ContentIssue(this.level, this.itemId, this.message);

  final IssueLevel level;
  final String itemId;
  final String message;

  @override
  String toString() => '[${level.name}] $itemId: $message';
}

/// Integrity rules for the content pack. Run by `flutter test`; a release must
/// have zero errors. See CONTENT_VERIFICATION_REPORT.md.
abstract final class ContentValidator {
  static final _arabicChars = RegExp(r'[؀-ۿ]');

  static List<ContentIssue> validate(ContentRepository repo) {
    final issues = <ContentIssue>[];
    void err(String id, String m) => issues.add(ContentIssue(IssueLevel.error, id, m));
    void warn(String id, String m) => issues.add(ContentIssue(IssueLevel.warning, id, m));

    final sourceIds = <String>{};
    for (final s in repo.sources()) {
      if (!sourceIds.add(s.id)) err(s.id, 'duplicate source id');
      if (!s.title.isComplete) err(s.id, 'source title missing a translation');
    }

    final ids = <String>{};
    void checkId(String id) {
      if (!ids.add(id)) err(id, 'duplicate id');
    }

    void checkRefs(String id, List<SourceRef> refs, {required bool required}) {
      if (required && refs.isEmpty) err(id, 'no religious source reference');
      for (final r in refs) {
        if (!sourceIds.contains(r.sourceId)) err(id, 'unknown source "${r.sourceId}"');
        if (r.reference.trim().isEmpty) err(id, 'empty reference for ${r.sourceId}');
        if (r.url != null && !r.url!.startsWith('https://')) err(id, 'source URL must be https');
        final src = repo.sourceById(r.sourceId);
        if (src?.type == SourceType.hadith && r.authenticity == null) {
          err(id, 'hadith ${r.sourceId} ${r.reference} has no authenticity grade');
        }
        if (!r.checkedOnline) warn(id, '${r.sourceId} ${r.reference} not checked against an online edition');
      }
    }

    void checkVerification(String id, Verification v, List<SourceRef> refs) {
      final needsReview = v.status == VerificationStatus.verified || v.status == VerificationStatus.approved;
      if (needsReview && v.reviewers.isEmpty) {
        err(id, '${v.status.json} requires a named human reviewer');
      }
      if (v.status == VerificationStatus.approved &&
          !v.reviewers.any((r) => r.role.toLowerCase().contains('scholar'))) {
        err(id, 'approved requires a reviewer with role "scholar"');
      }
      if (needsReview && refs.any((r) => !r.checkedOnline)) {
        err(id, '${v.status.json} but some references are not checked');
      }
      if (needsReview && refs.any((r) => r.authenticity == Authenticity.daif)) {
        warn(id, '${v.status.json} item relies on a weak (da\'if) narration — confirm with reviewer');
      }
    }

    // Steps
    final views = <String, List<int>>{};
    for (final s in repo.allSteps) {
      checkId(s.id);
      if (!s.title.isComplete) err(s.id, 'title missing a translation');
      if (!s.description.isComplete) err(s.id, 'description missing a translation');
      if (s.note != null && !s.note!.isComplete) err(s.id, 'note missing a translation');
      if (s.originalText != null && !_arabicChars.hasMatch(s.originalText!)) {
        err(s.id, 'original_text is not Arabic');
      }
      if (s.lastUpdated.isEmpty) warn(s.id, 'last_updated missing');
      checkRefs(s.id, s.sourceRefs, required: true);
      if (s.classification == null) warn(s.id, 'no religious classification');
      final d = s.differences;
      if (d != null) {
        if (!d.summary.isComplete) err(s.id, 'differences summary missing a translation');
        for (final o in d.opinions) {
          if (!o.opinion.isComplete) err(s.id, 'opinion (${o.school.json}) missing a translation');
        }
        checkRefs(s.id, d.sourceRefs, required: false);
      }
      checkVerification(s.id, s.verification, [...s.sourceRefs, ...?d?.sourceRefs]);

      for (final g in [Gender.male, Gender.female]) {
        if (s.appliesTo(g)) views.putIfAbsent('${s.category.name}/${g.name}', () => []).add(s.stepNumber);
      }
    }
    // step_number is an ordering key: it must be unique within each
    // (category, gender) view and start at 1. Gaps are allowed so a
    // gender-specific step can sit between shared steps; the app always
    // displays positions 1..n.
    views.forEach((view, numbers) {
      final sorted = [...numbers]..sort();
      if (sorted.toSet().length != sorted.length) {
        err(view, 'duplicate step numbers in view: $sorted');
      }
      if (sorted.isNotEmpty && sorted.first != 1) {
        err(view, 'first step number must be 1, got ${sorted.first}');
      }
    });

    // Duas
    for (final d in repo.allDuas) {
      checkId(d.id);
      if (!d.title.isComplete) err(d.id, 'title missing a translation');
      if (!d.translation.isComplete) err(d.id, 'translation missing a language');
      if (!_arabicChars.hasMatch(d.arabicText)) err(d.id, 'arabic_text is not Arabic');
      if (d.note != null && !d.note!.isComplete) err(d.id, 'note missing a translation');
      if (d.arabicTextFemale != null) {
        if (!_arabicChars.hasMatch(d.arabicTextFemale!)) err(d.id, 'arabic_text_female is not Arabic');
        if (d.translationFemale == null || !d.translationFemale!.isComplete) {
          err(d.id, 'translation_female missing or incomplete');
        }
      } else if (d.translationFemale != null) {
        err(d.id, 'translation_female without arabic_text_female');
      }
      checkRefs(d.id, d.sourceRefs, required: true);
      checkVerification(d.id, d.verification, d.sourceRefs);
    }

    // Illustrations
    final stepIds = {for (final s in repo.allSteps) s.id};
    final illIds = <String>{};
    for (final i in repo.allIllustrations) {
      if (!illIds.add(i.id)) err(i.id, 'duplicate illustration id');
      if (!i.isLocalFile && !i.file.startsWith('assets/illustrations/')) {
        err(i.id, 'illustration file must be under assets/illustrations/');
      }
      if (!RegExp(r'\.(svg|png|webp)$', caseSensitive: false).hasMatch(i.file)) {
        err(i.id, 'unsupported illustration format ${i.file}');
      }
      if (i.stepIds.isEmpty) err(i.id, 'illustration linked to no step');
      for (final sid in i.stepIds) {
        if (!stepIds.contains(sid)) err(i.id, 'illustration linked to unknown step $sid');
      }
      if (!i.caption.isComplete) err(i.id, 'illustration caption missing a translation');
      if (!i.alt.isComplete) err(i.id, 'illustration alt text missing a translation');
      if (i.isApproved && i.stepIds.any((sid) => !repo.allSteps.firstWhere((s) => s.id == sid).isApproved)) {
        err(i.id, 'illustration approved before its step');
      }
    }

    return issues;
  }
}
