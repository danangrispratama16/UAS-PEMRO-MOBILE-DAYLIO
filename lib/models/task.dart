import 'package:cloud_firestore/cloud_firestore.dart';

enum Priority { rendah, sedang, tinggi }

class Task {
  final String? id;
  final String title;
  final String description;
  final DateTime dueDate;
  final String category;
  final Priority priority;
  final bool isDone;

  const Task({
    this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    required this.category,
    this.priority = Priority.sedang,
    this.isDone = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    String? category,
    Priority? priority,
    bool? isDone,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }

  /// Data yang disimpan ke Firestore (id jadi nama dokumen, bukan field).
  Map<String, Object?> toMap() => {
        'title': title,
        'description': description,
        'due_date': Timestamp.fromDate(dueDate),
        'category': category,
        'priority': priority.index,
        'is_done': isDone,
      };

  factory Task.fromMap(String id, Map<String, dynamic> data) => Task(
        id: id,
        title: data['title'] as String,
        description: (data['description'] as String?) ?? '',
        dueDate: (data['due_date'] as Timestamp).toDate(),
        category: data['category'] as String,
        priority: Priority.values[data['priority'] as int],
        isDone: (data['is_done'] as bool?) ?? false,
      );
}