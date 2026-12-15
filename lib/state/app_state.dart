import 'dart:collection';

import 'package:flutter/material.dart';

import '../data/expense_repository.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

/// Application state (expenses, budgets and preferences).
///
/// Uses Flutter's built-in [ChangeNotifier] so no third-party state
/// management package is needed. Writes are applied optimistically to the UI
/// and then persisted through the injected [ExpenseRepository].
class AppState extends ChangeNotifier {
  AppState({required ExpenseRepository repository}) : _repository = repository;

  final ExpenseRepository _repository;
  final List<Expense> _expenses = [];

  bool _isLoading = false;
  ThemeMode _themeMode = ThemeMode.system;
  bool _remindersEnabled = true;

  /// Privacy by default: optional analytics are OFF until the user opts in.
  bool _analyticsConsent = false;

  /// Fictional demo profile - never real personal data.
  final String displayName = 'Alex Demo';

  final Map<ExpenseCategory, double> _budgets = {
    ExpenseCategory.food: 600,
    ExpenseCategory.transport: 200,
    ExpenseCategory.shopping: 300,
    ExpenseCategory.bills: 400,
    ExpenseCategory.entertainment: 120,
    ExpenseCategory.health: 150,
    ExpenseCategory.other: 100,
  };

  // ---- Getters --------------------------------------------------------------

  /// All expenses, newest first.
  UnmodifiableListView<Expense> get expenses => UnmodifiableListView(_expenses);
  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  bool get remindersEnabled => _remindersEnabled;
  bool get analyticsConsent => _analyticsConsent;

  // ---- Expenses -------------------------------------------------------------

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final loaded = await _repository.fetchExpenses();
    _expenses
      ..clear()
      ..addAll(loaded);
    _sort();
    _isLoading = false;
    notifyListeners();
  }

  Expense? findById(String id) {
    for (final e in _expenses) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Creates or updates an expense.
  Future<void> upsertExpense(Expense expense) async {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index >= 0) {
      _expenses[index] = expense;
    } else {
      _expenses.add(expense);
    }
    _sort();
    notifyListeners();
    await _repository.saveExpense(expense);
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    await _repository.deleteExpense(id);
  }

  /// "Right to erasure": removes every stored expense.
  Future<void> deleteAllData() async {
    _expenses.clear();
    notifyListeners();
    await _repository.deleteAll();
  }

  /// Client-generated id. A real API might return a server-issued UUID.
  String generateId() => 'exp_${DateTime.now().microsecondsSinceEpoch}';

  // ---- Derived data for dashboard/budgets -----------------------------------

  List<Expense> expensesInMonth(DateTime month) => _expenses
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList();

  double totalForMonth(DateTime month, {ExpenseCategory? category}) =>
      expensesInMonth(month)
          .where((e) => category == null || e.category == category)
          .fold<double>(0, (sum, e) => sum + e.amount);

  /// Category totals for [month], sorted from highest to lowest.
  Map<ExpenseCategory, double> totalsByCategory(DateTime month) {
    final totals = <ExpenseCategory, double>{};
    for (final e in expensesInMonth(month)) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  // ---- Budgets --------------------------------------------------------------

  double budgetFor(ExpenseCategory category) => _budgets[category] ?? 0;

  double get totalBudget => _budgets.values.fold<double>(0, (a, b) => a + b);

  void setBudget(ExpenseCategory category, double limit) {
    _budgets[category] = limit;
    notifyListeners();
  }

  // ---- Preferences ----------------------------------------------------------

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setRemindersEnabled(bool value) {
    _remindersEnabled = value;
    notifyListeners();
  }

  void setAnalyticsConsent(bool value) {
    _analyticsConsent = value;
    notifyListeners();
  }

  void _sort() => _expenses.sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
}

/// Makes [AppState] available to the widget tree and rebuilds dependants
/// when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Read state AND subscribe to changes (use inside `build`).
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read state without subscribing (use inside callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
