class Expense {
  final String id;
  final double amount;
  final String currency;
  final String categoryId;
  final String? notes;
  final DateTime date;
  final String? receiptUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Expense({
    required this.id,
    required this.amount,
    required this.currency,
    required this.categoryId,
    this.notes,
    required this.date,
    this.receiptUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  Expense copyWith({
    String? id,
    double? amount,
    String? currency,
    String? categoryId,
    String? notes,
    DateTime? date,
    String? receiptUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Category {
  final String id;
  final String name;
  final String? color;

  Category({required this.id, required this.name, this.color});

  Category copyWith({String? id, String? name, String? color}) {
    return Category(id: id ?? this.id, name: name ?? this.name, color: color ?? this.color);
  }
}

class RecurringExpense {
  final String id;
  final double amount;
  final String currency;
  final String frequency;
  final DateTime nextDue;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  RecurringExpense({
    required this.id,
    required this.amount,
    required this.currency,
    required this.frequency,
    required this.nextDue,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });
}
