import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// Color-coded pill displaying a task's priority (`Low`, `Medium`, or `High`).
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({
    super.key,
    required this.priority,
  });

  final String priority;

  IconData _iconForPriority(String value) {
    switch (value.toLowerCase()) {
      case 'high':
        return Icons.keyboard_double_arrow_up_rounded;
      case 'medium':
        return Icons.remove_rounded;
      case 'low':
      default:
        return Icons.keyboard_arrow_down_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColors.priorityBackground(priority);
    final fgColor = AppColors.priorityForeground(priority);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconForPriority(priority),
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: 4),
          Text(
            priority,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
