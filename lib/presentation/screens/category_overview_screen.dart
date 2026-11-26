import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_button.dart';
import '../components/app_card.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../labels.dart';
import 'gender_selection_sheet.dart';
import 'step_viewer_screen.dart';

/// Lists the steps of one category and starts the step viewer.
class CategoryOverviewScreen extends StatelessWidget {
  const CategoryOverviewScreen({super.key, required this.category});

  final GuidanceCategory category;

  /// Gender used for filtering. Categories without gender variants fall back
  /// to the last choice (or male) — their steps are expected to be `both`.
  static Gender effectiveGender(AppSettings s) => s.gender ?? Gender.male;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final gender = effectiveGender(settings);
    final steps = settings.content.stepsFor(category, gender);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppTopBar(
        title: category.title(l),
        subtitle: settings.content.hasGenderVariants(category) ? gender.label(l) : null,
        actions: [
          if (settings.content.hasGenderVariants(category))
            TextButton(
              onPressed: () async {
                final g = await showGenderSelectionSheet(context, current: gender);
                if (g != null) settings.setGender(g);
              },
              child: Text(l.genderChange),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: steps.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: category.icon,
                  title: l.contentPendingTitle,
                  message: l.contentPendingBody,
                ),
              ),
            )
          : PageBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, AppSpacing.xl,
                ),
                children: [
                  Row(
                    children: [
                      IconBadge(icon: category.icon, size: 52),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(category.subtitle(l), style: t.titleMedium),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(l.stepsCount(steps.length), style: t.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < steps.length; i++) ...[
                          if (i > 0) const Divider(indent: 64),
                          ListTile(
                            onTap: () => _open(context, category, i),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: scheme.primaryContainer,
                              foregroundColor: scheme.onPrimaryContainer,
                              child: Text('${i + 1}', style: t.labelLarge),
                            ),
                            title: Text(
                              steps[i].title.resolve(settings.language.code),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: steps[i].isApproved
                                ? null
                                : Icon(Icons.edit_note_rounded,
                                    color: scheme.onSurfaceVariant, size: 20),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: steps.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, AppSpacing.lg,
                ),
                child: PageBody(
                  child: AppButton(
                    label: l.start,
                    icon: Icons.arrow_forward_rounded,
                    iconAfter: true,
                    expand: true,
                    onPressed: () => _open(context, category, 0),
                  ),
                ),
              ),
            ),
    );
  }

  void _open(BuildContext context, GuidanceCategory category, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StepViewerScreen(category: category, initialIndex: index),
      ),
    );
  }
}
