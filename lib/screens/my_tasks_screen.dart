import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';
import '../widgets/task_card.dart';

/// Screen 5 – Real-time list of tasks belonging strictly to the signed-in user.
///
/// Includes sorting, loading/empty/error states, and bonus features:
/// status toggle (Pending <-> Completed), deletion, priority filter, and status filter.
class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({
    super.key,
    this.onAddTaskRequested,
  });

  final VoidCallback? onAddTaskRequested;

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  TaskSortBy _sortBy = TaskSortBy.createdAtDesc;
  String? _priorityFilter; // null means All
  String? _statusFilter; // null means All
  final Set<String> _busyTaskIds = <String>{};

  Stream<List<TaskModel>>? _tasksStream;
  String? _streamUid;
  TaskSortBy? _streamSortBy;
  int _retryVersion = 0;
  int? _streamRetryVersion;

  Stream<List<TaskModel>> _ensureStream(String uid) {
    if (_tasksStream == null ||
        _streamUid != uid ||
        _streamSortBy != _sortBy ||
        _streamRetryVersion != _retryVersion) {
      _streamUid = uid;
      _streamSortBy = _sortBy;
      _streamRetryVersion = _retryVersion;
      _tasksStream = context.read<FirestoreService>().getTasks(
            uid: uid,
            sortBy: _sortBy,
          );
    }
    return _tasksStream!;
  }

  void _retryStream() {
    setState(() {
      _retryVersion += 1;
    });
  }

  void _clearFilters() {
    setState(() {
      _priorityFilter = null;
      _statusFilter = null;
    });
  }

  List<TaskModel> _applyFilters(List<TaskModel> tasks) {
    return tasks.where((task) {
      final matchesPriority =
          _priorityFilter == null || task.priority == _priorityFilter;
      final matchesStatus =
          _statusFilter == null || task.status == _statusFilter;
      return matchesPriority && matchesStatus;
    }).toList(growable: false);
  }

  Future<void> _toggleTaskStatus(String uid, TaskModel task) async {
    if (_busyTaskIds.contains(task.id)) return;

    final nextStatus =
        task.isCompleted ? TaskStatus.pending : TaskStatus.completed;

    setState(() {
      _busyTaskIds.add(task.id);
    });

    try {
      await context.read<FirestoreService>().updateTaskStatus(
            uid: uid,
            taskId: task.id,
            status: nextStatus,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              nextStatus == TaskStatus.completed
                  ? 'Marked "${task.title}" as Completed.'
                  : 'Moved "${task.title}" back to Pending.',
            ),
            backgroundColor: AppColors.secondary,
            duration: const Duration(seconds: 2),
          ),
        );
    } on FirestoreFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _busyTaskIds.remove(task.id);
        });
      }
    }
  }

  Future<void> _confirmAndDeleteTask(String uid, TaskModel task) async {
    if (_busyTaskIds.contains(task.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _busyTaskIds.add(task.id);
    });

    try {
      await context.read<FirestoreService>().deleteTask(
            uid: uid,
            taskId: task.id,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Task deleted.'),
            duration: Duration(seconds: 2),
          ),
        );
    } on FirestoreFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _busyTaskIds.remove(task.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthService>().getCurrentUser();
    if (user == null) {
      return const Center(
        child: Text('Please log in to view your tasks.'),
      );
    }

    final uid = user.uid;
    final hasActiveFilters = _priorityFilter != null || _statusFilter != null;

    return Column(
      children: [
        // Controls bar: sorting + priority/status filters
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.sort_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Sort:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<TaskSortBy>(
                      value: _sortBy,
                      isDense: true,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                      items: TaskSortBy.values
                          .map(
                            (mode) => DropdownMenuItem<TaskSortBy>(
                              value: mode,
                              child: Text(mode.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value == null || value == _sortBy) return;
                        setState(() {
                          _sortBy = value;
                        });
                      },
                    ),
                  ),
                  const Spacer(),
                  if (hasActiveFilters)
                    TextButton(
                      onPressed: _clearFilters,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipItem(
                      label: 'All',
                      selected: _statusFilter == null && _priorityFilter == null,
                      onSelected: _clearFilters,
                    ),
                    const SizedBox(width: 6),
                    for (final status in TaskStatus.all) ...[
                      _FilterChipItem(
                        label: status,
                        selected: _statusFilter == status,
                        onSelected: () {
                          setState(() {
                            _statusFilter =
                                _statusFilter == status ? null : status;
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                    const SizedBox(
                      height: 22,
                      child: VerticalDivider(width: 8),
                    ),
                    const SizedBox(width: 6),
                    for (final priority in TaskPriority.all) ...[
                      _FilterChipItem(
                        label: priority,
                        selected: _priorityFilter == priority,
                        onSelected: () {
                          setState(() {
                            _priorityFilter =
                                _priorityFilter == priority ? null : priority;
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        // Real-time task list powered by StreamBuilder
        Expanded(
          child: StreamBuilder<List<TaskModel>>(
            stream: _ensureStream(uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load your tasks',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Please check your connection and Firestore security rules, then try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _retryStream,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final allTasks = snapshot.data ?? const <TaskModel>[];

              if (allTasks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 56,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No tasks found. Create your first task.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tasks you add will appear here in real time.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        if (widget.onAddTaskRequested != null) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: widget.onAddTaskRequested,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add First Task'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }

              final filteredTasks = _applyFilters(allTasks);

              if (filteredTasks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.filter_alt_off_rounded,
                          size: 48,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No tasks match the selected filters.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear Filters'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filteredTasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  return TaskCard(
                    key: ValueKey<String>(task.id),
                    task: task,
                    isBusy: _busyTaskIds.contains(task.id),
                    onToggleStatus: () => _toggleTaskStatus(uid, task),
                    onDelete: () => _confirmAndDeleteTask(uid, task),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      visualDensity: VisualDensity.compact,
      selectedColor: AppColors.statusPendingBg,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? AppColors.primary : AppColors.textSecondary,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
    );
  }
}
