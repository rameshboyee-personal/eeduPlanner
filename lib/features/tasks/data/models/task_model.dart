import 'package:eedu_planner/features/tasks/domain/task.dart';

class TaskModel extends Task {
  TaskModel({
    required String id,
    required String title,
    required String description,
    required TaskStatus status,
    DateTime? deadline,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
          id: id,
          title: title,
          description: description,
          status: status,
          deadline: deadline,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    TaskStatus status = TaskStatus.pending;
    final s = (json['status'] ?? 'pending').toString().toLowerCase();
    if (s == 'inprogress' || s == 'in_progress' || s == 'in progress') {
      status = TaskStatus.inProgress;
    } else if (s == 'completed' || s == 'done') {
      status = TaskStatus.completed;
    }

    DateTime parseOrNow(dynamic v) {
      if (v == null) return DateTime.now();
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return TaskModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: status,
      deadline: json['deadline'] != null ? DateTime.tryParse(json['deadline']) : null,
      createdAt: parseOrNow(json['createdAt']),
      updatedAt: parseOrNow(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    String statusToString(TaskStatus s) {
      switch (s) {
        case TaskStatus.inProgress:
          return 'inProgress';
        case TaskStatus.completed:
          return 'completed';
        default:
          return 'pending';
      }
    }

    return {
      'id': id,
      'title': title,
      'description': description,
      'status': statusToString(status),
      'deadline': deadline?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
