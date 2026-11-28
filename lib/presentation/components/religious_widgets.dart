import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../labels.dart';
import 'app_card.dart';
import 'content_widgets.dart';

/// Status + classification tags shown above a step or dua.
class ContentTags extends StatelessWidget {
  const ContentTags({super.key, required this.status, this.classification});

  final VerificationStatus status;
  final Classification? classification;

  @override
  Widget build(BuildContext context) {
    // The review status is not displayed (store builds only show approved
    // content anyway); the classification (e.g. "Sunnah") is.
    final l = context.l10n;
    if (classification == null) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [InfoTag(label: classification!.label(l))],
    );
  }
}

/// List of references: book and number only, as plain text (not tappable).
class SourceList extends StatelessWidget {
  const SourceList({super.key, required this.refs, this.flat = false, this.compact = false});

  final List<SourceRef> refs;

  /// Inside a card: no extra filled container (avoids nested boxes).
  final bool flat;

  /// Small text and tight rows (Duas page), so references stay secondary.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (refs.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final settings = AppScope.of(context);
    final lang = settings.language.code;
    // A readable list (full-width rows that wrap) instead of cramped pills.
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Semantics(header: true, child: Text(l.references, style: Theme.of(context).textTheme.labelSmall)),
          )
        else
          SectionHeader(l.references),
        Container(
          decoration: flat ? null : BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: AppRadii.mdAll),
          clipBehavior: flat ? Clip.none : Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < refs.length; i++) ...[
                if (i > 0 && !compact)
                  Divider(
                    indent: (flat ? 0 : AppSpacing.lg) + AppIconSize.sm + AppSpacing.md,
                    color: flat ? null : scheme.surface,
                  ),
                _ReferenceRow(
                  flat: flat,
                  compact: compact,
                  label: sourceRefLabel(l, settings.content.sourceById(refs[i].sourceId), refs[i], lang),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({required this.label, this.flat = false, this.compact = false});

  final String label;
  final bool flat;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: flat ? 0 : AppSpacing.lg,
        vertical: compact ? AppSpacing.xxs : AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book_outlined, size: compact ? 14 : AppIconSize.sm, color: scheme.onSurfaceVariant),
          SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: compact
                  ? t.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.3)
                  : t.bodyMedium?.copyWith(color: scheme.onSurface, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

/// Collapsible panel listing differences between the schools of fiqh.
/// Collapsed by default so the main instruction stays uncluttered.
class DifferencesPanel extends StatelessWidget {
  const DifferencesPanel({super.key, required this.differences});

  final Differences differences;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final t = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.account_balance_outlined),
          title: Text(l.differencesTitle, style: t.titleSmall),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(differences.summary.resolve(lang), style: t.bodyMedium),
            for (final o in differences.opinions) ...[
              const SizedBox(height: AppSpacing.md),
              Text(o.school.label(l), style: t.labelMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(o.opinion.resolve(lang), style: t.bodyMedium),
            ],
            if (differences.sourceRefs.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              SourceList(refs: differences.sourceRefs),
            ],
          ],
        ),
      ),
    );
  }
}

/// The other gender's version of a step, shown under the instruction so the
/// difference is clear without switching (e.g. on "Who washes a man?" it shows
/// who washes a woman).
class OtherGenderBlock extends StatelessWidget {
  const OtherGenderBlock({super.key, required this.step});

  /// The counterpart step (the other gender).
  final GuidanceStep step;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final female = step.gender == Gender.female;
    return Container(
      width: double.infinity,
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(female ? Icons.woman_rounded : Icons.man_rounded, size: AppIconSize.md, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(female ? l.ifWoman : l.ifMan, style: t.labelLarge?.copyWith(color: scheme.primary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(step.title.resolve(lang), style: t.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(step.description.resolve(lang), style: t.bodyMedium),
          if (step.originalText != null) ...[
            const SizedBox(height: AppSpacing.md),
            ArabicText(step.originalText!, fontSize: 20),
          ],
        ],
      ),
    );
  }
}

/// All men/women differences of a stage, side by side ("Nin" / "Haweeney"),
/// on the stage's step list. Collapsed by default.
class GenderDifferencesCard extends StatelessWidget {
  const GenderDifferencesCard({super.key, required this.differences});

  final List<(GuidanceStep?, GuidanceStep?)> differences;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget side(String who, GuidanceStep? s, String onlyOther) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(who, style: t.labelLarge?.copyWith(color: scheme.primary)),
            const SizedBox(height: AppSpacing.xxs),
            if (s == null)
              Text(onlyOther, style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))
            else ...[
              Text(s.title.resolve(lang), style: t.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(s.description.resolve(lang), style: t.bodyMedium),
            ],
          ],
        );
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.wc_rounded),
          title: Text(l.genderDifferencesTitle, style: t.titleSmall),
          subtitle: Text(l.genderDifferencesCount(differences.length), style: t.bodySmall),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < differences.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.xxl),
              side(l.genderMale, differences[i].$1, l.genderOnlyWomen),
              const SizedBox(height: AppSpacing.md),
              side(l.genderFemale, differences[i].$2, l.genderOnlyMen),
            ],
          ],
        ),
      ),
    );
  }
}

/// Labelled block for original Arabic wording.
class OriginalTextBlock extends StatelessWidget {
  const OriginalTextBlock({super.key, required this.text, this.label, this.fontSize = 24});

  final String text;

  /// e.g. "Daliilka xadiiska · Saxiix Muslim 916a"; defaults to "Original text".
  final String? label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label ?? context.l10n.originalText, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          ArabicText(text, fontSize: fontSize),
        ],
      ),
    );
  }
}
