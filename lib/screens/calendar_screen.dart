import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/material.dart' as fm; 
import 'package:table_calendar/table_calendar.dart';
import '../data/task_repository.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';
import '../widgets/drop_in.dart';
import '../widgets/skeleton.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _repo = TaskRepository.instance;
  StreamSubscription<List<Task>>? _sub;
  List<Task> _tasks = [];
  bool _loading = true;
  DateTime _focused = DateTime.now();
  DateTime _selected = DateTime.now();

  @override
  void initState() {
    super.initState();
    _sub = _repo.watchAll().listen(
      (tasks) {
        if (!mounted) return;
        setState(() {
          _tasks = tasks;
          _loading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _loading = false);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _run(Future<void> action) {
    unawaited(action.catchError((_) {
      if (mounted) {
        showAppSnackBar(
          context,
          'Gagal menyimpan, coba lagi',
          type: AppSnackType.error,
        );
      }
    }));
  }

  List<Task> _tasksOn(DateTime day) =>
      _tasks.where((t) => isSameDay(t.dueDate, day)).toList();

  Future<void> _openForm(Task task) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (result == null || !mounted) return;

    if (result.deleted) {
      final removed = task;
      _run(_repo.delete(removed.id!));
      showAppSnackBar(
        context,
        'Tugas dihapus',
        type: AppSnackType.info,
        actionLabel: 'Urungkan',
        onAction: () => _run(_repo.restore(removed)),
      );
      return;
    }
    _run(_repo.update(result.task!));
    showAppSnackBar(context, 'Tugas disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final selectedTasks = _tasksOn(_selected);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 24, 24, 0),
          child: DropListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              const Text(
                'Kalender',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              fm.Material(
                type: fm.MaterialType.transparency,
             child: TableCalendar<Task>(
                locale: 'id_ID',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2040, 12, 31),
                focusedDay: _focused,
                startingDayOfWeek: StartingDayOfWeek.monday,
                rowHeight: 44,
                selectedDayPredicate: (d) => isSameDay(d, _selected),
                eventLoader: _tasksOn,
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selected = selected;
                    _focused = focused;
                  });
                },
                onPageChanged: (focused) => _focused = focused,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  leftChevronIcon:
                      Icon(Icons.chevron_left, color: AppColors.ink),
                  rightChevronIcon:
                      Icon(Icons.chevron_right, color: AppColors.ink),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle:
                      TextStyle(fontSize: 12, color: AppColors.textMuted),
                  weekendStyle:
                      TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(color: AppColors.ink),
                  weekendTextStyle: const TextStyle(color: AppColors.ink),
                  outsideTextStyle:
                      const TextStyle(color: AppColors.textMuted),
                  todayDecoration: BoxDecoration(
                    color: AppColors.driedRose.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.heather,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.verdigris,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                ),
              ),
             ),
              const SizedBox(height: 16),
              Text(
                DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selected),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${selectedTasks.length} tugas',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const TaskListSkeleton(count: 2)
              else if (selectedTasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Tidak ada tugas di tanggal ini.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                ...selectedTasks.map(
                  (t) => TaskCard(
                    task: t,
                    onToggle: () =>
                        _run(_repo.update(t.copyWith(isDone: !t.isDone))),
                    onTap: () => _openForm(t),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}