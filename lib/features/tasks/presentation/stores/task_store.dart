import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/data/datasources/google_sheets_service.dart';
import 'package:eedu_planner/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:eedu_planner/features/tasks/data/models/task_model.dart';
import 'package:eedu_planner/core/error_mapper.dart';
import 'package:eedu_planner/core/notification_service.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

class TaskStore extends ChangeNotifier {
  final GoogleSheetsService _service = GoogleSheetsService();
  late final TaskRepositoryImpl repository;

  List<Task> tasks = [];
  bool loading = false;
  String? error;

  int _page = 1;
  final int pageSize = 30;
  bool hasMore = true;
  String? query;
  TaskStatus? filterStatus;
  DateTime? filterFrom;
  DateTime? filterTo;

  Timer? _debounce;

  TaskStore() {
    repository = TaskRepositoryImpl(service: _service);
  }

  Future<void> loadTasks({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      hasMore = true;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await repository.getTasks(page: _page, pageSize: pageSize, query: query, status: filterStatus, from: filterFrom, to: filterTo);
      if (_page == 1)
        tasks = res;
      else
        tasks.addAll(res);
      hasMore = res.length >= pageSize;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (loading || !hasMore) return;
    _page += 1;
    await loadTasks();
  }

  void setQuery(String? q) {
    query = q?.trim().isEmpty ?? true ? null : q?.trim();
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 400), () {
      _page = 1;
      loadTasks(refresh: true);
    });
  }

  void setStatusFilter(TaskStatus? s) {
    filterStatus = s;
    _page = 1;
    loadTasks(refresh: true);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    filterFrom = from;
    filterTo = to;
    _page = 1;
    loadTasks(refresh: true);
  }

  Future<void> createTask(TaskModel model) async {
    loading = true;
    notifyListeners();
    try {
      final created = await repository.createTask(model);
      tasks.insert(0, created);
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskSaved ?? 'Task saved successfully' : 'Task saved successfully';
      NotificationService.showSuccess(msg);
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateTask(TaskModel model) async {
    loading = true;
    notifyListeners();
    try {
      final updated = await repository.updateTask(model);
      final idx = tasks.indexWhere((t) => t.id == updated.id);
      if (idx >= 0) {
        tasks[idx] = updated;
      }
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskUpdated ?? 'Task updated successfully' : 'Task updated successfully';
      NotificationService.showSuccess(msg);
    } catch (e) {
      error = e.toString();
      ErrorMapper.notifyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    loading = true;
    notifyListeners();
    try {
      await repository.deleteTask(id);
      tasks.removeWhere((t) => t.id == id);
      final ctx = NotificationService.messengerKey.currentContext;
      final msg = ctx != null ? AppLocalizations.of(ctx)?.taskDeleted ?? 'Task deleted successfully' : 'Task deleted successfully';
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
