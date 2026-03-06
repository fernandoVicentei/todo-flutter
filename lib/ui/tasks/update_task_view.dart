import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/task_update_cubit.dart';
import 'package:to_do/models/task.dart';
import 'package:to_do/services/task_service.dart';
import 'package:to_do/ui/tasks/update_task_form.dart';

class UpdateTaskView extends StatelessWidget {
  final Task task;
  const UpdateTaskView({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => UpdateTaskCubit(service: TaskService()),
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Actualizar tarea'),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: UpdateTaskForm(task: task),
            ),
          ),
        ));
  }
}
