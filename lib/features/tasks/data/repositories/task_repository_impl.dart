import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/features/tasks/data/models/task_model.dart';
import 'package:eedu_planner/data/datasources/google_sheets_service.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks({int page = 1, int pageSize = 50});
  Future<Task> createTask(TaskModel task);
  Future<Task> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class TaskRepositoryImpl implements TaskRepository {
  final GoogleSheetsService service;

  TaskRepositoryImpl({required this.service});

  @override
  Future<List<Task>> getTasks({int page = 1, int pageSize = 50, String? query, TaskStatus? status, DateTime? from, DateTime? to}) async {
    final list = await service.fetchTasks(page: page, pageSize: pageSize, query: query, status: status?.toString().split('.').last, from: from, to: to);
    return list.map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<Task> createTask(TaskModel task) async {
    final res = await service.createTask(task.toJson());
    return TaskModel.fromJson(Map<String, dynamic>.from(res['data'] ?? res));
  }

  @override
  Future<Task> updateTask(TaskModel task) async {
    final res = await service.updateTask(task.id, task.toJson());
    return TaskModel.fromJson(Map<String, dynamic>.from(res['data'] ?? res));
  }

  @override
  Future<void> deleteTask(String id) async {
    await service.deleteTask(id);
  }
}
