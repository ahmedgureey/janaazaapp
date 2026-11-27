import 'package:flutter/material.dart';

/// Standard app bar: flat, background-coloured, optional subtitle line.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
        (subtitle == null ? kToolbarHeight : 64) +
            (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The bar has a fixed height, so with very large system text the title
    // would be cut ("Salaadda jan…") and users would lose where they are.
    // Text grows up to 1.5× here and is then scaled down to fit — the whole
    // title stays visible. Body text keeps the full user setting.
    Widget fit(Widget child) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        );
    return AppBar(
      toolbarHeight: subtitle == null ? kToolbarHeight : 64,
      title: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            fit(Text(title, maxLines: 1)),
            if (subtitle != null) fit(Text(subtitle!, maxLines: 1, style: theme.textTheme.bodySmall)),
          ],
        ),
      ),
      actions: actions,
      bottom: bottom,
    );
  }
}

/// Large page header used on the top-level tabs (Home, Duas, Settings).
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.leading});

  final String title;
  final String? subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[leading!, const SizedBox(height: 20)],
        Semantics(header: true, child: Text(title, style: t.displaySmall)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: t.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )),
        ],
      ],
    );
  }
}
