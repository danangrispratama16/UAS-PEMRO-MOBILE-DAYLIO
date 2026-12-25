import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../data/task_repository.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/entrance.dart';
import '../widgets/fun_dialog.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';
import '../widgets/drop_in.dart';
import '../widgets/skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = TaskRepository.instance;
  StreamSubscription<List<Task>>? _sub;
  List<Task> _tasks = [];
  String _filter = 'Semua';
  bool _loading = true;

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
        showAppSnackBar(context, 'Gagal memuat tugas', type: AppSnackType.error);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Tulis ke Firestore tanpa menunggu server: tampilan langsung berubah
  /// lewat stream, dan saat offline data dikirim begitu koneksi kembali.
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

  List<Task> get _visible => switch (_filter) {
        'Aktif' => _tasks.where((t) => !t.isDone).toList(),
        'Selesai' => _tasks.where((t) => t.isDone).toList(),
        _ => _tasks,
      };

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String get _name => FirebaseAuth.instance.currentUser?.displayName ?? '';

  void _toggle(Task task) {
    final willBeDone = !task.isDone;
    HapticFeedback.lightImpact();
    _run(_repo.update(task.copyWith(isDone: willBeDone)));
    if (!willBeDone) return;

    final remaining =
        _tasks.where((t) => !t.isDone && t.id != task.id).length;
    if (remaining == 0) {
      showCelebrationDialog(context);
    } else {
      showAppSnackBar(context, 'Mantap, satu tugas selesai!');
    }
  }

  Future<void> _openForm([Task? task]) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (result == null || !mounted) return;

    if (result.deleted) {
      final removed = task!;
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

    final saved = result.task!;
    _run(task == null ? _repo.add(saved) : _repo.update(saved));
    showAppSnackBar(context, 'Tugas disimpan');
  }

  void _showReminders(List<Task> list, DateTime today) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFBF8FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.track,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pengingat',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: list.map((t) {
                    final late = t.dueDate.isBefore(today);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor: (late
                                ? AppColors.driedRose
                                : AppColors.heather)
                            .withValues(alpha: 0.4),
                        child: Icon(
                          late
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                      title: Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        late
                            ? 'Terlambat sejak ${DateFormat('d MMM', 'id_ID').format(t.dueDate)}'
                            : 'Jatuh tempo hari ini',
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openForm(t);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;
    final done = _tasks.where((t) => t.isDone).length;
    final visible = _visible;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final reminders =
        _tasks.where((t) => !t.isDone && t.dueDate.isBefore(tomorrow)).toList();
    final overdue = reminders.where((t) => t.dueDate.isBefore(today)).length;
    final dueToday = reminders.length - overdue;

    final reminderText = overdue > 0 && dueToday > 0
        ? '$overdue terlambat • $dueToday jatuh tempo hari ini'
        : overdue > 0
            ? '$overdue tugas terlambat'
            : '$dueToday tugas jatuh tempo hari ini';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_greeting • ${DateFormat('EEEE, d MMMM', 'id_ID').format(now)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      _name.isEmpty ? 'Hari ini' : 'Halo, $_name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$done dari $total selesai',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: total == 0 ? 0 : done / total,
                        ),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 6,
                          backgroundColor: AppColors.track,
                          color: AppColors.verdigris,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: double.infinity,
                  child: reminders.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Material(
                            color: AppColors.driedRose.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showReminders(reminders, today),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.notifications_active_rounded,
                                      size: 20,
                                      color: AppColors.ink,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        reminderText,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppColors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: ['Semua', 'Aktif', 'Selesai'].map((label) {
                  final selected = _filter == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = label),
                      selectedColor: AppColors.heather,
                      backgroundColor: AppColors.chip,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        color: AppColors.ink,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                        ? const TaskListSkeleton()
                    : visible.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: 1),
                                  duration: const Duration(milliseconds: 800),
                                  curve: Curves.elasticOut,
                                  builder: (_, v, child) =>
                                      Transform.scale(scale: v, child: child),
                                  child: const Icon(
                                    Icons.task_alt_rounded,
                                    size: 72,
                                    color: AppColors.heather,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Belum ada tugas.\nKetuk + untuk menambah.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: visible.length,
                            itemBuilder: (_, i) => Entrance(
                              key: ValueKey(visible[i].id ?? i),
                              delay: Duration(milliseconds: 40 * math.min(i, 8)),
                              child: TaskCard(
                                task: visible[i],
                                onToggle: () => _toggle(visible[i]),
                                onTap: () => _openForm(visible[i]),
                              ),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: FloatingActionButton(
          onPressed: () => _openForm(),
          backgroundColor: AppColors.driedRose,
          foregroundColor: AppColors.ink,
          shape: const CircleBorder(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}