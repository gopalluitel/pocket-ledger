import '../models/expense.dart';
import '../models/expense_category.dart';

/// Data-access contract used by the UI.
///
/// The screens only talk to this interface, never to a concrete data source.
/// For the prototype, [InMemoryExpenseRepository] holds fictional data.
/// In a full application this could be implemented by, for example:
///
/// * `LocalExpenseRepository` - encrypted on-device storage (e.g. SQLite with
///   SQLCipher), with keys held in Keychain (iOS) / Keystore (Android).
/// * `ApiExpenseRepository` - a RESTful client over HTTPS only:
///     GET    /v1/expenses            -> fetchExpenses()
///     PUT    /v1/expenses/{id}       -> saveExpense()
///     DELETE /v1/expenses/{id}       -> deleteExpense()
///     DELETE /v1/me/data             -> deleteAll()
///   authenticated with short-lived OAuth 2.0 bearer tokens.
///
/// All methods are asynchronous so that swapping in a network/database
/// implementation requires no changes to the UI layer.
abstract interface class ExpenseRepository {
  Future<List<Expense>> fetchExpenses();
  Future<void> saveExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<void> deleteAll();
}

/// Prototype implementation backed by a map in memory. Data resets on restart.
class InMemoryExpenseRepository implements ExpenseRepository {
  InMemoryExpenseRepository({List<Expense>? seed})
      : _store = {for (final e in seed ?? SampleData.expenses()) e.id: e};

  final Map<String, Expense> _store;

  @override
  Future<List<Expense>> fetchExpenses() async => _store.values.toList();

  @override
  Future<void> saveExpense(Expense expense) async {
    _store[expense.id] = expense;
  }

  @override
  Future<void> deleteExpense(String id) async {
    _store.remove(id);
  }

  @override
  Future<void> deleteAll() async {
    _store.clear();
  }
}

/// Clearly fictional demo data: generic merchants, no names, no account or
/// card numbers. Dates are relative to "today" so the dashboard always has
/// current-month data during a demo.
abstract final class SampleData {
  static List<Expense> expenses({DateTime? now}) {
    final today = now ?? DateTime.now();
    DateTime daysAgo(int d) =>
        DateTime(today.year, today.month, today.day - d, 12);

    Expense e(int i, String title, double amount, ExpenseCategory c, int ago,
            [PaymentMethod m = PaymentMethod.card, String? note]) =>
        Expense(
          id: 'demo_$i',
          title: title,
          amount: amount,
          category: c,
          date: daysAgo(ago),
          paymentMethod: m,
          note: note,
        );

    return [
      e(1, 'Weekly groceries', 86.40, ExpenseCategory.food, 0),
      e(2, 'Train fare', 4.80, ExpenseCategory.transport, 0),
      e(3, 'Electricity bill', 142.75, ExpenseCategory.bills, 1,
          PaymentMethod.transfer, 'Quarterly bill (demo)'),
      e(4, 'Coffee with team', 12.50, ExpenseCategory.food, 2,
          PaymentMethod.cash),
      e(5, 'Cinema tickets', 38.00, ExpenseCategory.entertainment, 3),
      e(6, 'Pharmacy', 24.95, ExpenseCategory.health, 4),
      e(7, 'Running shoes', 129.00, ExpenseCategory.shopping, 5),
      e(8, 'Mobile phone plan', 45.00, ExpenseCategory.bills, 6,
          PaymentMethod.transfer),
      e(9, 'Bus card top-up', 20.00, ExpenseCategory.transport, 7),
      e(10, 'Lunch', 16.90, ExpenseCategory.food, 8, PaymentMethod.cash),
      e(11, 'Streaming subscription', 15.99,
          ExpenseCategory.entertainment, 10),
      e(12, 'Birthday gift', 55.00, ExpenseCategory.shopping, 12),
      e(13, 'Dinner out', 74.30, ExpenseCategory.food, 14),
      e(14, 'Fuel', 68.20, ExpenseCategory.transport, 18),
      e(15, 'Internet bill', 79.00, ExpenseCategory.bills, 22,
          PaymentMethod.transfer),
      e(16, 'Gym membership', 49.00, ExpenseCategory.health, 25),
      e(17, 'Textbooks', 32.50, ExpenseCategory.other, 30),
    ];
  }
}
