import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Hero card on the dashboard: month-to-date spending against total budget.
///
/// The visual parts (number, bar, caption) are replaced by one concise
/// sentence for screen readers so the information is read in a single pass.
class SpendingSummaryCard extends StatelessWidget {
  const SpendingSummaryCard({
    super.key,
    required this.spent,
    required this.budget,
    required this.monthLabel,
  });

  final double spent;
  final double budget;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final over = spent > budget;
    final remaining = budget - spent;
    final ratio = budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0);
    final status = over
        ? 'Over budget by ${formatCurrency(-remaining)}'
        : '${formatCurrency(remaining)} left';

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Spent ${formatCurrency(spent)} in $monthLabel, '
          'out of a ${formatCurrency(budget)} budget. $status.',
      child: Card(
        elevation: 0,
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spent in $monthLabel',
                style: text.titleSmall
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: Insets.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatCurrency(spent),
                  style: text.displaySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: Insets.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 10,
                  color: over ? scheme.error : scheme.primary,
                  backgroundColor: scheme.onPrimaryContainer.withAlpha(40),
                ),
              ),
              const SizedBox(height: Insets.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Budget ${formatCurrency(budget)}',
                      style: text.bodyMedium
                          ?.copyWith(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      status,
                      textAlign: TextAlign.end,
                      style: text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: over ? scheme.error : scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small metric card (icon + label + value).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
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
    return MergeSemantics(
      child: Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(Insets.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: Insets.sm),
              Text(
                label,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Text(
                value,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
