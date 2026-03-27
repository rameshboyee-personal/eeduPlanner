import 'package:eedu_planner/features/expenses/domain/expense.dart';
import 'package:eedu_planner/features/expenses/data/models/expense_model.dart';
import 'package:eedu_planner/data/datasources/google_sheets_service.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses({int page = 1, int pageSize = 50});
  Future<Expense> createExpense(ExpenseModel expense);
  Future<Expense> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(String id);
}

class ExpenseRepositoryImpl implements ExpenseRepository {
  final GoogleSheetsService service;

  ExpenseRepositoryImpl({required this.service});

  @override
  Future<List<Expense>> getExpenses({int page = 1, int pageSize = 50, String? query, String? category, DateTime? from, DateTime? to}) async {
    final list = await service.fetchExpenses(page: page, pageSize: pageSize, query: query, category: category, from: from, to: to);
    return list.map((e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<Expense> createExpense(ExpenseModel expense) async {
    final res = await service.createExpense(expense.toJson());
    return ExpenseModel.fromJson(Map<String, dynamic>.from(res['data'] ?? res));
  }

  @override
  Future<Expense> updateExpense(ExpenseModel expense) async {
    final res = await service.updateExpense(expense.id, expense.toJson());
    return ExpenseModel.fromJson(Map<String, dynamic>.from(res['data'] ?? res));
  }

  @override
  Future<void> deleteExpense(String id) async {
    await service.deleteExpense(id);
  }
}
