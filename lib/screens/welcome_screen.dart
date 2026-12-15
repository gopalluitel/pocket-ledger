import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';

/// Screen 1 - Welcome / onboarding with explicit, informed consent.
///
/// The primary action stays disabled until the user ticks the consent box,
/// and the privacy notice is one tap away (privacy by design).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _agreed = false;

  void _start() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= Breakpoints.expanded;
            final hero = _Hero(centered: !wide);
            final actions = _ConsentAndActions(
              agreed: _agreed,
              onAgreedChanged: (v) => setState(() => _agreed = v),
              onStart: _start,
            );

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Insets.lg),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 960 : 480),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: hero),
                            const SizedBox(width: Insets.xl * 2),
                            Expanded(child: actions),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            hero,
                            const SizedBox(height: Insets.xl),
                            actions,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.centered});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 56,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: Insets.lg),
        Semantics(
          header: true,
          child: Text(
            'Pocket Ledger',
            textAlign: align,
            style: theme.textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: Insets.sm),
        Text(
          'Track everyday spending, stay on budget and keep your data private.',
          textAlign: align,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ConsentAndActions extends StatelessWidget {
  const _ConsentAndActions({
    required this.agreed,
    required this.onAgreedChanged,
    required this.onStart,
  });

  final bool agreed;
  final ValueChanged<bool> onAgreedChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Feature(
          icon: Icons.insights_outlined,
          title: 'See where your money goes',
          body: 'Clear category breakdowns for the current month.',
        ),
        const _Feature(
          icon: Icons.savings_outlined,
          title: 'Set monthly budgets',
          body: 'Get a heads-up before you overspend.',
        ),
        const _Feature(
          icon: Icons.lock_outline,
          title: 'Private by design',
          body: 'No bank logins or card numbers. You stay in control.',
        ),
        const SizedBox(height: Insets.md),
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerHighest,
          child: CheckboxListTile(
            value: agreed,
            onChanged: (v) => onAgreedChanged(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            title: const Text(
              'I understand this prototype uses fictional data and I agree '
              'to the privacy notice.',
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => showPrivacyNotice(context),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('Read the privacy notice'),
          ),
        ),
        const SizedBox(height: Insets.md),
        FilledButton(
          onPressed: agreed ? onStart : null,
          child: const Text('Get started'),
        ),
        const SizedBox(height: Insets.sm),
        // Explains WHY the button is disabled (not just a greyed-out button).
        AnimatedOpacity(
          opacity: agreed ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: Text(
            'Tick the box above to continue',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(icon, color: theme.colorScheme.primary, size: 28),
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
