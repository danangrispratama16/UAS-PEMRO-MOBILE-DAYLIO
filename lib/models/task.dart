enum Priority { rendah, sedang, tinggi }

class Task {
  final int? id;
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
    int? id,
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

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'due_date': dueDate.toIso8601String(),
        'category': category,
        'priority': priority.index,
        'is_done': isDone ? 1 : 0,
      };

  factory Task.fromMap(Map<String, Object?> m) => Task(
        id: m['id'] as int?,
        title: m['title'] as String,
        description: (m['description'] as String?) ?? '',
        dueDate: DateTime.parse(m['due_date'] as String),
        category: m['category'] as String,
        priority: Priority.values[m['priority'] as int],
        isDone: (m['is_done'] as int) == 1,
      );
}