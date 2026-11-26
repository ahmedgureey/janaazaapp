import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Centres page content and caps its width on tablets / large phones.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // heightFactor: 1 → size to the child vertically, so PageBody also works
    // inside unbounded slots such as Scaffold.bottomNavigationBar.
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: child,
      ),
    );
  }
}
