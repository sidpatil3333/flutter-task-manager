import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task_model.dart';

void main() {
  group('TaskModel', () {
    test('fromMap parses Firestore-like fields and handles null createdAt', () {
      final dueDate = DateTime(2026, 12, 31, 23, 59, 59);
      final task = TaskModel.fromMap('task_001', <String, dynamic>{
        'title': '  Finish practical test  ',
        'description': '  Record demo video  ',
        'priority': 'High',
        'dueDate': Timestamp.fromDate(dueDate),
        'status': 'Pending',
        'userId': 'uid_abc',
        'createdAt': null,
      });

      expect(task.id, 'task_001');
      expect(task.title, 'Finish practical test');
      expect(task.description, 'Record demo video');
      expect(task.priority, TaskPriority.high);
      expect(task.status, TaskStatus.pending);
      expect(task.userId, 'uid_abc');
      expect(task.createdAt, isNull);
      expect(task.dueDate, dueDate);
      expect(task.isCompleted, isFalse);
    });

    test('fromMap falls back safely on unknown priority or status', () {
      final task = TaskModel.fromMap('task_002', <String, dynamic>{
        'title': 'Fallback test',
        'priority': 'Urgent',
        'status': 'Unknown',
        'userId': 'uid_abc',
        'dueDate': DateTime(2027, 1, 10),
      });

      expect(task.priority, TaskPriority.medium);
      expect(task.status, TaskStatus.pending);
    });

    test('toCreateMap always sets Pending status and server timestamp', () {
      final dueDate = DateTime(2027, 1, 15, 23, 59, 59);
      final task = TaskModel(
        id: '',
        title: '  Ship app  ',
        description: '  Push to GitHub  ',
        priority: TaskPriority.low,
        dueDate: dueDate,
        status: TaskStatus.completed,
        userId: 'uid_xyz',
      );

      final map = task.toCreateMap();
      expect(map['title'], 'Ship app');
      expect(map['description'], 'Push to GitHub');
      expect(map['priority'], TaskPriority.low);
      expect(map['status'], TaskStatus.pending);
      expect(map['userId'], 'uid_xyz');
      expect(map['dueDate'], isA<Timestamp>());
      expect(map['createdAt'], isA<FieldValue>());
    });

    test('isOverdue returns false for completed tasks', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final completed = TaskModel(
        id: '1',
        title: 'Done',
        description: '',
        priority: TaskPriority.low,
        dueDate: yesterday,
        status: TaskStatus.completed,
        userId: 'uid',
      );

      final pending = completed.copyWith(status: TaskStatus.pending);

      expect(completed.isOverdue, isFalse);
      expect(pending.isOverdue, isTrue);
    });

    test('formatShortDate formats day, month, and year', () {
      expect(
        TaskModel.formatShortDate(DateTime(2026, 1, 5)),
        '05 Jan 2026',
      );
      expect(
        TaskModel.formatShortDate(DateTime(2026, 12, 30)),
        '30 Dec 2026',
      );
    });
  });
}
