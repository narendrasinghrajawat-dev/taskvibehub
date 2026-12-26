import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';

class TaskModel {
  static Map<String, dynamic> toMap(TaskEntity task) {
    return {
      'title': task.title,
      'description': task.description,
      'status': task.status.name,
      'updatedAt': Timestamp.fromDate(task.updatedAt),
    };
  }

  static TaskEntity fromDoc(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final statusName = data['status'] as String? ?? TaskStatus.todo.name;
    final status = TaskStatus.values.firstWhere(
          (e) => e.name == statusName,
      orElse: () => TaskStatus.todo,
    );

    final timestamp = data['updatedAt'] as Timestamp?;
    return TaskEntity(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      status: status,
      updatedAt: timestamp?.toDate() ?? DateTime.now(),
    );
  }
}