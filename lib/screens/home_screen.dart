import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../data/task_repository.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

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

  void _toggle(Task task) =>
      _run(_repo.update(task.copyWith(isDone: !task.isDone)));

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

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;
    final done = _tasks.where((t) => t.isDone).length;
    final visible = _visible;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, d MMMM', 'id_ID').format(DateTime.now()),
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const Text(
                'Hari ini',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                '$done dari $total selesai',
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  minHeight: 6,
                  backgroundColor: AppColors.track,
                  color: AppColors.verdigris,
                ),
              ),
              const SizedBox(height: 20),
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
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.heather,
                        ),
                      )
                    : visible.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada tugas.\nKetuk + untuk menambah.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: visible.length,
                            itemBuilder: (_, i) => TaskCard(
                              task: visible[i],
                              onToggle: () => _toggle(visible[i]),
                              onTap: () => _openForm(visible[i]),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.driedRose,
        foregroundColor: AppColors.ink,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}