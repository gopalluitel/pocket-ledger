import 'package:flutter/material.dart';

import '../models/expense_category.dart';

/// Circular category icon. Decorative only: the category name is always
/// shown/announced as text next to it, so it is excluded from semantics.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({super.key, required this.category, this.radius = 20});

  final ExpenseCategory category;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: category.color(brightness),
        child: Icon(
          category.icon,
          size: radius,
          color: category.onColor(brightness),
        ),
      ),
    );
  }
}
