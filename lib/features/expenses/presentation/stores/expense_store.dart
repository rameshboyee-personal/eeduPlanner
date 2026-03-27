import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:eedu_planner/features/expenses/domain/expense.dart';
import 'package:eedu_planner/data/datasources/google_sheets_service.dart';
import 'package:eedu_planner/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:eedu_planner/features/expenses/data/models/expense_model.dart';
import 'package:eedu_planner/core/error_mapper.dart';
import 'package:eedu_planner/core/notification_service.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

class ExpenseStore extends ChangeNotifier {
  final GoogleSheetsService _service = GoogleSheetsService();
  late final ExpenseRepositoryImpl repository;

  List<Expense> expenses = [];
  bool loading = false;
  String? error;

  int _page = 1;
  final int pageSize = 30;
  bool hasMore = true;
  String? query;
  String? filterCategory;
  DateTime? filterFrom;
  DateTime? filterTo;

  Timer? _debounce;

  ExpenseStore() {
    repository = ExpenseRepositoryImpl(service: _service);
  }

  Future<void> loadExpenses({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      hasMore = true;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await repository.getExpenses(page: _page, pageSize: pageSize, query: query, category: filterCategory, from: filterFrom, to: filterTo);
      if (_page == 1)
        expenses = res;
      else
        expenses.addAll(res);
      hasMore = res.length >= pageSize;
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (loading || !hasMore) return;
    _page += 1;
    await loadExpenses();
  }

  void setQuery(String? q) {
    query = q?.trim().isEmpty ?? true ? null : q?.trim();
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 400), () {
      _page = 1;
      loadExpenses(refresh: true);
    });
  }

  void setCategoryFilter(String? c) {
    filterCategory = c;
    _page = 1;
    loadExpenses(refresh: true);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    filterFrom = from;
    filterTo = to;
    _page = 1;
    loadExpenses(refresh: true);
  }

  Future<void> createExpense(ExpenseModel model) async {
    loading = true;
    notifyListeners();
    try {
      final created = await repository.createExpense(model);
      expenses.insert(0, created);
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskSaved ?? 'Expense saved' : 'Expense saved';
      NotificationService.showSuccess(msg);
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateExpense(ExpenseModel model) async {
    loading = true;
    notifyListeners();
    try {
      final updated = await repository.updateExpense(model);
      final idx = expenses.indexWhere((t) => t.id == updated.id);
      if (idx >= 0) expenses[idx] = updated;
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskUpdated ?? 'Expense updated' : 'Expense updated';
      NotificationService.showSuccess(msg);
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteExpense(String id) async {
    loading = true;
    notifyListeners();
    try {
      await repository.deleteExpense(id);
      expenses.removeWhere((t) => t.id == id);
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskDeleted ?? 'Expense deleted' : 'Expense deleted';
      NotificationService.showSuccess(msg);
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
