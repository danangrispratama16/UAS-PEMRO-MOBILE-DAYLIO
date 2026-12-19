import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/task_card.dart';
import '../widgets/app_snackbar.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static DateTime _today(int hour, [int minute = 0]) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, hour, minute);
  }

  // Data contoh sementara, nanti diganti data dari database
  final List<Task> _tasks = [
    Task(id: 1, title: 'Laporan UAS mobile', category: 'Kuliah',
        dueDate: _today(19), priority: Priority.tinggi),
    Task(id: 2, title: 'Push commit hari ini', category: 'Kuliah',
        dueDate: _today(21)),
    Task(id: 3, title: 'Beli kopi bubuk', category: 'Pribadi',
        dueDate: _today(16), priority: Priority.rendah, isDone: true),
    Task(id: 4, title: 'Olahraga sore', category: 'Pribadi',
        dueDate: _today(17, 30), priority: Priority.rendah, isDone: true),
  ];

  String _filter = 'Semua';
  int _nextId = 5; // sementara, nanti id dari database

  Future<void> _openForm([Task? task]) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (result == null || !mounted) return;

    if (result.deleted) {
      final removed = task!;
      setState(() => _tasks.removeWhere((t) => t.id == removed.id));
      showAppSnackBar(
        context,
        'Tugas dihapus',
        type: AppSnackType.info,
        actionLabel: 'Urungkan',
        onAction: () {
          if (mounted) setState(() => _tasks.add(removed));
        },
      );
      return;
    }

    final saved = result.task!;
    setState(() {
      if (task == null) {
        _tasks.add(saved.copyWith(id: _nextId++));
      } else {
        final i = _tasks.indexWhere((t) => t.id == saved.id);
        _tasks[i] = saved;
      }
    });
    showAppSnackBar(context, 'Tugas disimpan');
  }
  List<Task> get _visible => switch (_filter) {
        'Aktif' => _tasks.where((t) => !t.isDone).toList(),
        'Selesai' => _tasks.where((t) => t.isDone).toList(),
        _ => _tasks,
      };

  void _toggle(Task task) {
    setState(() {
      final i = _tasks.indexWhere((t) => t.id == task.id);
      _tasks[i] = task.copyWith(isDone: !task.isDone);
    });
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
                  backgroundColor:  AppColors.track,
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
                      backgroundColor:  AppColors.chip,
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
                child: visible.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada tugas',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.builder(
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