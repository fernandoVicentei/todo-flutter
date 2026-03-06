import '../models/task.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<Task> tasks;
  TaskLoaded(this.tasks);
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}

class TaskCreateLoading extends TaskState {}

class TaskCreateSuccess extends TaskState {
  final String title;

  TaskCreateSuccess(this.title);
}

class TaskCreateError extends TaskState {
  final List<String> messages;
  TaskCreateError(this.messages);
}

abstract class UpdateTaskStatusState {}

class UpdateTaskStatusInitial extends UpdateTaskStatusState {}

class UpdateTaskStatusLoading extends UpdateTaskStatusState {}

class UpdateTaskStatusSuccess extends UpdateTaskStatusState {
  final Task task;
  UpdateTaskStatusSuccess(this.task);
}

class UpdateTaskStatusError extends UpdateTaskStatusState {
  final String message;
  UpdateTaskStatusError(this.message);
}

abstract class UpdateTaskState {}

class UpdateTaskInitial extends UpdateTaskState {}

class UpdateTaskLoading extends UpdateTaskState {}

class UpdateTaskSuccess extends UpdateTaskState {
  final Task task;
  UpdateTaskSuccess(this.task);
}

class UpdateTaskError extends UpdateTaskState {
  final List<String> messages;
  UpdateTaskError(this.messages);
}
