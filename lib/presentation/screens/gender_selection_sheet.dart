import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import '../components/selection_cards.dart';

/// Male / female selection as a bottom sheet (SCREEN_FLOW.md §3, item 4).
/// Returns the chosen [Gender], or null if dismissed.
Future<Gender?> showGenderSelectionSheet(BuildContext context, {required Gender? current}) {
  return showModalBottomSheet<Gender>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _GenderSheet(current: current),
  );
}

class _GenderSheet extends StatelessWidget {
  const _GenderSheet({required this.current});

  final Gender? current;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(l.genderSheetTitle, style: t.titleLarge)),
          const SizedBox(height: AppSpacing.xs),
          Text(l.genderSheetHint, style: t.bodySmall),
          const SizedBox(height: AppSpacing.xl),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GenderOptionCard(
                    icon: Icons.man_rounded,
                    label: l.genderMale,
                    selected: current == Gender.male,
                    onTap: () => Navigator.pop(context, Gender.male),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: GenderOptionCard(
                    icon: Icons.woman_rounded,
                    label: l.genderFemale,
                    selected: current == Gender.female,
                    onTap: () => Navigator.pop(context, Gender.female),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
