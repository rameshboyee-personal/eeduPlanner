import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/features/tasks/presentation/stores/task_store.dart';
import 'package:eedu_planner/localization/app_localizations.dart';
import '../../../../../presentation/widgets/route_transitions.dart';
import 'task_form_screen.dart';

import 'package:eedu_planner/features/tasks/data/models/task_model.dart';

class TaskViewScreen extends StatelessWidget {
  final Task task;
  TaskViewScreen({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final store = Provider.of<TaskStore>(context, listen: false);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.tasksTitle)),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Hero(tag: 'task-title-${task.id}', child: Material(type: MaterialType.transparency, child: Text(task.title, style: Theme.of(context).textTheme.titleLarge))),
          SizedBox(height: 8),
          Text('${loc.statusLabel}: ${task.status.toString().split('.').last}'),
          SizedBox(height: 8),
          Text('${loc.deadlineLabel}: ${task.deadline?.toLocal().toString() ?? '-'}'),
          SizedBox(height: 12),
          Text(task.description),
          Spacer(),
          Row(children: [
            ElevatedButton(onPressed: () => Navigator.of(context).push(fadeRoute(TaskFormScreen(task: TaskModel(id: task.id, title: task.title, description: task.description, status: task.status, deadline: task.deadline, createdAt: DateTime.now(), updatedAt: DateTime.now())))), child: Text(loc.edit)),
            SizedBox(width: 8),
            ElevatedButton(onPressed: () async {
              await store.deleteTask(task.id);
              Navigator.pop(context);
            }, child: Text(loc.delete))
          ])
        ]),
      ),
    );
  }
}
