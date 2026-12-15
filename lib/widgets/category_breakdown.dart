import 'package:flutter/material.dart';

import '../models/expense_category.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

/// Accessible horizontal bar chart of spending per category.
///
/// Each bar is labelled with the category name and amount as text (not
/// colour alone), and each row is announced as one sentence by screen readers.
class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({super.key, required this.totals});

  /// Category totals, already sorted highest first.
  final Map<ExpenseCategory, double> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grandTotal = totals.values.fold<double>(0, (a, b) => a + b);
    final max = totals.values.isEmpty ? 1.0 : totals.values.first;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Column(
          children: [
            for (final entry in totals.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Insets.sm),
                child: _BarRow(
                  category: entry.key,
                  amount: entry.value,
                  fraction: max == 0 ? 0 : entry.value / max,
                  percent: grandTotal == 0
                      ? 0
                      : (entry.value / grandTotal * 100).round(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.category,
    required this.amount,
    required this.fraction,
    required this.percent,
  });

  final ExpenseCategory category;
  final double amount;
  final double fraction;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      excludeSemantics: true,
      label: '${category.label}: ${formatCurrency(amount)}, '
          '$percent percent of spending',
      child: Row(
        children: [
          CategoryAvatar(category: category, radius: 18),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(category.label,
                          style: theme.textTheme.bodyLarge),
                    ),
                    Text(
                      '${formatCurrency(amount)}  ·  $percent%',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.xs + 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: 8,
                    color: category.color(theme.brightness),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
