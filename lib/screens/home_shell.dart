import 'package:flutter/material.dart';

import '../routes.dart';
import '../theme/app_theme.dart';
import 'budgets_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

/// Top-level navigation shell with four destinations.
///
/// Responsive navigation (Material 3 guidance):
/// * compact  (< 600 dp)  -> bottom [NavigationBar] + extended FAB
/// * medium   (600-1199)  -> [NavigationRail] with labels
/// * large    (>= 1200)   -> extended [NavigationRail]
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _HomeShellState extends State<HomeShell> {
  static const _destinations = [
    _Destination('Overview', Icons.dashboard_outlined, Icons.dashboard),
    _Destination(
        'Transactions', Icons.receipt_long_outlined, Icons.receipt_long),
    _Destination('Budgets', Icons.savings_outlined, Icons.savings),
    _Destination('Settings', Icons.settings_outlined, Icons.settings),
  ];

  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  void _addExpense() => Navigator.of(context).pushNamed(AppRoutes.expenseForm);

  @override
  Widget build(BuildContext context) {
    // IndexedStack keeps each tab's state (scroll position, search text)
    // when switching tabs.
    final pages = IndexedStack(
      index: _index,
      children: [
        DashboardScreen(onSeeAll: () => _select(1)),
        const TransactionsScreen(),
        const BudgetsScreen(),
        const SettingsScreen(),
      ],
    );
    final showFab = _index != 3;
    final title = Text(_destinations[_index].label);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width < Breakpoints.medium) {
          return Scaffold(
            appBar: AppBar(title: title),
            body: pages,
            floatingActionButton: showFab
                ? FloatingActionButton.extended(
                    onPressed: _addExpense,
                    tooltip: 'Add a new expense',
                    icon: const Icon(Icons.add),
                    label: const Text('Add expense'),
                  )
                : null,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          );
        }

        final extended = width >= Breakpoints.large;
        return Scaffold(
          appBar: AppBar(title: title),
          body: SafeArea(
            child: Row(
              children: [
                _ScrollableRail(
                  rail: NavigationRail(
                    extended: extended,
                    selectedIndex: _index,
                    onDestinationSelected: _select,
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
                      child: extended
                          ? FloatingActionButton.extended(
                              elevation: 0,
                              onPressed: _addExpense,
                              tooltip: 'Add a new expense',
                              icon: const Icon(Icons.add),
                              label: const Text('Add expense'),
                            )
                          : FloatingActionButton(
                              elevation: 0,
                              onPressed: _addExpense,
                              tooltip: 'Add a new expense',
                              child: const Icon(Icons.add),
                            ),
                    ),
                    destinations: [
                      for (final d in _destinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: pages),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Lets the navigation rail scroll when the screen is too short to fit it,
/// e.g. a phone in landscape (about 400 dp tall). On taller screens it fills
/// the height exactly as a normal rail would.
class _ScrollableRail extends StatelessWidget {
  const _ScrollableRail({required this.rail});

  final NavigationRail rail;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: rail),
        ),
      ),
    );
  }
}
