import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/constants/messages-view.constants.dart';
import '../models/status_task.dart';
import '../services/status_service.dart';

abstract class StatusState {}

class StatusInitial extends StatusState {}

class StatusLoading extends StatusState {}

class StatusLoaded extends StatusState {
  final List<StatusTask> statuses;
  final StatusTask? selectedStatus;

  StatusLoaded({required this.statuses, this.selectedStatus});
}

class StatusError extends StatusState {
  final String message;
  StatusError(this.message);
}

class StatusCubit extends Cubit<StatusState> {
  final StatusService service;

  StatusCubit(this.service) : super(StatusInitial());

  Future<void> loadStatuses() async {
    emit(StatusLoading());
    try {
      final statuses = await service.fetchTaskStatus();
      StatusTask initialStatus = statuses.first;
      emit(StatusLoaded(
        statuses: statuses,
        selectedStatus: initialStatus,
      ));
    } catch (e) {
      emit(StatusError(MessagesViewStatic.failedChangeStatusTask));
    }
  }

  void selectStatus(StatusTask status) {
    final currentState = state;
    if (currentState is StatusLoaded) {
      final isSame = currentState.selectedStatus?.id == status.id;
      emit(StatusLoaded(
          statuses: currentState.statuses,
          selectedStatus: isSame ? null : status));
    }
  }

  void setInitialStatus(StatusTask status) {
    final currentState = state;

    if (currentState is StatusLoaded) {
      emit(
        StatusLoaded(
          statuses: currentState.statuses,
          selectedStatus: status,
        ),
      );
    }
  }

}
