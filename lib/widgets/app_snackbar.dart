import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum AppSnackType { success, info, error }

void showAppSnackBar(
  BuildContext context,
  String message, {
  AppSnackType type = AppSnackType.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final (icon, color) = switch (type) {
    AppSnackType.success => (Icons.check_circle_rounded, AppColors.verdigris),
    AppSnackType.info => (Icons.delete_outline_rounded, AppColors.ash),
    AppSnackType.error => (Icons.error_rounded, AppColors.brick),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.plumSmoke,
        // margin kiri/kanan disisakan untuk roda navigasi dan tombol tambah
        margin: const EdgeInsets.fromLTRB(48, 0, 88, 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.mist),
              ),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: AppColors.heather,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}