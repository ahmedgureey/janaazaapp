import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_button.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../components/step_progress_indicator.dart';
import '../labels.dart';
import 'category_overview_screen.dart';
import '../components/religious_widgets.dart';

/// One step per page: illustration, title, instruction, optional Arabic text,
/// note and references. Swipe or use Previous / Next.
class StepViewerScreen extends StatefulWidget {
  const StepViewerScreen({super.key, required this.category, this.initialIndex = 0});

  final GuidanceCategory category;
  final int initialIndex;

  @override
  State<StepViewerScreen> createState() => _StepViewerScreenState();
}

class _StepViewerScreenState extends State<StepViewerScreen> {
  late final PageController _pager = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _go(int i) => _pager.animateToPage(
        i,
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final gender = CategoryOverviewScreen.effectiveGender(settings);
    final steps = settings.content.stepsFor(widget.category, gender);
    if (steps.isEmpty) {
      return Scaffold(appBar: AppTopBar(title: widget.category.title(l)));
    }
    final index = _index.clamp(0, steps.length - 1);
    final isLast = index == steps.length - 1;

    return Scaffold(
      appBar: AppTopBar(
        title: widget.category.title(l),
        subtitle: settings.content.hasGenderVariants(widget.category) ? gender.label(l) : null,
      ),
      body: Column(
        children: [
          PageBody(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, AppSpacing.xs, AppSpacing.gutter, AppSpacing.md,
              ),
              child: StepProgressIndicator(current: index + 1, total: steps.length),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pager,
              itemCount: steps.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _StepPage(step: steps[i]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          child: PageBody(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, AppSpacing.md, AppSpacing.gutter, AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l.previous,
                      icon: Icons.arrow_back_rounded,
                      variant: AppButtonVariant.secondary,
                      onPressed: index == 0 ? null : () => _go(index - 1),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: isLast ? l.finish : l.next,
                      icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                      iconAfter: true,
                      onPressed: isLast ? () => Navigator.pop(context) : () => _go(index + 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step});

  final GuidanceStep step;

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).language.code;
    final t = Theme.of(context).textTheme;

    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, AppSpacing.xxl,
        ),
        children: [
          // Show the illustration when the step has one; otherwise no empty
          // placeholder box — the instruction starts at the top.
          if (AppScope.of(context).content.illustrationFor(step) case final ill?) ...[
            IllustrationFrame(fallbackIcon: step.category.icon, illustration: ill),
            const SizedBox(height: AppSpacing.xl),
          ] else
            const SizedBox(height: AppSpacing.sm),
          ContentTags(status: step.status, classification: step.classification),
          const SizedBox(height: AppSpacing.md),
          Text(step.title.resolve(lang), style: t.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text(step.description.resolve(lang), style: t.bodyLarge),
          if (step.originalText != null) ...[
            const SizedBox(height: AppSpacing.xl),
            OriginalTextBlock(text: step.originalText!),
          ],
          if (step.note != null) ...[
            const SizedBox(height: AppSpacing.xl),
            NoteBox(text: step.note!.resolve(lang)),
          ],
          if (step.differences != null) ...[
            const SizedBox(height: AppSpacing.xl),
            DifferencesPanel(differences: step.differences!),
          ],
          if (step.sourceRefs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            SourceList(refs: step.sourceRefs),
          ],
        ],
      ),
    );
  }
}
