import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:eedu_planner/features/tasks/data/models/task_model.dart';
import 'package:eedu_planner/features/tasks/domain/task.dart';
import 'package:eedu_planner/features/tasks/presentation/stores/task_store.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskModel? task;
  TaskFormScreen({this.task});

  @override
  _TaskFormScreenState createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl = TextEditingController(text: widget.task?.description ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Provider.of<TaskStore>(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.task == null ? loc.newTask : loc.edit)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _titleCtrl, decoration: InputDecoration(labelText: loc.titleLabel), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            TextFormField(controller: _descCtrl, decoration: InputDecoration(labelText: loc.descriptionLabel)),
            SizedBox(height: 16),
            ElevatedButton(
              child: Text(loc.save),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final model = TaskModel(
                  id: widget.task?.id ?? '',
                  title: _titleCtrl.text,
                  description: _descCtrl.text,
                  status: widget.task?.status ?? TaskStatus.pending,
                  deadline: widget.task?.deadline,
                  createdAt: widget.task?.createdAt ?? DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                if (widget.task == null) await store.createTask(model); else await store.updateTask(model);
                Navigator.of(context).pop();
              },
            )
          ]),
        ),
      ),
    );
  }
}
