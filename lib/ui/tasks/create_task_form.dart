import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/cubit/task_state.dart';

class CreateTaskForm extends StatefulWidget {
  const CreateTaskForm({super.key});

  @override
  State<CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<CreateTaskForm> {
  final _titleController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<String> _errors = [];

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
        _descriptionController.text.trim().isNotEmpty;

    return BlocListener<TaskCubit, TaskState>(
      listener: (context, state) {
        if (state is TaskCreateSuccess) {
          final snackBar = SnackBar(
            content: Text(
              'Se creó la tarea "${state.title}" correctamente',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(
              top: 16,
              left: 16,
              right: 16,
            ),
            duration: const Duration(seconds: 5),
          );
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(snackBar);

          setState(() {
            _errors = [];
          });
          context.read<TaskCubit>().updateSearch('');

          Navigator.pop(context);
        }

        if (state is TaskCreateError) {
          setState(() {
            _errors = state.messages;
          });
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _titleController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Título *',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Código de referencia *',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            onChanged: (_) => setState(() {}),
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Descripción *',
            ),
          ),
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: 25),
            const Text(
              'Se encontraron los siguientes errores',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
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
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const Spacer(),
          BlocBuilder<TaskCubit, TaskState>(
            builder: (context, state) {
              final isLoading = state is TaskCreateLoading;

              return ElevatedButton(
                onPressed: (!isFormValid || isLoading)
                    ? null
                    : () {
                        setState(() {
                          _errors = [];
                        });

                        context.read<TaskCubit>().createTask(
                              title: _titleController.text.trim(),
                              description: _descriptionController.text.trim(),
                              code: _codeController.text.trim(),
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
                        'Registrar tarea',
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
