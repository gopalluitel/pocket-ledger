import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/spending_summary_card.dart';

/// Screen 2 - Home / Overview dashboard.
///
/// Visual hierarchy: month total (largest type) -> key stats -> category
/// breakdown -> recent activity. On wide screens the recent list moves into
/// a second column (LayoutBuilder + Expanded flex ratios).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final monthLabel = formatMonthYear(now);
    final monthExpenses = state.expensesInMonth(now);
    final spent = state.totalForMonth(now);
    final byCategory = state.totalsByCategory(now);
    final recent = state.expenses.take(5).toList();

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Hello, ${state.displayName.split(' ').first}',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          "Here's your spending for $monthLabel",
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: Insets.md),
        SpendingSummaryCard(
          spent: spent,
          budget: state.totalBudget,
          monthLabel: monthLabel,
        ),
        const SizedBox(height: Insets.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.receipt_long_outlined,
                label: 'Transactions',
                value: '${monthExpenses.length}',
              ),
            ),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: StatTile(
                icon: Icons.calendar_today_outlined,
                label: 'Daily average',
                value: formatCurrency(spent / now.day),
              ),
            ),
          ],
        ),
        const SizedBox(height: Insets.lg),
        const SectionHeader(title: 'Spending by category'),
        const SizedBox(height: Insets.sm),
        if (byCategory.isEmpty)
          const EmptyState(
            icon: Icons.pie_chart_outline,
            title: 'No spending yet this month',
            message: 'Add an expense to see your category breakdown.',
          )
        else
          CategoryBreakdown(totals: byCategory),
      ],
    );

    final recentSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent expenses',
          actionLabel: 'See all',
          onAction: onSeeAll,
        ),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Nothing here yet',
            message: 'Tap "Add expense" to record your first one.',
          )
        else
          Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                for (final e in recent) ExpenseTile(expense: e),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Window size class (MediaQuery) decides the column count, so a
        // landscape phone gets two columns even after the rail takes space.
        final wide =
            MediaQuery.sizeOf(context).width >= Breakpoints.expanded &&
                constraints.maxWidth >= 700;
        final pad =
            constraints.maxWidth >= Breakpoints.medium ? Insets.lg : Insets.md;

        return ListView(
          // Bottom padding keeps the last item clear of the FAB.
          padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: summary),
                          const SizedBox(width: Insets.lg),
                          Expanded(flex: 2, child: recentSection),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          summary,
                          const SizedBox(height: Insets.lg),
                          recentSection,
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
