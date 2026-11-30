import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models.dart';
import 'app_card.dart';

/// One stage of the funeral journey on Home, drawn as a node on a vertical
/// timeline so the order of the procedure (death → washing → shrouding →
/// prayer → burial) is visible at a glance. Used inside an [AppGroup].
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingLabel,
    this.isCurrent = false,
    this.isFirst = false,
    this.isLast = false,
  });

  /// Stage number shown in the timeline node (1-based).
  final int number;

  /// The stage the user is on: its number circle is filled.
  final bool isCurrent;
  final String title;
  final String subtitle;
  final String? trailingLabel;
  final VoidCallback onTap;

  /// Hide the connector above the first node / below the last node.
  final bool isFirst;
  final bool isLast;

  static const double _node = 36;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget line(bool visible) => Expanded(
          child: Center(
            child: Container(width: 2, color: visible ? scheme.primaryContainer : Colors.transparent),
          ),
        );

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _node,
                    child: Column(
                      children: [
                        line(!isFirst),
                        // Current stage is filled; the rest are outlined.
                        Container(
                          width: _node,
                          height: _node,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isCurrent ? scheme.primary : scheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.primary, width: 2),
                          ),
                          child: Text(
                            '$number',
                            style: t.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isCurrent ? scheme.onPrimary : scheme.primary,
                            ),
                          ),
                        ),
                        line(!isLast),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: t.titleMedium),
                          const SizedBox(height: 2),
                          // Detail and step count on one line keeps every row short.
                          Text.rich(
                            TextSpan(
                              text: subtitle,
                              style: t.bodySmall,
                              children: [
                                if (trailingLabel != null)
                                  TextSpan(
                                    // Non-breaking: "7 tallaabo" never splits across lines.
                                    text: ' · ${trailingLabel!.replaceAll(' ', ' ')}',
                                    style: t.labelSmall?.copyWith(color: scheme.primary),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.chevron_right_rounded, size: AppIconSize.md, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A numbered step row (category overview). Used inside an [AppGroup].
class StepRow extends StatelessWidget {
  const StepRow({super.key, required this.number, required this.title, required this.onTap});

  final int number;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                    child: Text('$number', style: t.labelLarge?.copyWith(color: scheme.onPrimaryContainer)),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: Text(title, style: t.bodyLarge?.copyWith(height: 1.35))),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.chevron_right_rounded, size: AppIconSize.md, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A link to another place in the app (a related dua, the next stage, the
/// references): icon, text label and chevron, so the action never relies on
/// the icon alone. Same proportions as [StepRow]; used inside an [AppGroup].
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.icon, required this.title, this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                    child: Icon(icon, size: AppIconSize.sm, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: t.bodyLarge?.copyWith(height: 1.35)),
                        if (subtitle != null) Text(subtitle!, style: t.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.chevron_right_rounded, size: AppIconSize.md, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two equal halves, "Rag" | "Dumar"; the chosen one is filled green with
/// white bold text.
class GenderToggle extends StatelessWidget {
  const GenderToggle({super.key, required this.selected, required this.onChanged});

  final Gender selected;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<Gender>(
        showSelectedIcon: false,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.primary : scheme.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.primary,
          ),
          textStyle: WidgetStatePropertyAll(t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        segments: [
          ButtonSegment(value: Gender.male, label: Text(l.duasGenderMen)),
          ButtonSegment(value: Gender.female, label: Text(l.duasGenderWomen)),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
