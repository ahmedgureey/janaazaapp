import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_button.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../components/step_progress_indicator.dart';
import '../labels.dart';
import '../components/app_card.dart';
import '../components/religious_widgets.dart';
import '../components/selection_cards.dart';
import '../navigation.dart';
import 'category_overview_screen.dart';
import 'duas_screen.dart';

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

  void _go(int i) => reduceMotion(context)
      ? _pager.jumpToPage(i)
      : _pager.animateToPage(i, duration: AppDurations.medium, curve: Curves.easeOutCubic);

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
              itemBuilder: (_, i) => _StepPage(
                step: steps[i],
                next: i == steps.length - 1 ? nextStage(widget.category) : null,
              ),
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
              // Side by side normally; stacked full-width with large text so
              // "Kii hore" / "Xiga" are never cut (Previous stays first).
              child: Builder(builder: (context) {
                final previous = AppButton(
                  label: l.previous,
                  icon: Icons.arrow_back_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: index == 0 ? null : () => _go(index - 1),
                );
                final next = AppButton(
                  label: isLast ? l.finish : l.next,
                  // No icon on the last step so the full word fits on
                  // narrow phones (it was cut to "Dhamm…" at 375 px).
                  icon: isLast ? null : Icons.arrow_forward_rounded,
                  iconAfter: true,
                  // Finishing a stage returns to Home, where the whole
                  // journey is visible, instead of the step list just read.
                  onPressed: isLast ? () => backToHome(context) : () => _go(index + 1),
                );
                if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [previous, const SizedBox(height: AppSpacing.sm), next],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: previous),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: next),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step, this.next});

  final GuidanceStep step;

  /// On the last step of a stage: the stage that follows, offered as a link.
  final GuidanceCategory? next;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppScope.of(context).language.code;
    final related = AppScope.of(context).content.relatedDuas(step);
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
          Semantics(header: true, child: Text(step.title.resolve(lang), style: t.headlineSmall)),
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
          // The dua from the same hadith: one tap to its full text, Arabic and
          // meaning in the Duas section, instead of repeating it here.
          if (related.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(l.relatedDuas),
            AppGroup(
              children: [
                for (final d in related)
                  LinkRow(
                    icon: Icons.menu_book_outlined,
                    title: d.title.resolve(lang),
                    onTap: () => DuasScreen.open(context, [d]),
                  ),
              ],
            ),
          ],
          if (step.sourceRefs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            SourceList(refs: step.sourceRefs),
          ],
          if (next case final n?) ...[
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(l.nextStage),
            AppGroup(
              children: [
                LinkRow(
                  icon: n.icon,
                  title: n.title(l),
                  subtitle: n.subtitle(l),
                  onTap: () => openCategory(context, n, continueJourney: true),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
