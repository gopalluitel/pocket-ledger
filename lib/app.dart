import 'package:flutter/material.dart';

import 'routes.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget: provides [AppState] to the tree and configures theming
/// (light/dark) and route-based navigation.
class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Pocket Ledger',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.themeMode,
          initialRoute: AppRoutes.welcome,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}
