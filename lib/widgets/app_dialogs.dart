import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Dialog informasi dengan satu tombol (dipakai untuk pesan validasi).
Future<void> showInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String buttonText = 'Oke',
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _AppDialog(
      icon: Icons.priority_high_rounded,
      iconColor: AppColors.brick,
      title: title,
      message: message,
      actions: [
        Expanded(
          child: FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: _filled(AppColors.heather),
            child: Text(buttonText),
          ),
        ),
      ],
    ),
  );
}

/// Dialog konfirmasi (batal / lanjut). Mengembalikan true kalau dikonfirmasi.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Hapus',
  String cancelText = 'Batal',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _AppDialog(
      icon: Icons.delete_outline_rounded,
      iconColor: AppColors.brick,
      title: title,
      message: message,
      actions: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.mist,
              side: const BorderSide(color: AppColors.ash),
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(cancelText),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: _filled(AppColors.brick),
            child: Text(confirmText),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

ButtonStyle _filled(Color color) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: AppColors.ink,
      minimumSize: const Size.fromHeight(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

class _AppDialog extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final List<Widget> actions;

  const _AppDialog({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.plumSmoke,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: iconColor,
              child: Icon(icon, size: 20, color: AppColors.ink),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.mist,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 14, color: AppColors.ash),
            ),
            const SizedBox(height: 24),
            Row(children: actions),
          ],
        ),
      ),
    );
  }
}