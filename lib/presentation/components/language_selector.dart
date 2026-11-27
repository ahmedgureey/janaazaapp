import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';

/// Language list; each option is written in its own language and script.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppLanguage selected;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RadioGroup<AppLanguage>(
      groupValue: selected,
      onChanged: (l) {
        if (l != null) onChanged(l);
      },
      child: Column(
        children: [
          for (final lang in AppLanguage.values) ...[
            if (lang != AppLanguage.values.first)
              Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
            // One accessible node per language: "English, radio button, selected".
            MergeSemantics(
              child: ListTile(
                onTap: () => onChanged(lang),
                title: Text(
                  lang.nativeName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: lang == selected ? scheme.primary : null,
                  ),
                ),
                trailing: Radio<AppLanguage>(value: lang),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
