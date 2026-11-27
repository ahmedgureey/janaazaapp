import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/app_logo.dart';
import '../components/app_card.dart';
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

    final t = Theme.of(context).textTheme;
    final categories = GuidanceCategory.values;

    // Compact header so all five stages are reachable quickly; the stages are
    // one timeline in the order the procedure is carried out.
    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, AppSpacing.xxl,
        ),
        children: [
          Row(
            children: [
              const AppLogo(size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(l.appName, style: t.titleSmall, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l.homeGreeting, style: t.displaySmall),
          const SizedBox(height: AppSpacing.xs),
          Text(l.homeIntro, style: t.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          if (settings.content.showsUnapproved) ...[
            const SizedBox(height: AppSpacing.lg),
            const ReviewBanner(),
          ],
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(l.homeSections),
          AppGroup(
            dividerIndent: AppSpacing.lg + 40 + AppSpacing.lg,
            children: [
              for (var i = 0; i < categories.length; i++)
                CategoryTile(
                  icon: categories[i].icon,
                  title: categories[i].title(l),
                  subtitle: categories[i].subtitle(l),
                  trailingLabel: _stepCountLabel(context, settings, categories[i]),
                  isFirst: i == 0,
                  isLast: i == categories.length - 1,
                  onTap: () => openCategory(context, categories[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String? _stepCountLabel(
    BuildContext context,
    AppSettings settings,
    GuidanceCategory category,
  ) {
    final gender = settings.gender;
    // Before a man/woman choice, a gender-specific count would be misleading.
    if (gender == null && settings.content.hasGenderVariants(category)) return null;
    final count = settings.content.stepsFor(category, gender ?? Gender.male).length;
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
