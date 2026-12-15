import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ledger/models/expense.dart';
import 'package:pocket_ledger/models/expense_category.dart';
import 'package:pocket_ledger/utils/formatters.dart';
import 'package:pocket_ledger/utils/validators.dart';

void main() {
  group('Validators.amount', () {
    test('rejects empty, zero, negative and huge values', () {
      expect(Validators.amount(''), isNotNull);
      expect(Validators.amount('0'), isNotNull);
      expect(Validators.amount('-5'), isNotNull);
      expect(Validators.amount('100000.01'), isNotNull);
      expect(Validators.amount('abc'), isNotNull);
    });

    test('accepts a normal amount', () {
      expect(Validators.amount('12.50'), isNull);
    });
  });

  group('Validators.title', () {
    test('requires 2-40 characters', () {
      expect(Validators.title('  '), isNotNull);
      expect(Validators.title('a'), isNotNull);
      expect(Validators.title('x' * 41), isNotNull);
      expect(Validators.title('Lunch'), isNull);
    });
  });

  group('Validators.note', () {
    test('blocks card-number-like text', () {
      expect(Validators.note('paid with 4111 1111 1111 1111'), isNotNull);
      expect(Validators.note('Shared with flatmates'), isNull);
      expect(Validators.note(null), isNull);
    });
  });

  test('Validators.expenseDate rejects future dates', () {
    final now = DateTime(2026, 12, 15);
    expect(Validators.expenseDate(DateTime(2026, 12, 16), now: now), isNotNull);
    expect(Validators.expenseDate(DateTime(2026, 12, 15), now: now), isNull);
  });

  test('formatCurrency adds separators and two decimals', () {
    expect(formatCurrency(1234.5), '\$1,234.50');
    expect(formatCurrency(0), '\$0.00');
    expect(formatCurrency(1000000), '\$1,000,000.00');
  });

  test('Expense JSON round-trip (API readiness)', () {
    final e = Expense(
      id: 'x1',
      title: 'Lunch',
      amount: 16.9,
      category: ExpenseCategory.food,
      date: DateTime(2026, 12, 1),
      paymentMethod: PaymentMethod.cash,
      note: 'Demo',
    );
    final copy = Expense.fromJson(e.toJson());
    expect(copy.id, e.id);
    expect(copy.amount, e.amount);
    expect(copy.category, e.category);
    expect(copy.paymentMethod, e.paymentMethod);
    expect(copy.note, e.note);
  });
}
