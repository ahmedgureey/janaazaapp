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

/// All sources used by the content, each with the specific references cited
/// (number, authenticity grade, link). [highlightId] marks the source a step
/// linked to and scrolls it into view.
class ReferencesScreen extends StatelessWidget {
  const ReferencesScreen({super.key, this.highlightId});

  final String? highlightId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final repo = settings.content;
    final sources = [
      for (final s in repo.sources())
        if (repo.refsFor(s.id).isNotEmpty) s,
    ];
    if (highlightId != null) {
      final i = sources.indexWhere((s) => s.id == highlightId);
      if (i > 0) sources.insert(0, sources.removeAt(i));
    }

    return Scaffold(
      appBar: AppTopBar(title: l.references),
      body: sources.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: l.references,
                  message: l.referencesEmpty,
                ),
              ),
            )
          : PageBody(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, AppSpacing.xl,
                ),
                itemCount: sources.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => _SourceCard(
                  source: sources[i],
                  refs: repo.refsFor(sources[i].id),
                  highlighted: sources[i].id == highlightId,
                ),
              ),
            ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source, required this.refs, required this.highlighted});

  final Source source;
  final List<SourceRef> refs;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return AppCard(
      selected: highlighted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.menu_book_outlined),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(source.title.resolve(lang), style: t.titleSmall),
                    if (source.author != null) Text(source.author!, style: t.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          for (final r in refs)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sourceRefLabel(l, source, r, lang),
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (r.url != null)
                    SelectableText(
                      r.url!,
                      style: t.bodySmall?.copyWith(color: scheme.primary),
                      textDirection: TextDirection.ltr,
                    ),
                  if (!r.checkedOnline)
                    Text(l.notCheckedOnline, style: t.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
