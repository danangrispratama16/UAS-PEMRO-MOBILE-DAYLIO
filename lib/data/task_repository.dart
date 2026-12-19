import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';

/// Satu-satunya tempat yang bicara langsung dengan Firestore.
/// Struktur data: users/{uid}/tasks/{taskId}
class TaskRepository {
  TaskRepository._();
  static final TaskRepository instance = TaskRepository._();

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('tasks');
  }

  /// Aliran data real-time: belum selesai di atas, tenggat terdekat dulu.
  Stream<List<Task>> watchAll() {
    return _col.orderBy('due_date').snapshots().map((snap) {
      final tasks =
          snap.docs.map((d) => Task.fromMap(d.id, d.data())).toList();
      tasks.sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return a.dueDate.compareTo(b.dueDate);
      });
      return tasks;
    });
  }

  Future<void> add(Task task) async {
    await _col.add({
      ...task.toMap(),
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(Task task) => _col.doc(task.id).update(task.toMap());

  Future<void> delete(String id) => _col.doc(id).delete();

  /// Untuk fitur "Urungkan": menulis ulang dokumen dengan id yang sama.
  Future<void> restore(Task task) => _col.doc(task.id).set(task.toMap());
}