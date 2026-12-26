

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_vibe_hub/core/error/failure.dart';
import 'package:task_vibe_hub/features/tasks/data/task_model.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:task_vibe_hub/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _firestore;

  TaskRepositoryImpl(this._firestore);

  CollectionReference _tasksRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  @override
  Stream<Result<List<TaskEntity>>> watchTasks(String userId) {
    return _tasksRef(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map<Result<List<TaskEntity>>>((snapshot) {
      final tasks = snapshot.docs.map(TaskModel.fromDoc).toList();
      return (data: tasks, failure: null);
    }).handleError((Object error) {
      return (
      data: null,
      failure: const ServerFailure('Could not load tasks from Firestore.'),
      );
    });
  }

  @override
  Future<Result<void>> createTask(String userId, TaskEntity task) async {
    try {
      await _tasksRef(userId).add(TaskModel.toMap(task));
      return (data: null, failure: null);
    } catch (_) {
      return (data: null, failure: const ServerFailure('Failed to create task.'));
    }
  }

  @override
  Future<Result<void>> updateTask(String userId, TaskEntity task) async {
    try {
      await _tasksRef(userId).doc(task.id).update(TaskModel.toMap(task));
      return (data: null, failure: null);
    } catch (_) {
      return (data: null, failure: const ServerFailure('Failed to update task.'));
    }
  }

  @override
  Future<Result<void>> deleteTask(String userId, String taskId) async {
    try {
      await _tasksRef(userId).doc(taskId).delete();
      return (data: null, failure: null);
    } catch (_) {
      return (data: null, failure: const ServerFailure('Failed to delete task.'));
    }
  }
}