import 'package:eedu_planner/features/expenses/domain/expense.dart';

class ExpenseModel extends Expense {
  ExpenseModel({
    required String id,
    required double amount,
    required String currency,
    required String categoryId,
    String? notes,
    required DateTime date,
    String? receiptUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
          id: id,
          amount: amount,
          currency: currency,
          categoryId: categoryId,
          notes: notes,
          date: date,
          receiptUrl: receiptUrl,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    DateTime parseOrNow(dynamic v) {
      if (v == null) return DateTime.now();
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    double parseAmount(dynamic v) {
      if (v == null) return 0.0;
      try {
        return double.parse(v.toString());
      } catch (_) {
        return 0.0;
      }
    }

    return ExpenseModel(
      id: json['id']?.toString() ?? '',
      amount: parseAmount(json['amount']),
      currency: json['currency']?.toString() ?? 'USD',
      categoryId: json['categoryId']?.toString() ?? '',
      notes: json['notes']?.toString(),
      date: parseOrNow(json['date']),
      receiptUrl: json['receiptUrl']?.toString(),
      createdAt: parseOrNow(json['createdAt']),
      updatedAt: parseOrNow(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount.toString(),
      'currency': currency,
      'categoryId': categoryId,
      'notes': notes,
      'date': date.toIso8601String(),
      'receiptUrl': receiptUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
