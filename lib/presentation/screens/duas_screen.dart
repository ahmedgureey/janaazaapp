import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_card.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../labels.dart';
import '../components/religious_widgets.dart';

/// Duas grouped by context. Each dua is shown in full inline (Arabic first,
/// then meaning and source), so no separate detail screen is needed.
class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final duas = settings.content.duas();

    final grouped = <DuaContext, List<Dua>>{
      for (final c in DuaContext.values)
        if (duas.any((d) => d.context == c)) c: duas.where((d) => d.context == c).toList(),
    };

    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, AppSpacing.xxl,
        ),
        children: [
          PageHeader(title: l.duasTitle, subtitle: l.duasIntro),
          const SizedBox(height: AppSpacing.xl),
          // Man / woman: duas whose wording differs (e.g. "lahu" / "lahaa")
          // switch to the chosen form. Shares the choice made in the guide.
          _GenderToggle(
            selected: settings.gender ?? Gender.male,
            onChanged: settings.setGender,
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (grouped.isEmpty)
            EmptyState(
              icon: Icons.menu_book_outlined,
              title: l.contentPendingTitle,
              message: l.contentPendingBody,
            ),
          for (final entry in grouped.entries) ...[
            SectionHeader(entry.key.label(l)),
            for (final dua in entry.value) ...[
              _DuaCard(dua: dua),
              const SizedBox(height: AppSpacing.md),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final gender = AppScope.of(context).gender ?? Gender.male;
    final t = Theme.of(context).textTheme;
    final showMeaning = lang != 'ar';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title first, then its status: clear hierarchy.
          Semantics(header: true, child: Text(dua.title.resolve(lang), style: t.titleMedium)),
          const SizedBox(height: AppSpacing.sm),
          ContentTags(status: dua.status, classification: dua.classification),
          const SizedBox(height: AppSpacing.xl),
          ArabicText(dua.arabicFor(gender), fontSize: 26),
          if (showMeaning) ...[
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            Text(l.duaMeaning, style: t.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(dua.translationFor(gender).resolve(lang), style: t.bodyLarge),
          ],
          if (dua.note != null) ...[
            const SizedBox(height: AppSpacing.lg),
            NoteBox(text: dua.note!.resolve(lang)),
          ],
          if (dua.sourceRefs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            SourceList(refs: dua.sourceRefs, flat: true),
          ],
        ],
      ),
    );
  }
}

/// Two equal halves, "Rag" | "Dumar"; the chosen one is filled green with
/// white bold text.
class _GenderToggle extends StatelessWidget {
  const _GenderToggle({required this.selected, required this.onChanged});

  final Gender selected;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<Gender>(
        showSelectedIcon: false,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.primary : scheme.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.primary,
          ),
          textStyle: WidgetStatePropertyAll(t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        segments: [
          ButtonSegment(value: Gender.male, label: Text(l.duasGenderMen)),
          ButtonSegment(value: Gender.female, label: Text(l.duasGenderWomen)),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
