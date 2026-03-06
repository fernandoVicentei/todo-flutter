import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/status_cubit.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/ui/tasks/create_task_view.dart';
import 'package:to_do/ui/tasks/task_grid.dart';
import 'package:to_do/widgets/error_state_widget.dart';
import 'package:to_do/widgets/state_segmented_button.dart';
import 'package:to_do/widgets/task_search_widget.dart';

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  bool _tasksLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TO-DO 2026',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            letterSpacing: 2,
          ),
        ),
        
      ),
      body: BlocBuilder<StatusCubit, StatusState>(
        builder: (context, statusState) {
          if (statusState is StatusLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (statusState is StatusError) {
            return ErrorStateWidget(
              message: statusState.message,
              onRetry: () => context.read<StatusCubit>().loadStatuses(),
            );
          }

          if (statusState is StatusLoaded) {
            if (!_tasksLoaded) {
              context
                  .read<TaskCubit>()
                  .loadInitial(statusState.selectedStatus!.id);
              _tasksLoaded = true;
            }

            return Column(
              children: const [
                Padding(
                  padding: EdgeInsets.all(8),
                  child: TaskSearchFilter(),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: StatusButtonsWidget(),
                ),
                Expanded(child: TaskGrid()),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateTaskView(),
              fullscreenDialog: true,
            ),
          );
        },
        backgroundColor: Colors.green,
        tooltip: 'Agregar tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}
