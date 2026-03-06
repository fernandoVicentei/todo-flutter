import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/constants/messages-view.constants.dart';
import 'package:to_do/constants/options-task.constants.dart';
import 'package:to_do/cubit/status_cubit.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/cubit/task_state.dart';
import 'package:to_do/cubit/task_status_update.dart';
import 'package:to_do/models/task.dart';
import 'package:to_do/services/task_service.dart';
import 'package:to_do/ui/tasks/update_status_task.dart';
import 'package:to_do/ui/tasks/update_task_view.dart';
import 'package:to_do/widgets/empty_task_widget.dart';
import 'package:to_do/widgets/error_state_widget.dart';
import 'package:to_do/shared/task_menu_action_extension.dart';

class TaskGrid extends StatelessWidget {
  const TaskGrid({super.key});

  String _getInitials(String text) {
    final words = text.trim().split(' ');
    if (words.length == 1) {
      return words.first.substring(0, 2).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  Color _getStatusColor(String name) {
    switch (name.toLowerCase()) {
      case 'creado':
        return Colors.blue;
      case 'en curso':
        return Colors.orange;
      case 'finalizado':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _handleMenuAction(
      TaskMenuAction action, Task task, BuildContext context) {
    bool isFinalized(Task task) =>
        task.status.name.toLowerCase() == 'finalizado';
    if (action == TaskMenuAction.edit ||
        action == TaskMenuAction.updateStatus) {
      if (isFinalized(task)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se puede actualizar una tarea finalizada'),
          ),
        );
        return;
      }
    }
    switch (action) {
      case TaskMenuAction.edit:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UpdateTaskView(task: task),
            fullscreenDialog: true,
          ),
        );
        break;
      case TaskMenuAction.updateStatus:
        showDialog(
          context: context,
          builder: (_) => BlocProvider(
            create: (context) => UpdateTaskStatusCubit(
              service: TaskService(),
            ),
            child: UpdateStatusPopup(task: task),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final crossAxisCount = width < 748
            ? 1
            : width < 1100
                ? 2
                : width < 1500
                    ? 3
                    : 4;

        return BlocBuilder<TaskCubit, TaskState>(
          builder: (context, state) {
            if (state is TaskLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is TaskError) {
              return ErrorStateWidget(
                message: state.message,
                onRetry: () {
                  final status = context.read<StatusCubit>().state;
                  if (status is StatusLoaded) {
                    context
                        .read<TaskCubit>()
                        .loadInitial(status.selectedStatus!.id);
                  }
                },
              );
            }

            if (state is TaskLoaded) {
              if (state.tasks.isEmpty) {
                return const EmptyStateWidget(
                  message: MessagesViewStatic.emptyTask,
                  icon: Icons.task_alt,
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 4,
                ),
                itemCount: state.tasks.length,
                itemBuilder: (_, index) {
                  final task = state.tasks[index];

                  return Card(
                    elevation: 1.5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: _getStatusColor(task.status.name),
                            child: Text(
                              _getInitials(task.title),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  task.code.toUpperCase(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: const Color.fromARGB(
                                            255, 58, 56, 56),
                                        letterSpacing: 0.6,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<TaskMenuAction>(
                            tooltip: 'Ver acciones',
                            icon: const Icon(Icons.more_vert, size: 20),
                            splashRadius: 18,
                            onSelected: (action) =>
                                _handleMenuAction(action, task, context),
                            itemBuilder: (context) => TaskMenuAction.values
                                .map(
                                  (action) => PopupMenuItem<TaskMenuAction>(
                                    value: action,
                                    child: Row(
                                      children: [
                                        Icon(
                                          action.icon,
                                          color: action.color,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          action.label,
                                          style: TextStyle(color: action.color),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}
