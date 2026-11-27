
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models.dart';
import 'local_picture_stub.dart' if (dart.library.io) 'local_picture_io.dart';

/// Arabic religious text. Always RTL, regardless of the UI language.
class ArabicText extends StatelessWidget {
  const ArabicText(this.text, {super.key, this.fontSize = 24});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textAlign: TextAlign.start,
          style: AppTypography.arabic(
            Theme.of(context).colorScheme.onSurface,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}

/// Tinted rounded square holding an icon — used by category tiles and lists.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.size = AppSizes.iconBadge});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadii.mdAll,
      ),
      child: Icon(icon, size: size * 0.5, color: scheme.onPrimaryContainer),
    );
  }
}

/// Small uppercase-style section label.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

/// Tappable pill showing a reference ("Source: …").
class SourceChip extends StatelessWidget {
  const SourceChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget - 8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    label,
                    style: t.labelMedium?.copyWith(color: scheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small rounded label. [warning] uses the amber status colours.
class InfoTag extends StatelessWidget {
  const InfoTag({super.key, required this.label, this.warning = false});

  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final bg = warning
        ? (dark ? AppColors.warning.withValues(alpha: 0.25) : AppColors.warningContainer)
        : scheme.primaryContainer;
    final fg = warning
        ? (dark ? AppColors.warningContainer : AppColors.warning)
        : scheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.smAll),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
    );
  }
}

/// Banner shown in reviewer builds so unapproved content is never mistaken
/// for authoritative guidance.
class ReviewBanner extends StatelessWidget {
  const ReviewBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? AppColors.warningContainer : AppColors.warning;
    return Container(
      width: double.infinity,
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: dark ? AppColors.warning.withValues(alpha: 0.2) : AppColors.warningContainer,
        borderRadius: AppRadii.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.rate_review_outlined, size: 20, color: fg),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              context.l10n.reviewBanner,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Note / caution box.
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.text, this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: AppRadii.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm empty / pending state.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.hourglass_empty_rounded,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBadge(icon: icon, size: 64),
          const SizedBox(height: AppSpacing.xl),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: t.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Frame for a step illustration. Shows the asset when available, otherwise a
/// Frame for a step illustration (16:9, never stretched or cropped).
///
/// * With an [illustration]: shows the SVG/raster asset, a localized caption
///   below it, a screen-reader description, and — when not approved — a
///   "not approved" tag so it is never mistaken for authoritative guidance.
/// * Without one, or if the asset fails to load: a quiet placeholder with the
///   category icon (no figurative imagery).
class IllustrationFrame extends StatelessWidget {
  const IllustrationFrame({super.key, required this.fallbackIcon, this.illustration});

  final IconData fallbackIcon;
  final Illustration? illustration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final ill = illustration;

    final image = ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ill == null
            ? _placeholder(scheme)
            : ColoredBox(
                // Matches the illustrations' own background so letterboxing
                // (if any) is invisible.
                color: AppColors.green50,
                child: _picture(ill, scheme),
              ),
      ),
    );

    return Semantics(
      image: true,
      label: ill?.alt.resolve(lang) ?? l.illustration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              image,
              if (ill != null && !ill.isApproved)
                PositionedDirectional(
                  top: AppSpacing.sm,
                  start: AppSpacing.sm,
                  child: InfoTag(label: l.illustrationPending, warning: true),
                ),
            ],
          ),
          if (ill != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ExcludeSemantics(
              child: Text(ill.caption.resolve(lang), style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ],
      ),
    );
  }

  /// Bundled asset, or a file downloaded by a content update.
  Widget _picture(Illustration ill, ColorScheme scheme) {
    Widget onError(BuildContext _, Object _, StackTrace? _) => _placeholder(scheme);
    if (ill.isLocalFile) {
      return localPicture(ill.file, svg: ill.isSvg, onError: onError);
    }
    return ill.isSvg
        ? SvgPicture.asset(ill.file, fit: BoxFit.contain, excludeFromSemantics: true, errorBuilder: onError)
        : Image.asset(ill.file, fit: BoxFit.contain, excludeFromSemantics: true, errorBuilder: onError);
  }

  Widget _placeholder(ColorScheme scheme) => ColoredBox(
        color: scheme.surfaceContainerLow,
        child: Center(
          child: Icon(fallbackIcon, size: 56, color: scheme.primary.withValues(alpha: 0.45)),
        ),
      );
}
