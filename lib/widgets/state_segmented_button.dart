import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/task_cubit.dart';
import 'package:to_do/models/status_task.dart';
import '../cubit/status_cubit.dart';

class StatusButtonsWidget extends StatelessWidget {
  const StatusButtonsWidget({super.key});

  Icon getStatusIcon(String name) {
    switch (name.toLowerCase()) {
      case 'creado':
        return const Icon(Icons.note_add);
      case 'en curso':
        return const Icon(Icons.timelapse);
      case 'finalizado':
        return const Icon(Icons.check_circle);
      default:
        return const Icon(Icons.help_outline);
    }
  }

  Color getStatusColor(String name) {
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatusCubit, StatusState>(
      builder: (context, state) {
        if (state is StatusLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is StatusError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        if (state is StatusLoaded) {
          final selectedSet = state.selectedStatus != null
              ? <StatusTask>{state.selectedStatus!}
              : <StatusTask>{};

          return SegmentedButton<StatusTask>(
            segments: state.statuses.map((status) {
              final isSelected = selectedSet.contains(status);

              return ButtonSegment<StatusTask>(
                value: status,
                icon: getStatusIcon(status.name),
                label: isSelected ? Text(status.name) : null,
              );
            }).toList(),
            selected: selectedSet,
            onSelectionChanged: (Set<StatusTask> newSelection) {
              if (newSelection.isNotEmpty) {
                final selectedStatus = newSelection.first;
                context.read<StatusCubit>().selectStatus(selectedStatus);
                context.read<TaskCubit>().updateStatus(selectedStatus.id);
              }
            },
            showSelectedIcon: true,
            style: ButtonStyle(
              backgroundColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected) &&
                    state.selectedStatus != null) {
                  return getStatusColor(state.selectedStatus!.name);
                }
                return Colors.grey[200]!;
              }),
              foregroundColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return Colors.black87;
              }),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
