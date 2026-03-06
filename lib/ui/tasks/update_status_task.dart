import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/status_cubit.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/cubit/task_state.dart';
import 'package:to_do/cubit/task_status_update.dart';
import 'package:to_do/models/task.dart';
import 'package:to_do/models/status_task.dart';

class UpdateStatusPopup extends StatefulWidget {
  final Task task;

  const UpdateStatusPopup({super.key, required this.task});

  @override
  State<UpdateStatusPopup> createState() => _UpdateStatusPopupState();
}

class _UpdateStatusPopupState extends State<UpdateStatusPopup> {
  StatusTask? selectedStatus;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.task.status;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateTaskStatusCubit, UpdateTaskStatusState>(
      listener: (context, state) {
        if (state is UpdateTaskStatusSuccess) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Estado de la tarea actualizado correctamente.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green,
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            ),
          );
          context.read<TaskCubit>().updateSearch('');
        } else if (state is UpdateTaskStatusError) {
          setState(() {
            errorMessage = state.message;
          });
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: Colors.white,
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.95,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Actualizar estado de la tarea',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tarea: ${widget.task.title}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Estado actual: ${widget.task.status.name}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                BlocBuilder<StatusCubit, StatusState>(
                  builder: (context, state) {
                    if (state is StatusLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is StatusError) {
                      return Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      );
                    }
                    if (state is StatusLoaded) {
                      final options = state.statuses
                          .where((status) => status.id != widget.task.status.id)
                          .toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<StatusTask>(
                            initialValue:
                                selectedStatus?.id == widget.task.status.id
                                    ? null
                                    : selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Seleccionar nuevo estado',
                              border: OutlineInputBorder(),
                            ),
                            items: options
                                .map(
                                  (status) => DropdownMenuItem<StatusTask>(
                                    value: status,
                                    child: Text(status.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() {
                              selectedStatus = value;
                              errorMessage = null;
                            }),
                          ),
                          if (errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    BlocBuilder<UpdateTaskStatusCubit, UpdateTaskStatusState>(
                      builder: (context, state) {
                        final isLoading = state is UpdateTaskStatusLoading;
                        return ElevatedButton(
                          onPressed: (selectedStatus == null ||
                                  widget.task.status.name.toLowerCase() ==
                                      'finalizado' ||
                                  isLoading)
                              ? null
                              : () {
                                  if (selectedStatus!.id ==
                                      widget.task.status.id) {
                                    setState(() {
                                      errorMessage =
                                          'Por favor, selecciona un estado diferente al actual.';
                                    });
                                    return;
                                  }
                                  context
                                      .read<UpdateTaskStatusCubit>()
                                      .updateStatus(
                                        taskId: widget.task.id,
                                        newStatusId:
                                            selectedStatus!.id.toString(),
                                      );
                                },
                          child: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Actualizar'),
                        );
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
