import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../config/app_info.dart';
import '../data/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/fun_dialog.dart';
import '../widgets/drop_in.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? get _user => FirebaseAuth.instance.currentUser;

  Future<void> _editName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: _user?.displayName ?? ''),
    );
    if (newName == null || !mounted) return;

    try {
      final user = _user!;
      await user.updateDisplayName(newName);
      await user.reload();
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({'username': newName}, SetOptions(merge: true));
      } catch (_) {}
      if (!mounted) return;
      setState(() {});
      showAppSnackBar(context, 'Username diperbarui');
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'Gagal memperbarui username',
          type: AppSnackType.error);
    }
  }

  Future<void> _resetPassword() async {
    final email = _user?.email;
    if (email == null) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      showAppSnackBar(context, 'Link reset password dikirim ke $email');
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'Gagal mengirim email reset',
          type: AppSnackType.error);
    }
  }

    Future<void> _logout() async {
    final ok = await showFunDialog(
      context,
      icon: Icons.logout_rounded,
      title: 'Keluar dari akun?',
      message: 'Kamu bisa masuk lagi kapan saja dengan email dan password.',
      confirmLabel: 'Keluar',
    );
    if (ok == true) await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final name = (user?.displayName?.isNotEmpty ?? false)
        ? user!.displayName!
        : 'Pengguna';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 24, 24, 0),
          child: DropListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              const Text(
                'Profil',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.heather,
                  child: Text(
                    name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  user?.email ?? '',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 32),
              _Tile(
                icon: Icons.edit_rounded,
                label: 'Ubah username',
                onTap: _editName,
              ),
              _Tile(
                icon: Icons.lock_reset_rounded,
                label: 'Reset password lewat email',
                onTap: _resetPassword,
              ),
              _Tile(
                icon: Icons.info_outline_rounded,
                label: 'Tentang aplikasi',
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: kAppName,
                  applicationVersion: '1.0.0',
                  children: const [Text(kAppTagline)],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.ink),
                const SizedBox(width: 12),
                Expanded(child: Text(label)),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String initial;
  const _NameDialog({required this.initial});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c =
      TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final s = _c.text.trim();
    if (s.length < 3) {
      setState(() => _error = 'Minimal 3 karakter');
      return;
    }
    if (s.contains(' ')) {
      setState(() => _error = 'Tidak boleh pakai spasi');
      return;
    }
    Navigator.pop(context, s);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah username'),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(labelText: 'Username', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}