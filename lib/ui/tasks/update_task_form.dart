import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/status_cubit.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/cubit/task_state.dart';
import 'package:to_do/cubit/task_update_cubit.dart';
import 'package:to_do/models/task.dart';

class UpdateTaskForm extends StatefulWidget {
  final Task task;
  const UpdateTaskForm({super.key, required this.task});

  @override
  State<UpdateTaskForm> createState() => _UpdateTaskFormState();
}

class _UpdateTaskFormState extends State<UpdateTaskForm> {
  late TextEditingController _titleController;
  late TextEditingController _codeController;
  late TextEditingController _descriptionController;

  int? _selectedStatusId;
  List<String> _errors = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _codeController = TextEditingController(text: widget.task.code);
    _descriptionController =
        TextEditingController(text: widget.task.description);
    _selectedStatusId = widget.task.status.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFormValid = _titleController.text.trim().isNotEmpty &&
        _codeController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _selectedStatusId != null;

    return BlocListener<UpdateTaskCubit, UpdateTaskState>(
      listener: (context, state) {
        if (state is UpdateTaskSuccess) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(
                    'Se actualizó la tarea "${state.task.title}" correctamente'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                duration: const Duration(seconds: 5),
              ),
            );

          setState(() => _errors = []);
          context.read<TaskCubit>().updateSearch('');
          Navigator.pop(context);
        }

        if (state is UpdateTaskError) {
          setState(() => _errors = state.messages);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _titleController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Título *'),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Código de referencia *',
              border: OutlineInputBorder(),
            ),
            child: Text(
              _codeController.text,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          const SizedBox(height: 16),
          BlocBuilder<StatusCubit, StatusState>(
            builder: (context, state) {
              if (state is StatusLoaded) {
                return DropdownButtonFormField<int>(
                  initialValue: _selectedStatusId,
                  items: state.statuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status.id,
                          child: Text(status.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatusId = value);
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Estado *'),
                );
              }

              if (state is StatusLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is StatusError) {
                return Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                );
              }

              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            onChanged: (_) => setState(() {}),
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Descripción *'),
          ),
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: 25),
            const Text(
              'Se encontraron los siguientes errores',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _errors
                  .map(
                    (error) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $error',
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const Spacer(),
          BlocBuilder<UpdateTaskCubit, UpdateTaskState>(
            builder: (context, state) {
              final isLoading = state is UpdateTaskLoading;

              return ElevatedButton(
                onPressed: (!isFormValid || isLoading)
                    ? null
                    : () {
                        context.read<UpdateTaskCubit>().updateTask(
                              taskId: widget.task.id,
                              newTitle: _titleController.text.trim(),
                              newDescription:
                                  _descriptionController.text.trim(),
                              newStatusId: _selectedStatusId!,
                            );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFormValid ? Colors.blue : Colors.grey,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Actualizar tarea',
                        style: TextStyle(
                          color: isFormValid ? Colors.white : Colors.grey,
                          fontSize: 13,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}
