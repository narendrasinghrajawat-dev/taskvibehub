
import 'package:task_vibe_hub/core/error/failure.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';

typedef Result<T> = ({T? data, Failure? failure});

abstract class TaskRepository {
  Stream<Result<List<TaskEntity>>> watchTasks(String userId);
  Future<Result<void>> createTask(String userId, TaskEntity task);
  Future<Result<void>> updateTask(String userId, TaskEntity task);
  Future<Result<void>> deleteTask(String userId, String taskId);
}