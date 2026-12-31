import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

/// User-friendly Firestore error surfaced by [FirestoreService].
class FirestoreFailure implements Exception {
  const FirestoreFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service encapsulating all Cloud Firestore task operations.
///
/// Tasks are stored strictly under `users/{uid}/tasks/{taskId}`.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksCollection(String uid) {
    if (uid.trim().isEmpty) {
      throw const FirestoreFailure('You must be logged in to access tasks.');
    }
    return _firestore.collection('users').doc(uid).collection('tasks');
  }

  /// Adds a new task document under `users/{uid}/tasks`.
  Future<String> addTask({
    required String uid,
    required String title,
    required String description,
    required String priority,
    required DateTime dueDate,
  }) async {
    try {
      final normalizedDueDate = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        23,
        59,
        59,
      );

      final task = TaskModel(
        id: '',
        title: title.trim(),
        description: description.trim(),
        priority: priority,
        dueDate: normalizedDueDate,
        status: TaskStatus.pending,
        userId: uid,
      );

      final docRef = await _tasksCollection(uid).add(task.toCreateMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw FirestoreFailure(_mapFirestoreError(e));
    } on FirestoreFailure {
      rethrow;
    } catch (_) {
      throw const FirestoreFailure(
        'Could not save task. Please check your connection and try again.',
      );
    }
  }

  /// Streams only the tasks owned by [uid], ordered by [sortBy].
  Stream<List<TaskModel>> getTasks({
    required String uid,
    TaskSortBy sortBy = TaskSortBy.createdAtDesc,
  }) {
    final collection = _tasksCollection(uid);
    final Query<Map<String, dynamic>> query = switch (sortBy) {
      TaskSortBy.createdAtDesc =>
        collection.orderBy('createdAt', descending: true),
      TaskSortBy.dueDateAsc => collection.orderBy('dueDate', descending: false),
    };

    return query.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskModel.fromFirestore(doc))
              .toList(growable: false),
        );
  }

  /// Updates a task's status to either `Pending` or `Completed`.
  Future<void> updateTaskStatus({
    required String uid,
    required String taskId,
    required String status,
  }) async {
    if (!TaskStatus.all.contains(status)) {
      throw const FirestoreFailure('Invalid task status.');
    }

    try {
      await _tasksCollection(uid).doc(taskId).update(<String, dynamic>{
        'status': status,
      });
    } on FirebaseException catch (e) {
      throw FirestoreFailure(_mapFirestoreError(e));
    } on FirestoreFailure {
      rethrow;
    } catch (_) {
      throw const FirestoreFailure(
        'Could not update task status. Please try again.',
      );
    }
  }

  /// Deletes the task document identified by [taskId] for [uid].
  Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {
    try {
      await _tasksCollection(uid).doc(taskId).delete();
    } on FirebaseException catch (e) {
      throw FirestoreFailure(_mapFirestoreError(e));
    } on FirestoreFailure {
      rethrow;
    } catch (_) {
      throw const FirestoreFailure(
        'Could not delete task. Please try again.',
      );
    }
  }

  String _mapFirestoreError(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied. Please verify your login and Firestore rules.';
      case 'unavailable':
        return 'Database is currently unavailable. Check your internet connection.';
      case 'deadline-exceeded':
        return 'The request timed out. Please try again.';
      case 'not-found':
        return 'The requested task could not be found.';
      default:
        return error.message ?? 'Database error occurred. Please try again.';
    }
  }
}
