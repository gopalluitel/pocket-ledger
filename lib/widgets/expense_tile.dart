import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../routes.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

/// A single expense row, reused on the dashboard and transactions list.
/// Tapping opens the detail screen. [ListTile] provides ink ripple (pressed),
/// hover and keyboard-focus highlights automatically.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.showDate = true});

  final Expense expense;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = showDate
        ? '${expense.category.label} · ${formatShortDate(expense.date)}'
        : expense.category.label;

    return ListTile(
      minVerticalPadding: 12,
      leading: CategoryAvatar(category: expense.category),
      title: Text(expense.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        formatCurrency(expense.amount),
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.expenseDetail, arguments: expense.id),
    );
  }
}
