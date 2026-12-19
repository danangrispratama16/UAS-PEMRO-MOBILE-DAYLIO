import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/gradient_background.dart';

/// Hasil dari form: tugas disimpan atau dihapus.
class TaskFormResult {
  final Task? task;
  final bool deleted;
  const TaskFormResult.saved(this.task) : deleted = false;
  const TaskFormResult.deleted() : task = null, deleted = true;
}

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = tambah baru, ada isi = edit
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  static const _categories = ['Kuliah', 'Pribadi', 'Kerja'];

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _titleFocus = FocusNode();

  late DateTime _date;
  late TimeOfDay _time;
  String _category = _categories.first;
  Priority _priority = Priority.sedang;
  String? _titleError;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    if (t != null) {
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _date = t.dueDate;
      _time = TimeOfDay.fromDateTime(t.dueDate);
      _category = t.category;
      _priority = t.priority;
    } else {
      final now = DateTime.now().add(const Duration(hours: 1));
      _date = now;
      _time = TimeOfDay(hour: now.hour, minute: 0);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();

    if (title.isEmpty) {
      setState(() => _titleError = 'Judul tidak boleh kosong');
      await showInfoDialog(
        context,
        title: 'Judul belum diisi',
        message: 'Isi judul tugas dulu sebelum menyimpan.',
        buttonText: 'Isi judul',
      );
      if (mounted) _titleFocus.requestFocus();
      return;
    }

    final due = DateTime(
      _date.year, _date.month, _date.day, _time.hour, _time.minute,
    );
    if (!_isEdit && due.isBefore(DateTime.now())) {
      await showInfoDialog(
        context,
        title: 'Tenggat sudah lewat',
        message: 'Pilih tanggal dan jam yang belum lewat.',
        buttonText: 'Ubah tenggat',
      );
      return;
    }

    Navigator.pop(
      context,
      TaskFormResult.saved(
        Task(
          id: widget.task?.id,
          title: title,
          description: _descCtrl.text.trim(),
          dueDate: due,
          category: _category,
          priority: _priority,
          isDone: widget.task?.isDone ?? false,
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus tugas ini?',
      message: '${widget.task!.title} akan dihapus permanen.',
    );
    if (ok && mounted) Navigator.pop(context, const TaskFormResult.deleted());
  }

  InputDecoration _decoration(String hint, {String? errorText}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.ash),
      errorText: errorText,
      counterText: '',
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.all(16),
      border: border(AppColors.cardBorder),
      enabledBorder: border(AppColors.cardBorder),
      focusedBorder: border(AppColors.heather),
      errorBorder: border(AppColors.brick),
      focusedErrorBorder: border(AppColors.brick),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
      );

  Widget _pickerBox(String text, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Text(text, style: const TextStyle(fontSize: 15)),
        ),
      );

  Color _priorityColor(Priority p) => switch (p) {
        Priority.tinggi => AppColors.brick,
        Priority.sedang => AppColors.amber,
        Priority.rendah => AppColors.verdigris,
      };

  Widget _chip(String label, bool selected, Color color, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: color,
      backgroundColor: AppColors.chip,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: AppColors.ink,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeText =
        '${_time.hour.toString().padLeft(2, '0')}.${_time.minute.toString().padLeft(2, '0')}';

    // GradientBackground sendiri supaya halaman ini tidak tembus pandang
    // saat transisi berpindah layar.
    return GradientBackground(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            _isEdit ? 'Edit tugas' : 'Tugas baru',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            if (_isEdit)
              IconButton(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: AppColors.brick,
                tooltip: 'Hapus',
              ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Judul'),
                TextField(
                  controller: _titleCtrl,
                  focusNode: _titleFocus,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoration(
                    'Contoh: Kerjakan laporan',
                    errorText: _titleError,
                  ),
                  onChanged: (_) {
                    if (_titleError != null) setState(() => _titleError = null);
                  },
                ),
                _label('Deskripsi'),
                TextField(
                  controller: _descCtrl,
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoration('Tambahkan catatan (opsional)'),
                ),
                _label('Tanggal dan jam'),
                Row(
                  children: [
                    Expanded(
                      child: _pickerBox(
                        DateFormat('d MMM yyyy', 'id_ID').format(_date),
                        _pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _pickerBox(timeText, _pickTime)),
                  ],
                ),
                _label('Kategori'),
                Wrap(
                  spacing: 8,
                  children: _categories
                      .map((c) => _chip(
                            c,
                            _category == c,
                            AppColors.heather,
                            () => setState(() => _category = c),
                          ))
                      .toList(),
                ),
                _label('Prioritas'),
                Wrap(
                  spacing: 8,
                  children: Priority.values
                      .map((p) => _chip(
                            p.name[0].toUpperCase() + p.name.substring(1),
                            _priority == p,
                            _priorityColor(p),
                            () => setState(() => _priority = p),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.heather,
                      foregroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Simpan tugas',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}