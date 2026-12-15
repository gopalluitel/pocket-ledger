import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Spacing scale based on an 8-point grid (Material Design & HIG both use
/// 4/8pt rhythm). Using named tokens keeps spacing consistent on every screen.
abstract final class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Material 3 window size classes, used by [LayoutBuilder]s to adapt layouts.
abstract final class Breakpoints {
  /// >= 600 dp: tablets in portrait, large phones in landscape.
  static const double medium = 600;

  /// >= 840 dp: tablets in landscape, desktop/web.
  static const double expanded = 840;

  /// >= 1200 dp: large screens (extended navigation rail).
  static const double large = 1200;
}

/// App-wide design system: one seed colour generates an accessible
/// Material 3 tonal palette for both light and dark modes.
abstract final class AppTheme {
  /// Deep teal: calm and trustworthy for a finance app. White text on this
  /// colour has a contrast ratio of ~5.4:1 (passes WCAG AA).
  static const Color seed = Color(0xFF0F766E);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final radius = BorderRadius.circular(12);
    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      // Keeps every tap target at least 48x48 dp (WCAG 2.5.8 / Material).
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      // Platform-aware transitions: zoom on Android, slide + swipe-back on iOS.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        // centerTitle is left null so Flutter applies each platform's
        // convention (left-aligned on Android, centred on iOS).
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: radius),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        // Let error messages wrap instead of being cut off with "...".
        errorMaxLines: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: buttonText,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
