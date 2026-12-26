
import 'package:equatable/equatable.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';

enum TaskLoadStatus { initial, loading, loaded, error }

class TaskState extends Equatable {
  final TaskLoadStatus status;
  final List<TaskEntity> tasks;
  final TaskStatus? activeFilter;
  final String? errorMessage;
  final bool isSubmitting;

  const TaskState({
    this.status = TaskLoadStatus.initial,
    this.tasks = const [],
    this.activeFilter,
    this.errorMessage,
    this.isSubmitting = false,
  });

  List<TaskEntity> get filteredTasks {
    final filter = activeFilter;
    if (filter == null) return tasks;
    return tasks.where((task) => task.status == filter).toList(growable: false);
  }

  TaskState copyWith({
    TaskLoadStatus? status,
    List<TaskEntity>? tasks,
    TaskStatus? activeFilter,
    bool clearFilter = false,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    status,
    tasks,
    activeFilter,
    errorMessage,
    isSubmitting,
  ];
}