import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/constants.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../components/app_card.dart';
import '../components/app_logo.dart';
import '../components/app_top_bar.dart';
import '../components/content_updates_card.dart';
import '../components/content_widgets.dart';
import '../components/language_selector.dart';
import '../components/page_body.dart';

/// Settings: Language · Appearance · Information. No account options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final t = Theme.of(context).textTheme;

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
                    options: {
                      ThemeMode.system: l.themeSystem,
                      ThemeMode.light: l.themeLight,
                      ThemeMode.dark: l.themeDark,
                    },
                    selected: settings.themeMode,
                    onChanged: settings.setThemeMode,
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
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
                        ButtonSegment(value: ThemeMode.system, label: _segmentLabel(l.themeSystem)),
                        ButtonSegment(value: ThemeMode.light, label: _segmentLabel(l.themeLight)),
                        ButtonSegment(value: ThemeMode.dark, label: _segmentLabel(l.themeDark)),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (s) => settings.setThemeMode(s.first),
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

          SectionHeader(l.updatesTitle),
          const ContentUpdatesCard(),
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
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l.privacyPolicyTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showPrivacy(context),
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

  /// Privacy policy, bundled so it is readable offline (store requirement:
  /// the policy must be reachable inside the app).
  void _showPrivacy(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Never full height: keep a tappable dimmed area so the sheet can be closed.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.privacyPolicyTitle, style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            Text(l.privacyPolicyBody, style: t.bodyMedium),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Never full height: keep a tappable dimmed area so the sheet can be closed.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.xl),
        child: Column(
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
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(l.privacyNote, style: t.bodySmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Theme choice as radio rows (used with large text). One accessible node per
/// option: "Iftiin, radio button, selected".
class _ThemeRadioList extends StatelessWidget {
  const _ThemeRadioList({required this.options, required this.selected, required this.onChanged});

  final Map<ThemeMode, String> options;
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<ThemeMode>(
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
                title: Text(e.value),
                trailing: Radio<ThemeMode>(value: e.key),
              ),
            ),
        ],
      ),
    );
  }
}
