import 'package:flutter/material.dart';

import 'screens/expense_detail_screen.dart';
import 'screens/expense_form_screen.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';

/// Central list of named routes used with Flutter's [Navigator].
///
/// [MaterialPageRoute] automatically uses the platform-appropriate transition:
/// a zoom transition on Android and the iOS slide (with swipe-back gesture)
/// on iOS, as configured in `AppTheme.pageTransitionsTheme`.
abstract final class AppRoutes {
  static const welcome = '/';
  static const home = '/home';

  /// Argument: optional expense id (String). `null` = create a new expense.
  static const expenseForm = '/expense/form';

  /// Argument: expense id (String).
  static const expenseDetail = '/expense/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeShell(),
        );
      case expenseForm:
        return MaterialPageRoute(
          settings: settings,
          // Full-screen dialog: shows a close (X) button and slides up,
          // signalling a self-contained task on both platforms.
          fullscreenDialog: true,
          builder: (_) =>
              ExpenseFormScreen(expenseId: settings.arguments as String?),
        );
      case expenseDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              ExpenseDetailScreen(expenseId: settings.arguments! as String),
        );
      case welcome:
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WelcomeScreen(),
        );
    }
  }
}
