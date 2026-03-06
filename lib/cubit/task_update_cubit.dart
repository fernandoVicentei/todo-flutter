import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/task_state.dart';
import 'package:to_do/services/task_service.dart';
import 'package:to_do/utils/parse_errors.dart';

class UpdateTaskCubit extends Cubit<UpdateTaskState> {
  final TaskService service;

  UpdateTaskCubit({required this.service}) : super(UpdateTaskInitial());

  Future<void> updateTask({
    String? taskId,
    int? newStatusId,
    String? newTitle,
    String? newDescription,
  }) async {
    emit(UpdateTaskLoading());
    try {
      final updatedTask = await service.updateTask(
          taskId: taskId,
          newStatusId: newStatusId,
          newTitle: newTitle,
          newDescription: newDescription);

      emit(UpdateTaskSuccess(updatedTask));
    } catch (e) {
      final List<String> messages = ParseErrors.parseErrorMessages(e);
      emit(UpdateTaskError(messages));
    }
  }
}
