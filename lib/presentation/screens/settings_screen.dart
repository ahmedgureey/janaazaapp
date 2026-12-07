import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/constants.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/platform/external_link.dart';
import '../components/app_card.dart';
import '../components/app_logo.dart';
import '../components/app_top_bar.dart';
import '../components/content_widgets.dart';
import '../components/language_selector.dart';
import '../components/page_body.dart';

/// Icon shown beside each theme option: sun, moon, open book (paper tones).
const _themeIcons = {
  AppThemeChoice.light: Icons.light_mode_rounded,
  AppThemeChoice.dark: Icons.dark_mode_rounded,
  AppThemeChoice.sepia: Icons.auto_stories_rounded,
};

/// Settings: Language · Appearance · Information. No account options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final t = Theme.of(context).textTheme;
    final themeLabels = {
      AppThemeChoice.light: l.themeLight,
      AppThemeChoice.dark: l.themeDark,
      AppThemeChoice.sepia: l.themeSepia,
    };

    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, AppSpacing.xxl),
        children: [
          PageHeader(title: l.settingsTitle),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(l.settingsLanguage),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: LanguageSelector(selected: settings.language, onChanged: settings.setLanguage),
          ),
          const SizedBox(height: AppSpacing.xl),

          SectionHeader(l.settingsAppearance),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.settingsTheme, style: t.titleSmall),
                const SizedBox(height: AppSpacing.md),
                // With large text three segments cannot fit readably, so the
                // same choice is shown as a vertical radio list (like Language).
                if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
                  _ThemeRadioList(
                    options: themeLabels,
                    selected: settings.themeChoice,
                    onChanged: settings.setThemeChoice,
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<AppThemeChoice>(
                      showSelectedIcon: false,
                      // The chosen option is bold as well as filled, so the
                      // state is not shown by the pale fill colour alone.
                      style: ButtonStyle(
                        textStyle: WidgetStateProperty.resolveWith(
                          (states) => t.labelLarge?.copyWith(
                            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                      segments: [
                        for (final e in themeLabels.entries)
                          ButtonSegment(
                            value: e.key,
                            icon: Icon(_themeIcons[e.key], size: 18),
                            label: _segmentLabel(e.value),
                          ),
                      ],
                      selected: {settings.themeChoice},
                      onSelectionChanged: (s) => settings.setThemeChoice(s.first),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                const Divider(),
                const SizedBox(height: AppSpacing.lg),
                Text(l.settingsTextSize, style: t.titleSmall),
                Row(
                  children: [
                    ExcludeSemantics(child: Text('A', style: t.bodySmall)),
                    Expanded(
                      child: Slider(
                        semanticFormatterCallback: (v) => '${l.settingsTextSize}: ${(v * 100).round()}%',
                        value: settings.textScale,
                        min: AppConstants.minTextScale,
                        max: AppConstants.maxTextScale,
                        divisions: 5,
                        label: '${(settings.textScale * 100).round()}%',
                        onChanged: settings.setTextScale,
                      ),
                    ),
                    ExcludeSemantics(child: Text('A', style: t.titleLarge)),
                  ],
                ),
                Text(l.textSizePreview, style: t.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          const _ContactCard(),
          const SizedBox(height: AppSpacing.xl),

          SectionHeader(l.settingsInformation),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l.about),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showAbout(context),
                ),
                const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                // Google Play requires the privacy policy to be linked inside
                // the app as well as on the store listing.
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l.privacyPolicy),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    final failed = l.linkOpenFailed;
                    if (!await openExternal(AppConstants.privacyPolicyUrl)) {
                      messenger?.showSnackBar(SnackBar(content: Text(failed)));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(child: Text(l.appVersion(AppConstants.appVersion), style: t.bodySmall)),
        ],
      ),
    );
  }

  /// Scaled down to fit rather than cut ("Taleef…") at large text sizes.
  Widget _segmentLabel(String text) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));

  void _showAbout(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Never full height: keep a tappable dimmed area so the sheet can be closed.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      // The offline note is a fixed footer below the scrolling content, so it
      // is always on screen on a phone. useSafeArea leaves the bottom inset to
      // the content, so the footer pads for the gesture/navigation bar.
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.lg),
              child: _aboutContent(context, l, t),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.lg + MediaQuery.viewPaddingOf(sheetContext).bottom,
            ),
            child: Row(
              children: [
                Icon(Icons.wifi_off_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(l.privacyNote, style: t.bodySmall)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutContent(BuildContext context, AppLocalizations l, TextTheme t) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const AppLogo(size: 48),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.appName, style: t.titleLarge),
                Text(l.appVersion(AppConstants.appVersion), style: t.bodySmall),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      Text(l.aboutBody, style: t.bodyLarge),
      const SizedBox(height: AppSpacing.xl),
      NoteBox(icon: Icons.info_outline_rounded, text: '${l.disclaimerTitle}: ${l.disclaimerBody}'),
    ],
  );
}

/// Theme choice as radio rows (used with large text). One accessible node per
/// option: "Iftiin, radio button, selected".
class _ThemeRadioList extends StatelessWidget {
  const _ThemeRadioList({required this.options, required this.selected, required this.onChanged});

  final Map<AppThemeChoice, String> options;
  final AppThemeChoice selected;
  final ValueChanged<AppThemeChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<AppThemeChoice>(
      groupValue: selected,
      onChanged: (m) {
        if (m != null) onChanged(m);
      },
      child: Column(
        children: [
          for (final e in options.entries)
            MergeSemantics(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => onChanged(e.key),
                leading: Icon(_themeIcons[e.key]),
                title: Text(e.value),
                trailing: Radio<AppThemeChoice>(value: e.key),
              ),
            ),
        ],
      ),
    );
  }
}

/// Contact card: title, then a WhatsApp row and an Email row (tinted icon
/// tile, small label, bold value). Tapping a row opens WhatsApp / email.
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(l.contactTitle, style: Theme.of(context).textTheme.titleLarge)),
          const SizedBox(height: AppSpacing.sm),
          _ContactRow(
            icon: Icons.chat_rounded,
            iconColor: const Color(0xFF168A45), // WhatsApp green, darkened to 3.9:1 on the tint
            tint: const Color(0xFFE3F7EA),
            label: l.contactWhatsApp,
            value: AppConstants.contactPhone,
            url: AppConstants.contactWhatsAppUrl,
          ),
          _ContactRow(
            icon: Icons.mail_outline_rounded,
            iconColor: Theme.of(context).colorScheme.primary,
            tint: Theme.of(context).colorScheme.primaryContainer,
            label: l.contactEmail,
            value: AppConstants.contactEmail,
            url: AppConstants.contactMailUrl,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.label,
    required this.value,
    required this.url,
  });

  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String label;
  final String value;
  final String url;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.contactOpenFailed;
    if (!await openExternal(url)) messenger?.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The fixed pale tints are made for the white light theme; on sepia paper
    // a soft wash of the icon colour blends in instead.
    final sepia = scheme.surface == AppColors.surfaceSepia;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: AppRadii.mdAll,
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: dark
                        ? iconColor.withValues(alpha: 0.18)
                        : sepia
                        ? iconColor.withValues(alpha: 0.12)
                        : tint,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(icon, color: iconColor, size: AppIconSize.md),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      Text(
                        value,
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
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
