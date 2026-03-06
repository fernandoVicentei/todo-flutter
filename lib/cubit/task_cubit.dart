import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/constants/messages-view.constants.dart';
import 'package:to_do/utils/parse_errors.dart';
import '../services/task_service.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskService service;

  int? _statusId;
  String? _search;

  TaskCubit(this.service) : super(TaskInitial());

  void updateStatus(int statusId) {
    _statusId = statusId;
    _load();
  }

  void updateSearch(String? search) {
    _search = search;
    _load();
  }

  void loadInitial(int statusId) {
    _statusId = statusId;
    _load();
  }

  Future<void> _load() async {
    emit(TaskLoading());
    try {
      final tasks = await service.fetchTasks(
        statusId: _statusId,
        search: _search,
      );
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(
        MessagesViewStatic.failedChangeTask,
      ));
    }
  }

  Future<void> createTask({
    required String title,
    required String description,
    required String code,
  }) async {
    emit(TaskCreateLoading());

    try {
      final task = await service.createTasks(
          title: title, description: description, code: code);

      emit(TaskCreateSuccess(task.title));
    } catch (e) {
      final List<String> messages = ParseErrors.parseErrorMessages(e);
      emit(TaskCreateError(messages));
    }
  }



}
