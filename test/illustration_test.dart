import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/data/content_validator.dart';
import 'package:hagahajanazada/domain/models.dart';

import 'helpers.dart';

void main() {
  final repo = loadPack(showUnapproved: true);
  final ills = repo.allIllustrations;
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('manifest has illustrations', () => expect(ills, isNotEmpty));

  test('every asset path exists and its folder is registered in pubspec', () {
    for (final i in ills) {
      expect(File(i.file).existsSync(), isTrue, reason: i.file);
      final dir = i.file.substring(0, i.file.lastIndexOf('/') + 1);
      expect(pubspec.contains('- $dir'), isTrue, reason: 'pubspec missing $dir');
    }
  });

  test('no duplicate ids or files', () {
    expect(ills.map((i) => i.id).toSet().length, ills.length);
    expect(ills.map((i) => i.file).toSet().length, ills.length);
  });

  test('illustration and instruction match (both directions)', () {
    final steps = {for (final s in repo.allSteps) s.id: s};
    for (final i in ills) {
      for (final sid in i.stepIds) {
        expect(steps.containsKey(sid), isTrue, reason: '${i.id} → unknown step $sid');
        expect(steps[sid]!.illustrationId, i.id, reason: '${i.id} ↔ $sid');
      }
    }
  });

  test('captions and accessibility text exist in all three languages', () {
    for (final i in ills) {
      expect(i.caption.isComplete, isTrue, reason: i.id);
      expect(i.alt.isComplete, isTrue, reason: i.id);
    }
  });

  test('SVGs are self-contained, text-free, 16:9 and small', () {
    for (final i in ills.where((i) => i.isSvg)) {
      final svg = File(i.file).readAsStringSync();
      expect(svg.trimLeft().startsWith('<svg'), isTrue, reason: i.id);
      expect(svg.contains('viewBox="0 0 640 360"'), isTrue, reason: i.id);
      expect(svg.contains('<text'), isFalse, reason: '${i.id}: no text inside images');
      expect(svg.contains('<image'), isFalse, reason: '${i.id}: no embedded/linked rasters');
      expect(RegExp(r'href="https?:').hasMatch(svg), isFalse, reason: '${i.id}: must work offline');
      expect(File(i.file).lengthSync(), lessThan(50 * 1024), reason: i.id);
    }
  });

  test('no illustration is approved; draft steps have draft illustrations', () {
    final steps = {for (final s in repo.allSteps) s.id: s};
    for (final i in ills) {
      expect(i.isApproved, isFalse, reason: i.id);
      if (i.stepIds.any((id) => steps[id]!.status == VerificationStatus.draft)) {
        expect(i.status, VerificationStatus.draft, reason: i.id);
      }
    }
  });

  test('store builds show no illustrations; reviewer builds do', () {
    final store = loadPack(showUnapproved: false);
    for (final s in store.allSteps) {
      expect(store.illustrationFor(s), isNull, reason: s.id);
    }
    final privacy = repo.allSteps.firstWhere((s) => s.id == 'ghusl.privacy');
    expect(repo.illustrationFor(privacy)?.id, 'ghusl_privacy');
  });

  test('ASSET_MANIFEST.json and runtime manifest agree', () {
    final full = jsonDecode(File('ASSET_MANIFEST.json').readAsStringSync()) as Map<String, dynamic>;
    final ids = {for (final i in full['illustrations'] as List) (i as Map)['id']};
    expect(ids, ills.map((i) => i.id).toSet());
  });

  test('validator rejects broken illustration links and early approval', () {
    final bad = [
      Illustration(
        id: 'x', file: 'assets/illustrations/burial/x.svg', stepIds: const ['no.such.step'],
        caption: ills.first.caption, alt: ills.first.alt, status: VerificationStatus.draft,
      ),
      Illustration(
        id: 'y', file: ills.first.file, stepIds: ills.first.stepIds,
        caption: ills.first.caption, alt: ills.first.alt, status: VerificationStatus.approved,
      ),
    ];
    final issues = ContentValidator.validate(repo.withIllustrations(bad))
        .where((i) => i.level == IssueLevel.error)
        .map((i) => i.message)
        .join('\n');
    expect(issues, contains('unknown step no.such.step'));
    expect(issues, contains('approved before its step'));
  });
}
