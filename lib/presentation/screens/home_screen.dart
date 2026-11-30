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
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.md, AppSpacing.gutter, AppSpacing.lg,
        ),
        children: [
          // One compact header: logo, app name and greeting side by side.
          Row(
            children: [
              const AppLogo(size: 40),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.appName, style: t.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    Text(l.homeGreeting, style: t.titleLarge),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const _AyahBanner(),
          const SizedBox(height: AppSpacing.md),
          SectionHeader(l.homeSections),
          AppGroup(
            dividerIndent: AppSpacing.lg + 36 + AppSpacing.md,
            children: [
              for (var i = 0; i < categories.length; i++)
                CategoryTile(
                  number: i + 1,
                  title: categories[i].title(l),
                  subtitle: categories[i].subtitle(l),
                  trailingLabel: _stepCountLabel(context, settings, categories[i]),
                  isCurrent: categories[i] == settings.currentStage,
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
    final l = context.l10n;
    final gender = settings.gender;
    if (gender != null) {
      final count = settings.content.stepsFor(category, gender).length;
      return count == 0 ? null : l.stepsCount(count);
    }
    // No man/woman choice yet: one count if both agree, otherwise a range.
    final male = settings.content.stepsFor(category, Gender.male).length;
    final female = settings.content.stepsFor(category, Gender.female).length;
    final lo = male < female ? male : female;
    final hi = male < female ? female : male;
    if (hi == 0) return null;
    return lo == hi ? l.stepsCount(hi) : l.stepsCountRange(lo, hi);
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
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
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
                  style: AppTypography.arabic(scheme.onPrimaryContainer, fontSize: 20).copyWith(height: 1.3),
                ),
              ),
            ),
          ),
          if (showMeaning) ...[
            const SizedBox(height: 2),
            Text(l.homeAyahMeaning, textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: scheme.onPrimaryContainer)),
          ],
          const SizedBox(height: 2),
          Text(l.homeAyahRef, textAlign: TextAlign.center, style: t.labelSmall?.copyWith(color: scheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}
