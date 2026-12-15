import '../models/expense_category.dart';
import 'formatters.dart';

/// Form validators. Each returns `null` when valid, or a short, specific,
/// human-friendly message explaining how to fix the problem (WCAG 3.3.1/3.3.3).
///
/// The same rules would be re-applied on the server; client-side validation
/// is for usability, not security.
abstract final class Validators {
  static const maxTitleLength = 40;
  static const maxNoteLength = 120;
  static const maxAmount = 100000.0;
  static const maxBudget = 1000000.0;

  /// 13-19 digits, optionally separated by spaces or dashes (card-number-like).
  static final _cardNumberPattern = RegExp(r'(?:\d[ -]?){12,18}\d');

  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a short description';
    if (text.length < 2) return 'Description must be at least 2 characters';
    if (text.length > maxTitleLength) {
      return 'Keep the description under $maxTitleLength characters';
    }
    return null;
  }

  static String? amount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter an amount';
    final number = double.tryParse(text);
    if (number == null) return 'Enter a valid amount, for example 12.50';
    if (number <= 0) return 'Amount must be more than \$0.00';
    if (number > maxAmount) {
      return 'Amount looks too large (max ${formatCurrency(maxAmount)})';
    }
    return null;
  }

  static String? category(ExpenseCategory? value) =>
      value == null ? 'Choose a category' : null;

  static String? expenseDate(DateTime? value, {DateTime? now}) {
    if (value == null) return 'Choose a date';
    final today = dateOnly(now ?? DateTime.now());
    if (dateOnly(value).isAfter(today)) return "Date can't be in the future";
    return null;
  }

  /// Notes are optional, but we block card-number-like text to protect users
  /// from accidentally storing sensitive financial data.
  static String? note(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > maxNoteLength) {
      return 'Keep notes under $maxNoteLength characters';
    }
    if (_cardNumberPattern.hasMatch(text)) {
      return 'This looks like a card number. Please remove it for your privacy';
    }
    return null;
  }

  static String? budget(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a monthly limit';
    final number = double.tryParse(text);
    if (number == null) return 'Enter a valid amount, for example 250';
    if (number <= 0) return 'Limit must be more than \$0';
    if (number > maxBudget) return 'Limit looks too large';
    return null;
  }
}
