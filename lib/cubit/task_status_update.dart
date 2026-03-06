import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/task_state.dart';
import 'package:to_do/services/task_service.dart';
import 'package:to_do/utils/parse_errors.dart';

class UpdateTaskStatusCubit extends Cubit<UpdateTaskStatusState> {
  final TaskService service;

  UpdateTaskStatusCubit({required this.service})
      : super(UpdateTaskStatusInitial());

  Future<void> updateStatus({
    required String taskId,
    required String newStatusId,
  }) async {
    emit(UpdateTaskStatusLoading());
    try {
      final updatedTask = await service.updateTaskStatus(
          taskId: taskId, newStatusId: newStatusId);

      emit(UpdateTaskStatusSuccess(updatedTask));
    } catch (e) {
      final String message = ParseErrors.parseErrorMessage(e);
      emit(UpdateTaskStatusError(message));
    }
  }
}
