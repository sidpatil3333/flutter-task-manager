import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../utils/app_colors.dart';
import 'priority_badge.dart';

/// Rounded card representing a single task with status toggle and delete actions.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleStatus,
    required this.onDelete,
    this.isBusy = false,
  });

  final TaskModel task;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.isCompleted;
    final isOverdue = task.isOverdue;

    final statusBg = isCompleted
        ? AppColors.statusCompletedBg
        : AppColors.statusPendingBg;
    final statusFg = isCompleted
        ? AppColors.statusCompletedText
        : AppColors.statusPendingText;

    return Card(
      elevation: 0,
      color: AppColors.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isOverdue
              ? const Color(0x59C62828)
              : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status toggle button (Pending <-> Completed)
                Tooltip(
                  message: isCompleted
                      ? 'Mark as Pending'
                      : 'Mark as Completed',
                  child: InkWell(
                    onTap: isBusy ? null : onToggleStatus,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10, top: 2),
                      child: isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isCompleted
                                  ? AppColors.secondary
                                  : AppColors.textSecondary,
                              size: 24,
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isCompleted
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: isCompleted
                                ? const Color(0xCC5F667A)
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete task',
                  onPressed: isBusy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PriorityBadge(priority: task.priority),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    task.status,
                    style: TextStyle(
                      color: statusFg,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: isOverdue
                          ? AppColors.priorityHighText
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isOverdue
                          ? 'Due ${TaskModel.formatShortDate(task.dueDate)} (Overdue)'
                          : 'Due ${TaskModel.formatShortDate(task.dueDate)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isOverdue ? FontWeight.w600 : FontWeight.w500,
                        color: isOverdue
                            ? AppColors.priorityHighText
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
