import 'package:flutter/material.dart';

/// Brand palette for Hage Janaazo.
///
/// Calm, respectful tones: a deep green as the primary brand colour,
/// a warm off-white background and a restrained sand/gold accent.
/// Screens must never use raw hex values — always go through
/// [Theme.of(context).colorScheme] or these tokens.
abstract final class AppColors {
  // Brand
  static const Color green900 = Color(0xFF123B32);
  static const Color green700 = Color(0xFF1E5A4C);
  static const Color green500 = Color(0xFF2F7A68);
  static const Color green300 = Color(0xFF7FC4AE);
  static const Color green100 = Color(0xFFE3EFEA);
  static const Color green50 = Color(0xFFF1F7F4);

  static const Color sand500 = Color(0xFFB08D57);
  static const Color sand100 = Color(0xFFF3EBDD);

  // Neutrals (light)
  static const Color background = Color(0xFFFAF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1C2321);
  static const Color inkMuted = Color(0xFF5E6A66);
  static const Color outline = Color(0xFFE4E1DA);

  // Neutrals (dark)
  static const Color backgroundDark = Color(0xFF0F1513);
  static const Color surfaceDark = Color(0xFF17201D);
  static const Color surfaceDarkHigh = Color(0xFF1F2A26);
  static const Color inkDark = Color(0xFFE7ECEA);
  static const Color inkMutedDark = Color(0xFFA3B0AB);
  static const Color outlineDark = Color(0xFF2C3833);

  // Neutrals (sepia): warm paper.
  static const Color backgroundSepia = Color(0xFFF3EAD6);
  static const Color surfaceSepia = Color(0xFFFBF5E8);
  static const Color inkSepia = Color(0xFF3B2F22);
  static const Color inkMutedSepia = Color(0xFF6B5A45);
  static const Color outlineSepia = Color(0xFFE3D6BC);

  // Status
  static const Color warning = Color(0xFF7F5810); // 5.66:1 on warningContainer (WCAG AA)
  static const Color warningContainer = Color(0xFFFBF1DC);
  static const Color error = Color(0xFFB3261E);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: green700,
    onPrimary: Colors.white,
    primaryContainer: green100,
    onPrimaryContainer: green900,
    secondary: sand500,
    onSecondary: Colors.white,
    secondaryContainer: sand100,
    onSecondaryContainer: Color(0xFF4A3818),
    tertiary: green500,
    onTertiary: Colors.white,
    error: error,
    onError: Colors.white,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: inkMuted,
    surfaceContainerLowest: surface,
    surfaceContainerLow: green50,
    surfaceContainer: Color(0xFFF4F2EE),
    surfaceContainerHigh: Color(0xFFEFECE6),
    surfaceContainerHighest: Color(0xFFE9E6DF),
    // Borders that identify controls (outlined buttons, unselected radios,
    // segment edges) need 3:1 against the surface (WCAG 2.2 SC 1.4.11):
    // 3.7:1 on white. Hairline dividers keep the lighter outlineVariant.
    outline: Color(0xFF8A857B),
    outlineVariant: outline,
    shadow: Colors.black,
    inverseSurface: ink,
    onInverseSurface: background,
    inversePrimary: green300,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: green300,
    onPrimary: green900,
    primaryContainer: Color(0xFF1D3F37),
    onPrimaryContainer: green100,
    secondary: Color(0xFFD4B784),
    onSecondary: Color(0xFF3A2B10),
    secondaryContainer: Color(0xFF3B3122),
    onSecondaryContainer: sand100,
    tertiary: green300,
    onTertiary: green900,
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    surface: surfaceDark,
    onSurface: inkDark,
    onSurfaceVariant: inkMutedDark,
    surfaceContainerLowest: backgroundDark,
    surfaceContainerLow: Color(0xFF141C19),
    surfaceContainer: surfaceDark,
    surfaceContainerHigh: surfaceDarkHigh,
    surfaceContainerHighest: Color(0xFF26332E),
    outline: Color(0xFF6F7E78), // 3.7:1 on surfaceDark (SC 1.4.11)
    outlineVariant: outlineDark,
    shadow: Colors.black,
    inverseSurface: inkDark,
    onInverseSurface: backgroundDark,
    inversePrimary: green700,
  );

  static const ColorScheme sepiaScheme = ColorScheme(
    brightness: Brightness.light,
    primary: green700,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE4E3C9),
    onPrimaryContainer: green900,
    secondary: sand500,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFEFE2C6),
    onSecondaryContainer: Color(0xFF4A3818),
    tertiary: green500,
    onTertiary: Colors.white,
    error: error,
    onError: Colors.white,
    surface: surfaceSepia,
    onSurface: inkSepia,
    onSurfaceVariant: inkMutedSepia,
    surfaceContainerLowest: surfaceSepia,
    surfaceContainerLow: Color(0xFFF6EEDC),
    surfaceContainer: Color(0xFFF0E6D0),
    surfaceContainerHigh: Color(0xFFEBE0C8),
    surfaceContainerHighest: Color(0xFFE5D9BF),
    outline: Color(0xFF8C7A5E),
    outlineVariant: outlineSepia,
    shadow: Colors.black,
    inverseSurface: inkSepia,
    onInverseSurface: backgroundSepia,
    inversePrimary: green300,
  );

  static Color backgroundFor(Brightness b) =>
      b == Brightness.dark ? backgroundDark : background;
}
