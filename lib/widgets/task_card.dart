import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
  });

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
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.heather.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // Material transparan supaya efek ripple tampil di atas kartu
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: onTap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.verdigris : null,
                border: Border.all(
                  color: done ? AppColors.verdigris : AppColors.textMuted,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontSize: 16,
              color: done ? AppColors.textMuted : AppColors.ink,
              decoration: done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(
            '${task.category}, ${DateFormat('HH.mm').format(task.dueDate)}',
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          trailing: done
              ? null
              : Icon(Icons.circle, size: 12, color: _priorityColor),
        ),
      ),
    );
  }
}