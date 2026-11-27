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
///
/// With [only], the same authoritative cards are shown for a subset (the duas
/// a guidance step links to) as a pushed page with a back button, so the text
/// lives in one place and steps link to it instead of repeating it.
class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key, this.only, this.title});

  final List<Dua>? only;
  final String? title;

  /// Opens the given duas as a page on top of the current screen.
  static Future<void> open(BuildContext context, List<Dua> duas, {String? title}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DuasScreen(only: duas, title: title)),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final duas = only ?? settings.content.duas();
    final pushed = only != null;

    final grouped = <DuaContext, List<Dua>>{
      for (final c in DuaContext.values)
        if (duas.any((d) => d.context == c)) c: duas.where((d) => d.context == c).toList(),
    };

    final list = PageBody(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, pushed ? AppSpacing.sm : AppSpacing.xl, AppSpacing.gutter, AppSpacing.xxl,
        ),
        children: [
          if (!pushed) PageHeader(title: l.duasTitle, subtitle: l.duasIntro),
          if (settings.content.showsUnapproved) ...[
            if (!pushed) const SizedBox(height: AppSpacing.xl),
            const ReviewBanner(),
          ],
          SizedBox(height: pushed ? AppSpacing.xl : AppSpacing.xxl),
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
    if (!pushed) return list;
    return Scaffold(appBar: AppTopBar(title: title ?? l.duasTitle), body: list);
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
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
          ArabicText(dua.arabicText, fontSize: 26),
          if (showMeaning) ...[
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            Text(l.duaMeaning, style: t.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(dua.translation.resolve(lang), style: t.bodyLarge),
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
