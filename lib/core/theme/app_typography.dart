import 'package:flutter/material.dart';

/// Typography scale.
///
/// Latin/Somali text uses the platform font (Roboto / SF Pro).
/// Arabic religious text uses [arabic] with generous line height so that
/// diacritics (tashkeel) never collide. No font is downloaded at runtime.
abstract final class AppTypography {
  /// Arabic font families tried in order. A bundled font (e.g. Amiri) can be
  /// prepended here once its asset is added — see IMPLEMENTATION_ROADMAP.md.
  static const List<String> arabicFallback = [
    'Noto Naskh Arabic',
    'Geeza Pro',
    'Arial',
  ];

  /// Minimum line height for Arabic UI text: fully vocalized words carry
  /// marks above (shaddah, fatḥah, tanwīn) and below (kasrah), which collide
  /// or clip at the tight Latin line heights.
  static const double arabicMinHeight = 1.7;

  /// The text theme; [arabic] uses the Arabic font fallback and taller lines.
  static TextTheme textTheme(Color ink, Color muted, {bool arabic = false}) {
    final base = _latin(ink, muted);
    if (!arabic) return base;
    TextStyle? ar(TextStyle? s) => s?.copyWith(
          fontFamilyFallback: arabicFallback,
          height: (s.height ?? 1.2) < arabicMinHeight ? arabicMinHeight : s.height,
          letterSpacing: 0, // tracking breaks Arabic letter joining
        );
    return base.copyWith(
      displaySmall: ar(base.displaySmall),
      headlineSmall: ar(base.headlineSmall),
      titleLarge: ar(base.titleLarge),
      titleMedium: ar(base.titleMedium),
      titleSmall: ar(base.titleSmall),
      bodyLarge: ar(base.bodyLarge)?.copyWith(height: 1.9),
      bodyMedium: ar(base.bodyMedium)?.copyWith(height: 1.85),
      bodySmall: ar(base.bodySmall)?.copyWith(height: 1.8),
      labelLarge: ar(base.labelLarge),
      labelMedium: ar(base.labelMedium),
      labelSmall: ar(base.labelSmall),
    );
  }

  static TextTheme _latin(Color ink, Color muted) {
    return TextTheme(
      // Page titles: calm, not oversized.
      displaySmall: TextStyle(
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: TextStyle(fontSize: 17, height: 1.6, color: ink),
      bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: ink),
      bodySmall: TextStyle(fontSize: 13, height: 1.45, color: muted),
      labelLarge: const TextStyle(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: muted,
      ),
    );
  }

  /// Arabic religious text (Qur'an, hadith, duas).
  static TextStyle arabic(Color ink, {double fontSize = 24}) => TextStyle(
        fontSize: fontSize,
        height: 2.0,
        color: ink,
        fontFamilyFallback: arabicFallback,
      );
}
