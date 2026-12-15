import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/expense_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/category_avatar.dart';

/// Screen 6 - Budgets: responsive [SliverGrid] of category budget cards.
///
/// The grid uses a max tile width so the number of columns adapts to the
/// screen (2 on phones, 3-4 on tablets). Tile height grows with the user's
/// text-size setting via [MediaQuery.textScalerOf] so nothing is clipped.
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  Future<void> _editBudget(BuildContext context, ExpenseCategory c) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final newLimit = await showDialog<double>(
      context: context,
      builder: (_) =>
          BudgetEditDialog(category: c, initialLimit: state.budgetFor(c)),
    );
    if (newLimit == null) return;
    state.setBudget(c, newLimit);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content:
            Text('${c.label} budget set to ${formatCurrency(newLimit)}'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final textScale =
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.5);
    final overCount = ExpenseCategory.values
        .where((c) => state.totalForMonth(now, category: c) > state.budgetFor(c))
        .length;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Insets.md, Insets.md, Insets.md, Insets.sm),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Monthly budgets · ${formatMonthYear(now)}',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  overCount == 0
                      ? 'All categories are within budget. Tap a card to '
                          'adjust its limit.'
                      : '$overCount ${overCount == 1 ? 'category is' : 'categories are'} '
                          'over budget. Tap a card to adjust its limit.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, 96),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisSpacing: Insets.sm,
              crossAxisSpacing: Insets.sm,
              mainAxisExtent: 184 * textScale,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final c = ExpenseCategory.values[i];
                return BudgetCard(
                  category: c,
                  spent: state.totalForMonth(now, category: c),
                  limit: state.budgetFor(c),
                  onTap: () => _editBudget(context, c),
                );
              },
              childCount: ExpenseCategory.values.length,
            ),
          ),
        ),
      ],
    );
  }
}

/// One category budget. Status is shown with text ("$12 left" /
/// "Over by $5") as well as colour, and announced as a single sentence.
class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
    required this.onTap,
  });

  final ExpenseCategory category;
  final double spent;
  final double limit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final over = spent > limit;
    final ratio = limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 1.0);
    final percent = limit <= 0 ? 0 : (spent / limit * 100).round();
    final status = over
        ? 'Over by ${formatCurrency(spent - limit)}'
        : '${formatCurrency(limit - spent)} left';

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${category.label} budget. Spent ${formatCurrency(spent)} of '
          '${formatCurrency(limit)}. $status.',
      hint: 'Edit monthly limit',
      onTap: onTap,
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: over ? scheme.errorContainer : scheme.surfaceContainerHighest,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoryAvatar(category: category, radius: 18),
                    const Spacer(),
                    Text(
                      '$percent%',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.sm),
                Text(
                  category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  '${formatCurrency(spent)} of ${formatCurrency(limit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: over ? scheme.error : category.color(theme.brightness),
                    backgroundColor: scheme.surface,
                  ),
                ),
                const SizedBox(height: Insets.sm),
                Row(
                  children: [
                    if (over) ...[
                      Icon(Icons.warning_amber_rounded,
                          size: 16, color: scheme.onErrorContainer),
                      const SizedBox(width: Insets.xs),
                    ],
                    Expanded(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: over
                              ? scheme.onErrorContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog with a validated numeric field for a category's monthly limit.
class BudgetEditDialog extends StatefulWidget {
  const BudgetEditDialog({
    super.key,
    required this.category,
    required this.initialLimit,
  });

  final ExpenseCategory category;
  final double initialLimit;

  @override
  State<BudgetEditDialog> createState() => _BudgetEditDialogState();
}

class _BudgetEditDialogState extends State<BudgetEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller =
      TextEditingController(text: widget.initialLimit.toStringAsFixed(0));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, double.parse(_controller.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.category.label} budget'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: const InputDecoration(
            labelText: 'Monthly limit (AUD)',
            prefixText: '\$ ',
          ),
          validator: Validators.budget,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
