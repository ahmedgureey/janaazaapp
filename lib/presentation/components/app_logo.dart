import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Vector app mark: an eight-pointed star (two overlapping squares — a classic
/// Islamic geometric motif) inside a rounded square. Drawn in code, so no
/// image asset is needed and it stays sharp at every size.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: AppLogoPainter(
            background: dark ? scheme.primaryContainer : scheme.primary,
            foreground: dark ? scheme.primary : scheme.onPrimary,
            accent: scheme.secondary,
          ),
        ),
      ),
    );
  }
}

/// Public so the icon generator (tool/icons) renders the exact same mark.
class AppLogoPainter extends CustomPainter {
  AppLogoPainter({
    required this.background,
    required this.foreground,
    required this.accent,
    this.fullBleed = false,
  });

  /// Square, unrounded background (iOS / Play icons are masked by the OS).
  final bool fullBleed;

  final Color background;
  final Color foreground;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final radius = fullBleed ? Radius.zero : Radius.circular(s * 0.28);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, radius), Paint()..color = background);

    final center = size.center(Offset.zero);
    final half = s * 0.24;
    final stroke = Paint()
      ..color = foreground
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeJoin = StrokeJoin.round;

    for (final angle in [0.0, math.pi / 4]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2),
        stroke,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, s * 0.07, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.background != background ||
      old.foreground != foreground ||
      old.accent != accent ||
      old.fullBleed != fullBleed;
}
