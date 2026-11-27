import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Flat card: surface colour, hairline border, no shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.card,
    this.selected = false,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = Material(
      color: color ?? (selected ? scheme.primaryContainer : scheme.surface),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.lgAll,
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    // A tappable card is announced as ONE button labelled with its text.
    return onTap == null ? card : MergeSemantics(child: Semantics(button: true, child: card));
  }
}

/// One calm surface holding related rows, separated by hairline dividers —
/// used instead of a stack of separately bordered cards.
class AppGroup extends StatelessWidget {
  const AppGroup({super.key, required this.children, this.dividerIndent = 0});

  final List<Widget> children;

  /// Start indent of the dividers (e.g. to align with row text).
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.lgAll,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(indent: dividerIndent),
            children[i],
          ],
        ],
      ),
    );
  }
}
