import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, text }

/// The single button component used across the app.
/// Styling comes from the theme (see AppTheme); only the variant is chosen here.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.iconAfter = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Place the icon after the label (e.g. "Next →").
  final bool iconAfter;

  /// Stretch to the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    // Two lines before ellipsis: with large system text "Kii hore" must not
    // become "Kii h…".
    final text = Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center);
    final child = icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!iconAfter) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Flexible(child: text),
              if (iconAfter) ...[const SizedBox(width: 8), Icon(icon, size: 20)],
            ],
          );

    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(onPressed: onPressed, child: child),
      AppButtonVariant.secondary =>
        OutlinedButton(onPressed: onPressed, child: child),
      AppButtonVariant.text => TextButton(onPressed: onPressed, child: child),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
