import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../components/app_logo.dart';
import 'root_shell.dart';

/// Clean splash: centred logo, app name, short fade/scale entrance,
/// then a fade into the main shell. Total ≈ 1.05 s.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.skip = false});

  final bool skip;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<double> _scale = Tween(begin: 0.92, end: 1.0)
      .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    if (widget.skip) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _goHome());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && reduceMotion(context)) {
        _c.value = 1;
        _goHome();
      } else {
        _start();
      }
    });
  }

  void _start() {
    _c.forward().then((_) async {
      // Short hold only: users may urgently need guidance.
      await Future<void>.delayed(const Duration(milliseconds: 150));
      _goHome();
    });
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion(context) ? Duration.zero : AppDurations.slow,
        pageBuilder: (_, _, _) => const RootShell(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 96),
                const SizedBox(height: AppSpacing.xl),
                Text(context.l10n.appName, style: t.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(context.l10n.appTagline, style: t.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
