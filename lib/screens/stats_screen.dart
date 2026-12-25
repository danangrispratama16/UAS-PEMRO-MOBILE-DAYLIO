import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../data/task_repository.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/drop_in.dart';
import '../widgets/skeleton.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _DayStat {
  final DateTime day;
  final int total;
  final int done;
  const _DayStat(this.day, this.total, this.done);
}

class _StatsScreenState extends State<StatsScreen> {
  StreamSubscription<List<Task>>? _sub;
  List<Task> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _sub = TaskRepository.instance.watchAll().listen(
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

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final total = _tasks.length;
    final done = _tasks.where((t) => t.isDone).length;
    final active = total - done;
    final overdue =
        _tasks.where((t) => !t.isDone && t.dueDate.isBefore(today)).length;
    final percent = total == 0 ? 0 : (done * 100 / total).round();

    // 7 hari terakhir (berdasarkan tenggat)
    final week = List.generate(7, (i) {
      final d = DateTime(today.year, today.month, today.day - (6 - i));
      final list = _tasks.where((t) =>
          t.dueDate.year == d.year &&
          t.dueDate.month == d.month &&
          t.dueDate.day == d.day);
      return _DayStat(d, list.length, list.where((t) => t.isDone).length);
    });

    // per kategori
    final byCategory = <String, int>{};
    for (final t in _tasks) {
      byCategory[t.category] = (byCategory[t.category] ?? 0) + 1;
    }
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCat = categories.isEmpty ? 0 : categories.first.value;

    // per prioritas
    final byPriority = {
      for (final p in Priority.values)
        p: _tasks.where((t) => t.priority == p).length,
    };
    final maxPri = byPriority.values.fold<int>(0, (m, v) => v > m ? v : m);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 24, 24, 0),
          child: _loading
              ? const SkeletonPage()
              : DropListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    const Text(
                      'Statistik',
                      style:
                          TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tingkat penyelesaian',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$percent%',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: total == 0 ? 0 : done / total,
                              minHeight: 8,
                              backgroundColor: AppColors.track,
                              color: AppColors.verdigris,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _Mini(label: 'Total', value: total)),
                        const SizedBox(width: 8),
                        Expanded(child: _Mini(label: 'Selesai', value: done)),
                        const SizedBox(width: 8),
                        Expanded(child: _Mini(label: 'Aktif', value: active)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: _Mini(label: 'Terlambat', value: overdue)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '7 hari terakhir',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tugas berdasarkan tenggat. Warna hijau = selesai.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _WeekChart(days: week),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Per kategori',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (categories.isEmpty)
                            const Text(
                              'Belum ada data.',
                              style: TextStyle(color: AppColors.textMuted),
                            )
                          else
                            ...categories.map(
                              (e) => _BarRow(
                                label: e.key,
                                value: e.value,
                                max: maxCat,
                                color: AppColors.heather,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Per prioritas',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...Priority.values.map(
                            (p) => _BarRow(
                              label: _cap(p.name),
                              value: byPriority[p]!,
                              max: maxPri,
                              color: AppColors.driedRose,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _Mini extends StatelessWidget {
  final String label;
  final int value;
  const _Mini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final Color color;
  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : value / max,
                minHeight: 8,
                backgroundColor: AppColors.track,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$value', style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final List<_DayStat> days;
  const _WeekChart({required this.days});

  @override
  Widget build(BuildContext context) {
    const chartHeight = 110.0;
    final maxV = days.fold<int>(0, (m, d) => d.total > m ? d.total : m);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: days.map((d) {
        final barH = maxV == 0 ? 0.0 : chartHeight * d.total / maxV;
        final doneH = d.total == 0 ? 0.0 : barH * d.done / d.total;
        return Expanded(
          child: Column(
            children: [
              Text(
                '${d.total}',
                style:
                    const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: chartHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 18,
                    height: barH,
                    decoration: BoxDecoration(
                      color: AppColors.track,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: doneH,
                        decoration: BoxDecoration(
                          color: AppColors.verdigris,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                DateFormat('E', 'id_ID').format(d.day),
                style:
                    const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}