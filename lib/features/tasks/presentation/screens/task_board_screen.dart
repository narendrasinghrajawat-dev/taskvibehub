
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_state.dart';

class TaskBoardScreen extends StatelessWidget {
  final String userId;

  const TaskBoardScreen({super.key, required this.userId});

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskCubit>().addTask(
                userId: userId,
                title: titleController.text,
                description: descController.text,
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final tasks = state.filteredTasks;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Board'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Sign out',
                onPressed: () => AuthService().signOut(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTaskDialog(context),
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: state.activeFilter == null,
                      onSelected: (_) => context.read<TaskCubit>().setFilter(null),
                    ),
                    const SizedBox(width: 8),
                    for (final status in TaskStatus.values) ...[
                      ChoiceChip(
                        label: Text(status.name),
                        selected: state.activeFilter == status,
                        onSelected: (_) =>
                            context.read<TaskCubit>().setFilter(status),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: switch (state.status) {
                  TaskLoadStatus.initial || TaskLoadStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                  TaskLoadStatus.error => Center(
                    child: Text(state.errorMessage ?? 'Error loading tasks'),
                  ),
                  TaskLoadStatus.loaded when tasks.isEmpty =>
                  const Center(child: Text('No tasks yet. Tap + to add one.')),
                  TaskLoadStatus.loaded => ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          '${task.description} • ${task.status.name}',
                        ),
                        onTap: () => context
                            .read<TaskCubit>()
                            .toggleTaskStatus(userId, task),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => context
                              .read<TaskCubit>()
                              .deleteTask(userId, task.id),
                        ),
                      );
                    },
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}