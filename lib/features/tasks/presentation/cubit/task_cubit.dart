

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:task_vibe_hub/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository? _repository;
  StreamSubscription<Result<List<TaskEntity>>>? _tasksSubscription;

  TaskCubit({TaskRepository? repository})
      : _repository = repository,
        super(const TaskState());

  void setFilter(TaskStatus? filter) {
    if (filter == null) {
      emit(state.copyWith(clearFilter: true));
    } else {
      emit(state.copyWith(activeFilter: filter));
    }
  }

  void watchTasks(String userId) {
    _tasksSubscription?.cancel();
    emit(state.copyWith(status: TaskLoadStatus.loading, clearError: true));

    final repo = _repository;
    if (repo == null) {
      // Step 1 placeholder before TaskRepositoryImpl is wired in Step 2
      emit(state.copyWith(status: TaskLoadStatus.loaded, tasks: const []));
      return;
    }

    _tasksSubscription = repo.watchTasks(userId).listen((result) {
      if (result.failure != null) {
        emit(
          state.copyWith(
            status: TaskLoadStatus.error,
            errorMessage: result.failure!.message,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: TaskLoadStatus.loaded,
            tasks: result.data ?? const [],
            clearError: true,
          ),
        );
      }
    });
  }

  Future<void> addTask({
    required String userId,
    required String title,
    required String description,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      emit(state.copyWith(errorMessage: 'Task title cannot be empty.'));
      return;
    }

    final repo = _repository;
    if (repo == null) return;

    emit(state.copyWith(isSubmitting: true, clearError: true));
    final task = TaskEntity(
      id: '',
      title: trimmedTitle,
      description: description.trim(),
      status: TaskStatus.todo,
      updatedAt: DateTime.now(),
    );

    final result = await repo.createTask(userId, task);
    emit(
      state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure?.message,
      ),
    );
  }

  Future<void> toggleTaskStatus(String userId, TaskEntity task) async {
    final repo = _repository;
    if (repo == null) return;

    final nextStatus = switch (task.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };

    final result = await repo.updateTask(
      userId,
      task.copyWith(status: nextStatus, updatedAt: DateTime.now()),
    );

    if (result.failure != null) {
      emit(state.copyWith(errorMessage: result.failure!.message));
    }
  }

  Future<void> deleteTask(String userId, String taskId) async {
    final repo = _repository;
    if (repo == null) return;

    final result = await repo.deleteTask(userId, taskId);
    if (result.failure != null) {
      emit(state.copyWith(errorMessage: result.failure!.message));
    }
  }

  @override
  Future<void> close() async {
    await _tasksSubscription?.cancel();
    return super.close();
  }
}