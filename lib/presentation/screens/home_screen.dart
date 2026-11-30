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
                    Text(l.homeGreeting, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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

/// Centered text whose lines are kept even in length: when it wraps, it is laid
/// out at the narrowest width that still needs the same number of lines, so no
/// single word is left alone on the last line.
class _BalancedText extends StatelessWidget {
  const _BalancedText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    return LayoutBuilder(builder: (context, c) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: dir,
        textScaler: scaler,
        textAlign: TextAlign.center,
      );
      int lines(double w) {
        painter.layout(maxWidth: w);
        return painter.computeLineMetrics().length;
      }

      var width = c.maxWidth;
      final n = lines(width);
      if (n > 1) {
        var lo = width / n, hi = width;
        while (hi - lo > 1) {
          final mid = (lo + hi) / 2;
          if (lines(mid) > n) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        width = hi.ceilToDouble();
      }
      painter.dispose();
      return Center(
        child: SizedBox(
          width: width,
          child: Text(text, textAlign: TextAlign.center, style: style),
        ),
      );
    });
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
            _BalancedText(
              l.homeAyahMeaning,
              style: t.labelSmall?.copyWith(fontWeight: FontWeight.w400, height: 1.4, color: scheme.onPrimaryContainer),
            ),
          ],
          const SizedBox(height: 2),
          Text(l.homeAyahRef, textAlign: TextAlign.center, style: t.labelSmall?.copyWith(color: scheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}
