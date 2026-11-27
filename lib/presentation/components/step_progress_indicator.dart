import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_spacing.dart';

/// "Step 3 of 9" label with a rounded linear bar. Direction-aware (fills from
/// the right in Arabic).
class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({super.key, required this.current, required this.total});

  /// 1-based.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final value = total == 0 ? 0.0 : current / total;
    return Semantics(
      label: context.l10n.stepOf(current, total),
      // Screen readers announce "Step 3 / 9" when the page changes.
      liveRegion: true,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.stepOf(current, total), style: t.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: reduceMotion(context) ? Duration.zero : AppDurations.medium,
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => ClipRRect(
              borderRadius: AppRadii.pillAll,
              child: LinearProgressIndicator(value: v),
            ),
          ),
        ],
      ),
    );
  }
}
