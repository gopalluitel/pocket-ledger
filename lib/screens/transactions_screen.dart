import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;

import '../models/expense.dart';
import '../models/expense_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';

/// Screen 3 - Listing screen: search, category filter chips and a
/// date-grouped list. Swipe left to delete (with Undo); screen-reader users
/// get the same action through a custom semantics action.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  ExpenseCategory? _filter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Expense e) {
    if (_filter != null && e.category != _filter) return false;
    if (_query.isEmpty) return true;
    return e.title.toLowerCase().contains(_query) ||
        (e.note?.toLowerCase().contains(_query) ?? false) ||
        e.category.label.toLowerCase().contains(_query);
  }

  void _delete(Expense expense) {
    final state = AppScope.read(context);
    state.deleteExpense(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => state.upsertExpense(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final items = state.expenses.where(_matches).toList();
    final total = items.fold<double>(0, (sum, e) => sum + e.amount);

    // Flatten into day headers + expense rows.
    final rows = <Object>[];
    DateTime? lastDay;
    for (final e in items) {
      final day = dateOnly(e.date);
      if (day != lastDay) {
        rows.add(day);
        lastDay = day;
      }
      rows.add(e);
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Insets.md, Insets.md, Insets.md, Insets.sm),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  labelText: 'Search expenses',
                  hintText: 'e.g. groceries',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Insets.md),
              child: Row(
                children: [
                  _chip(null, 'All', null),
                  for (final c in ExpenseCategory.values)
                    _chip(c, c.label, c.icon),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Insets.md, Insets.sm, Insets.md, Insets.xs),
              // liveRegion: screen readers announce the new count when
              // the search or filter changes.
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${items.length} '
                        '${items.length == 1 ? 'expense' : 'expenses'}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    Text(
                      'Total ${formatCurrency(total)}',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? SingleChildScrollView(
                      child: EmptyState(
                        icon: Icons.search_off,
                        title: 'No matching expenses',
                        message: 'Try a different search term or category.',
                        actionLabel: 'Clear filters',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _filter = null;
                          });
                        },
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: rows.length,
                      itemBuilder: (context, i) {
                        final row = rows[i];
                        if (row is DateTime) return _DayHeader(day: row);
                        final expense = row as Expense;
                        return _DismissibleExpense(
                          expense: expense,
                          onDelete: () => _delete(expense),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(ExpenseCategory? category, String label, IconData? icon) {
    return Padding(
      padding: const EdgeInsets.only(right: Insets.sm),
      child: ChoiceChip(
        label: Text(label),
        avatar: icon == null ? null : Icon(icon, size: 18),
        selected: _filter == category,
        onSelected: (_) => setState(() => _filter = category),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          Insets.md, Insets.md, Insets.md, Insets.xs),
      child: Semantics(
        header: true,
        child: Text(
          relativeDayLabel(day),
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}

class _DismissibleExpense extends StatelessWidget {
  const _DismissibleExpense({required this.expense, required this.onDelete});

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Delete', style: TextStyle(color: scheme.onErrorContainer)),
            const SizedBox(width: Insets.sm),
            Icon(Icons.delete_outline, color: scheme.onErrorContainer),
          ],
        ),
      ),
      child: Semantics(
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Delete expense'): onDelete,
        },
        child: ExpenseTile(expense: expense, showDate: false),
      ),
    );
  }
}
