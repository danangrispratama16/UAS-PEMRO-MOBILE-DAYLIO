import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  const TaskCard({super.key, required this.task, required this.onToggle});

  Color get _priorityColor => switch (task.priority) {
        Priority.tinggi => AppColors.brick,
        Priority.sedang => AppColors.amber,
        Priority.rendah => AppColors.ash,
      };

  @override
  Widget build(BuildContext context) {
    final done = task.isDone;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.dusk,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: GestureDetector(
          onTap: onToggle,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.verdigris : null,
              border: Border.all(
                color: done ? AppColors.verdigris : AppColors.ash,
                width: 2,
              ),
            ),
            child: done
                ? const Icon(Icons.check, size: 16, color: AppColors.ink)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 16,
            color: done ? AppColors.ash : AppColors.mist,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${task.category}, ${DateFormat('HH.mm').format(task.dueDate)}',
          style: const TextStyle(fontSize: 13, color: AppColors.ash),
        ),
        trailing: done
            ? null
            : Icon(Icons.circle, size: 12, color: _priorityColor),
      ),
    );
  }
}