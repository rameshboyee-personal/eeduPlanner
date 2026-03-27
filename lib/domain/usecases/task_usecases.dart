import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/features/tasks/data/repositories/task_repository_impl.dart';

class GetTasks {
  final TaskRepository repository;
  GetTasks(this.repository);

  Future<List<Task>> call({int page = 1, int pageSize = 50}) async {
    return repository.getTasks(page: page, pageSize: pageSize);
  }
}

class CreateTask {
  final TaskRepository repository;
  CreateTask(this.repository);

  Future<Task> call(Task task) async => repository.createTask(task as dynamic);
}

class UpdateTask {
  final TaskRepository repository;
  UpdateTask(this.repository);

  Future<Task> call(Task task) async => repository.updateTask(task as dynamic);
}

class DeleteTask {
  final TaskRepository repository;
  DeleteTask(this.repository);

  Future<void> call(String id) async => repository.deleteTask(id);
}
