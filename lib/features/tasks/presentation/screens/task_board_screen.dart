import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/core/di/injection_container.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/notifications/data/fcm_service.dart';
import 'package:task_vibe_hub/features/presence/data/presence_socket_service.dart';
import 'package:task_vibe_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_state.dart';

class TaskBoardScreen extends StatefulWidget {
  final String userId;

  const TaskBoardScreen({super.key, required this.userId});

  @override
  State<TaskBoardScreen> createState() => _TaskBoardScreenState();
}

class _TaskBoardScreenState extends State<TaskBoardScreen> {
  final _presence = PresenceSocketService();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _presence.connect(userId: widget.userId);
  }

  @override
  void dispose() {
    _presence.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showAddTaskDialog(BuildContext context) {
    _titleController.clear();
    _descController.clear();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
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
                userId: widget.userId,
                title: _titleController.text,
                description: _descController.text,
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Color _statusColor(PresenceStatus status) {
    return switch (status) {
      PresenceStatus.online => Colors.green,
      PresenceStatus.connecting => Colors.orange,
      PresenceStatus.offline => Colors.grey,
    };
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
            title: const Text(
              'Tasks',
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              StreamBuilder<PresenceStatus>(
                stream: _presence.statusStream,
                initialData: PresenceStatus.offline,
                builder: (context, snapshot) {
                  final status = snapshot.data ?? PresenceStatus.offline;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _statusColor(status),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.sync),
                        tooltip: 'Send ping',
                        onPressed: () => _presence.sendPing(widget.userId),
                      ),
                    ],
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Sign out',
                onPressed: () async {
                  await _presence.disconnect();
                  await sl<FcmService>().removeCurrentDeviceToken();
                  await sl<AuthService>().signOut();
                },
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
                      onSelected: (_) =>
                          context.read<TaskCubit>().setFilter(null),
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
                            .toggleTaskStatus(widget.userId, task),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => context
                              .read<TaskCubit>()
                              .deleteTask(widget.userId, task.id),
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