import 'package:do_day_app/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final task = Task(
    id: 'abc123',
    title: 'Laporan UAS',
    description: 'Bab 3',
    dueDate: DateTime(2026, 12, 20, 19),
    category: 'Kuliah',
    priority: Priority.tinggi,
    isDone: true,
  );

  test('toMap lalu fromMap menghasilkan data yang sama', () {
    final copy = Task.fromMap('abc123', task.toMap());
    expect(copy.id, 'abc123');
    expect(copy.title, 'Laporan UAS');
    expect(copy.description, 'Bab 3');
    expect(copy.dueDate, task.dueDate);
    expect(copy.category, 'Kuliah');
    expect(copy.priority, Priority.tinggi);
    expect(copy.isDone, isTrue);
  });

  test('copyWith hanya mengubah field yang diberikan', () {
    final changed = task.copyWith(isDone: false);
    expect(changed.isDone, isFalse);
    expect(changed.title, task.title);
    expect(changed.priority, task.priority);
  });
}