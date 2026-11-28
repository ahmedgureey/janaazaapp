import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show AttributedString, LocaleStringAttribute;

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models.dart';
import '../components/app_logo.dart';
import '../components/app_card.dart';
import '../components/content_widgets.dart';
import '../components/page_body.dart';
import '../components/selection_cards.dart';
import '../labels.dart';
import '../navigation.dart';
import 'references_screen.dart';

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
          const SizedBox(height: AppSpacing.lg),
          const _AyahBanner(),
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
          // The single entry point to all sources: references are part of the
          // guidance, so they live here rather than under Settings.
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(l.settingsInformation),
          AppGroup(
            children: [
              LinkRow(
                icon: Icons.menu_book_outlined,
                title: l.references,
                subtitle: l.referencesSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ReferencesScreen()),
                ),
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

/// Qur'an 3:185 — "Every soul will taste death." Arabic, meaning, reference.
class _AyahBanner extends StatelessWidget {
  const _AyahBanner();

  static const _arabic = 'كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final showMeaning = Localizations.localeOf(context).languageCode != 'ar';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadii.lgAll,
      ),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Semantics(
              attributedLabel: AttributedString(
                _arabic,
                attributes: [LocaleStringAttribute(range: const TextRange(start: 0, end: _arabic.length), locale: const Locale('ar'))],
              ),
              child: ExcludeSemantics(
                child: Text(
                  _arabic,
                  textAlign: TextAlign.center,
                  locale: const Locale('ar'),
                  style: AppTypography.arabic(scheme.onPrimaryContainer, fontSize: 28),
                ),
              ),
            ),
          ),
          if (showMeaning) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l.homeAyahMeaning, textAlign: TextAlign.center, style: t.bodyLarge?.copyWith(color: scheme.onPrimaryContainer)),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(l.homeAyahRef, textAlign: TextAlign.center, style: t.labelMedium?.copyWith(color: scheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}
