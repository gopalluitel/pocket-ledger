import 'package:flutter/material.dart';

/// Spending categories. Each has an icon AND a colour so that meaning is
/// never conveyed by colour alone (WCAG 1.4.1).
///
/// Two tones are defined per category: a dark tone for light mode and a
/// light tone for dark mode, so icons and chart bars keep sufficient contrast
/// against the background in both themes.
enum ExpenseCategory {
  food('Food & drink', Icons.restaurant, Color(0xFFC2410C), Color(0xFFFDBA74)),
  transport(
      'Transport', Icons.directions_bus, Color(0xFF1D4ED8), Color(0xFF93C5FD)),
  shopping(
      'Shopping', Icons.shopping_bag, Color(0xFF7E22CE), Color(0xFFD8B4FE)),
  bills('Bills', Icons.receipt_long, Color(0xFF0F766E), Color(0xFF5EEAD4)),
  entertainment(
      'Entertainment', Icons.movie, Color(0xFFBE185D), Color(0xFFF9A8D4)),
  health('Health', Icons.local_hospital, Color(0xFF15803D), Color(0xFF86EFAC)),
  other('Other', Icons.category, Color(0xFF475569), Color(0xFFCBD5E1));

  const ExpenseCategory(this.label, this.icon, this.lightColor, this.darkColor);

  final String label;
  final IconData icon;
  final Color lightColor;
  final Color darkColor;

  Color color(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  /// Foreground colour to place on top of [color].
  Color onColor(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF1A1A1A) : Colors.white;

  /// Safe parsing for API/JSON values: unknown values fall back to [other].
  static ExpenseCategory fromName(String? name) => ExpenseCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ExpenseCategory.other);
}
