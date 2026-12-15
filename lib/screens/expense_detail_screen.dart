import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import '../widgets/dialogs.dart';
import '../widgets/empty_state.dart';

/// Screen 4 - Detail screen for one expense, with Edit (primary) and
/// Delete (secondary, destructive, confirmed) actions.
class ExpenseDetailScreen extends StatefulWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  /// Last known copy, so the page doesn't flash "not found" while its exit
  /// animation plays after a delete.
  Expense? _lastKnown;

  void _edit(Expense e) => Navigator.of(context)
      .pushNamed(AppRoutes.expenseForm, arguments: e.id);

  Future<void> _delete(Expense e) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete this expense?',
      message: '"${e.title}" (${formatCurrency(e.amount)}) will be removed.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    navigator.pop();
    await state.deleteExpense(e.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${e.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.upsertExpense(e),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final expense = state.findById(widget.expenseId) ?? _lastKnown;
    _lastKnown = expense;

    if (expense == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Expense')),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Expense not found',
          message: 'It may have been deleted.',
        ),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense details'),
        actions: [
          IconButton(
            tooltip: 'Edit expense',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(expense),
          ),
          IconButton(
            tooltip: 'Delete expense',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(expense),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(Insets.lg),
              children: [
                Center(
                    child: CategoryAvatar(
                        category: expense.category, radius: 36)),
                const SizedBox(height: Insets.md),
                Semantics(
                  header: true,
                  child: Text(
                    expense.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  formatCurrency(expense.amount),
                  textAlign: TextAlign.center,
                  semanticsLabel: 'Amount ${formatCurrency(expense.amount)}',
                  style: theme.textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: Insets.lg),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: expense.category.icon,
                        label: 'Category',
                        value: expense.category.label,
                      ),
                      const Divider(height: 1),
                      _DetailRow(
                        icon: Icons.event_outlined,
                        label: 'Date',
                        value: formatLongDate(expense.date),
                      ),
                      const Divider(height: 1),
                      _DetailRow(
                        icon: expense.paymentMethod.icon,
                        label: 'Payment method',
                        value: expense.paymentMethod.label,
                      ),
                      if (expense.note != null) ...[
                        const Divider(height: 1),
                        _DetailRow(
                          icon: Icons.notes,
                          label: 'Note',
                          value: expense.note!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Insets.lg),
                FilledButton.icon(
                  onPressed: () => _edit(expense),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit expense'),
                ),
                const SizedBox(height: Insets.sm),
                OutlinedButton.icon(
                  onPressed: () => _delete(expense),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete expense'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: ExcludeSemantics(child: Icon(icon)),
      title: Text(
        label,
        style: theme.textTheme.labelMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );
  }
}
