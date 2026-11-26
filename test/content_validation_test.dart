import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/content_repository.dart';
import 'package:hagahajanazada/data/content_validator.dart';
import 'package:hagahajanazada/domain/models.dart';

import 'helpers.dart';

void main() {
  final repo = loadPack(showUnapproved: true);
  final issues = ContentValidator.validate(repo);

  test('content pack parses', () {
    expect(repo.allSteps, isNotEmpty);
    expect(repo.allDuas, isNotEmpty);
    expect(repo.sources(), isNotEmpty);
    expect(repo.manifest.contentVersion, isNot('—'));
  });

  test('validator reports no errors', () {
    final errors = issues.where((i) => i.level == IssueLevel.error).toList();
    expect(errors, isEmpty, reason: errors.join('\n'));
  });

  test('only expected warnings (unchecked dorar extracts, missing classification)', () {
    final warnings = issues.where((i) => i.level == IssueLevel.warning).toList();
    for (final w in warnings) {
      final ok = w.message.contains('dorar') || w.message.contains('no religious classification');
      expect(ok, isTrue, reason: 'unexpected warning: $w');
    }
  });

  test('no AI-researched item is marked verified or approved', () {
    final statuses = {
      ...repo.allSteps.map((s) => s.status),
      ...repo.allDuas.map((d) => d.status),
    };
    expect(statuses.contains(VerificationStatus.verified), isFalse);
    expect(statuses.contains(VerificationStatus.approved), isFalse);
  });

  test('every step and dua has three complete languages', () {
    for (final s in repo.allSteps) {
      expect(s.title.isComplete && s.description.isComplete, isTrue, reason: s.id);
    }
    for (final d in repo.allDuas) {
      expect(d.title.isComplete && d.translation.isComplete, isTrue, reason: d.id);
    }
  });

  test('every hadith reference links to sunnah.com and has a grade', () {
    for (final s in repo.allSteps) {
      for (final r in s.sourceRefs) {
        final src = repo.sourceById(r.sourceId)!;
        if (src.type == SourceType.hadith) {
          expect(r.url, startsWith('https://sunnah.com/'), reason: '${s.id} ${r.reference}');
          expect(r.authenticity, isNotNull, reason: '${s.id} ${r.reference}');
        }
      }
    }
  });

  test('weak narrations are never the only proof of an approved item', () {
    for (final s in repo.allSteps.where((s) => s.isApproved)) {
      expect(s.sourceRefs.every((r) => r.authenticity == Authenticity.daif), isFalse, reason: s.id);
    }
  });

  test('Qur\'an text matches the Quran.com API response byte-for-byte', () {
    final cached = jsonDecode(File('content_history/phase3_generator/quran_api/imlaei_2_156.json')
        .readAsStringSync()) as Map<String, dynamic>;
    final apiText = (cached['verses'] as List).first['text_imlaei'] as String;
    final step = repo.allSteps.firstWhere((s) => s.id == 'preparation.istirja');
    expect(step.originalText, apiText);
  });

  group('male / female views', () {
    List<String> ids(GuidanceCategory c, Gender g) =>
        repo.stepsFor(c, g).map((s) => s.id).toList();

    test('ghusl: female view has the hair step, male view does not', () {
      expect(ids(GuidanceCategory.ghusl, Gender.female), contains('ghusl.female_hair'));
      expect(ids(GuidanceCategory.ghusl, Gender.male), isNot(contains('ghusl.female_hair')));
      expect(ids(GuidanceCategory.ghusl, Gender.male), contains('ghusl.who_washes.male'));
      expect(ids(GuidanceCategory.ghusl, Gender.female), contains('ghusl.who_washes.female'));
    });

    test('kafan: three sheets for men, five pieces for women', () {
      expect(ids(GuidanceCategory.kafan, Gender.male), contains('kafan.male'));
      expect(ids(GuidanceCategory.kafan, Gender.male), isNot(contains('kafan.female')));
      expect(ids(GuidanceCategory.kafan, Gender.female), contains('kafan.female'));
    });

    test('janazah: imam position differs', () {
      expect(ids(GuidanceCategory.janazah, Gender.male), contains('janazah.position.male'));
      expect(ids(GuidanceCategory.janazah, Gender.female), contains('janazah.position.female'));
    });

    test('shared steps appear in both views in the same order', () {
      for (final c in GuidanceCategory.values) {
        List<String> shared(Gender g) =>
            repo.stepsFor(c, g).where((s) => s.gender == Gender.both).map((s) => s.id).toList();
        expect(shared(Gender.male), shared(Gender.female), reason: c.name);
      }
    });

    test('preparation has no gender variants; ghusl does', () {
      expect(repo.hasGenderVariants(GuidanceCategory.preparation), isFalse);
      expect(repo.hasGenderVariants(GuidanceCategory.ghusl), isTrue);
    });
  });

  test('store builds show nothing until scholars approve', () {
    final store = loadPack(showUnapproved: false);
    for (final c in GuidanceCategory.values) {
      expect(store.stepsFor(c, Gender.male), isEmpty, reason: c.name);
    }
    expect(store.duas(), isEmpty);
  });

  test('rejected items are hidden even in reviewer builds', () {
    final raw = rawJson('steps.json');
    final first = Map<String, dynamic>.from((raw['steps'] as List).first as Map);
    first['verification'] = {'status': 'rejected', 'reviewers': <Object>[]};
    final step = GuidanceStep.fromJson(first);
    final reviewer = ContentRepository(steps: [step], showUnapproved: true);
    expect(reviewer.stepsFor(step.category, Gender.male), isEmpty);
  });
}
