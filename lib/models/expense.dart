import 'package:flutter/material.dart';

import 'expense_category.dart';

/// How an expense was paid. Only the *type* is stored, never card numbers or
/// bank details (data minimisation).
enum PaymentMethod {
  card('Card', Icons.credit_card),
  cash('Cash', Icons.payments_outlined),
  transfer('Transfer', Icons.swap_horiz);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;

  static PaymentMethod fromName(String? name) => PaymentMethod.values
      .firstWhere((m) => m.name == name, orElse: () => PaymentMethod.card);
}

/// Immutable expense record.
///
/// [toJson]/[fromJson] define the exact payload a future REST API
/// (e.g. `POST /v1/expenses`) or local database would use, so the prototype's
/// screens are already "API ready".
@immutable
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.paymentMethod = PaymentMethod.card,
    this.note,
  });

  final String id;
  final String title;

  /// Stored as a double for the prototype. A production build would store
  /// integer cents (or a decimal type) to avoid floating-point rounding.
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final String? note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'currency': 'AUD',
        'category': category.name,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod.name,
        if (note != null) 'note': note,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: ExpenseCategory.fromName(json['category'] as String?),
        date: DateTime.parse(json['date'] as String),
        paymentMethod: PaymentMethod.fromName(json['paymentMethod'] as String?),
        note: json['note'] as String?,
      );
}
