import 'package:flutter/material.dart';

import 'app.dart';
import 'data/expense_repository.dart';
import 'state/app_state.dart';

/// Entry point.
///
/// The repository is injected here so the in-memory prototype store can later
/// be swapped for a secure local database or a REST API client without
/// touching any screen code.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final state = AppState(repository: InMemoryExpenseRepository());
  await state.load();

  runApp(ExpenseApp(state: state));
}
