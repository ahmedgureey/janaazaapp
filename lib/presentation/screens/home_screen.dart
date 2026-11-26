import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_logo.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../components/selection_cards.dart';
import '../labels.dart';
import 'category_overview_screen.dart';
import 'gender_selection_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);

    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, AppSpacing.xxl,
        ),
        children: [
          PageHeader(
            leading: Row(
              children: [
                const AppLogo(size: 36),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l.appName,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            title: l.homeGreeting,
            subtitle: l.homeIntro,
          ),
          if (settings.content.showsUnapproved) ...[
            const SizedBox(height: AppSpacing.xl),
            const ReviewBanner(),
          ],
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(l.homeSections),
          for (final category in GuidanceCategory.values) ...[
            CategoryTile(
              icon: category.icon,
              title: category.title(l),
              subtitle: category.subtitle(l),
              trailingLabel: _stepCountLabel(context, settings, category),
              onTap: () => openCategory(context, category),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }

  String? _stepCountLabel(
    BuildContext context,
    AppSettings settings,
    GuidanceCategory category,
  ) {
    final gender = settings.gender ?? Gender.male;
    final count = settings.content.stepsFor(category, gender).length;
    return count == 0 ? null : context.l10n.stepsCount(count);
  }
}

/// Opens a category, asking for the deceased's gender first when the
/// category has gender-specific steps and no choice has been made yet.
Future<void> openCategory(BuildContext context, GuidanceCategory category) async {
  final settings = AppScope.read(context);
  if (settings.content.hasGenderVariants(category) && settings.gender == null) {
    final chosen = await showGenderSelectionSheet(context, current: null);
    if (chosen == null || !context.mounted) return;
    settings.setGender(chosen);
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CategoryOverviewScreen(category: category)),
  );
}
