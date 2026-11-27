import 'package:flutter/material.dart';

/// The app's logo (white mosque with gold crescent on green), the same image
/// as the launcher icon. Generated from tool/icons/app_icon_source.webp by
/// tool/icons/generate_icons_test.dart. Decorative: screen readers skip it
/// because the app name is always shown next to it.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/branding/app_logo.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
