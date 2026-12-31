import 'package:cloud_firestore/cloud_firestore.dart';

/// Allowed priority values for a task.
class TaskPriority {
  TaskPriority._();

  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';

  static const List<String> all = [low, medium, high];
}

/// Allowed status values for a task.
class TaskStatus {
  TaskStatus._();

  static const String pending = 'Pending';
  static const String completed = 'Completed';

  static const List<String> all = [pending, completed];
}

/// Sort modes supported by the My Tasks screen.
enum TaskSortBy {
  createdAtDesc('Newest first'),
  dueDateAsc('Due date (soonest)');

  const TaskSortBy(this.label);
  final String label;
}

/// Data model representing a document at `users/{uid}/tasks/{taskId}`.
class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.status,
    required this.userId,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String priority;
  final DateTime dueDate;
  final String status;
  final String userId;

  /// Nullable briefly right after creation while `FieldValue.serverTimestamp()`
  /// is being resolved by Firestore.
  final DateTime? createdAt;

  bool get isCompleted => status == TaskStatus.completed;

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.isBefore(today);
  }

  /// Creates a [TaskModel] from a Firestore document snapshot.
  factory TaskModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return TaskModel.fromMap(doc.id, data);
  }

  /// Creates a [TaskModel] from a raw map (useful for tests and serialization).
  factory TaskModel.fromMap(String id, Map<String, dynamic> data) {
    final rawDueDate = data['dueDate'];
    final rawCreatedAt = data['createdAt'];

    DateTime parsedDueDate = DateTime.now();
    if (rawDueDate is Timestamp) {
      parsedDueDate = rawDueDate.toDate();
    } else if (rawDueDate is DateTime) {
      parsedDueDate = rawDueDate;
    }

    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final rawPriority = (data['priority'] as String?)?.trim() ?? '';
    final priority = TaskPriority.all.contains(rawPriority)
        ? rawPriority
        : TaskPriority.medium;

    final rawStatus = (data['status'] as String?)?.trim() ?? '';
    final status = TaskStatus.all.contains(rawStatus)
        ? rawStatus
        : TaskStatus.pending;

    return TaskModel(
      id: id,
      title: (data['title'] as String?)?.trim() ?? 'Untitled Task',
      description: (data['description'] as String?)?.trim() ?? '',
      priority: priority,
      dueDate: parsedDueDate,
      status: status,
      userId: (data['userId'] as String?) ?? '',
      createdAt: parsedCreatedAt,
    );
  }

  /// Converts this task to a Firestore map for creation.
  /// Uses [FieldValue.serverTimestamp] for `createdAt` to satisfy security rules.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'priority': priority,
      'dueDate': Timestamp.fromDate(dueDate),
      'status': TaskStatus.pending,
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? priority,
    DateTime? dueDate,
    String? status,
    String? userId,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Formats a [DateTime] as e.g. `30 Dec 2026` without external locale setup.
  static String formatShortDate(DateTime date) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    return '$day $month ${date.year}';
  }
}
