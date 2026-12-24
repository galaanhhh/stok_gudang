import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/login_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Dialog konfirmasi keluar akun yang dapat digunakan ulang pada layar Staf & Kepala Gudang.
class LogoutDialog extends StatelessWidget {
  const LogoutDialog({
    super.key,
    required this.userName,
    this.onCancel,
    this.onConfirm,
  });

  final String userName;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  /// Menampilkan dialog konfirmasi keluar akun dan mengembalikan `true` jika pengguna mengonfirmasi.
  static Future<bool> show(
    BuildContext context, {
    required String userName,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.6),
      builder: (dialogContext) => LogoutDialog(
        userName: userName,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      ),
    );
    return result ?? false;
  }

  /// Menampilkan dialog konfirmasi dan mengarahkan ke [LoginScreen] bila pengguna memilih keluar.
  static Future<void> confirmAndLogout(
    BuildContext context, {
    required String userName,
  }) async {
    final shouldLogout = await show(context, userName: userName);
    if (shouldLogout && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      surfaceTintColor: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      title: const Text('Keluar Akun?', style: AppTypography.headlineLg),
      content: Text(
        'Anda akan keluar dari sesi $userName dan kembali ke halaman login.',
        style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      actions: [
        OutlinedButton(
          onPressed: onCancel ?? () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(96, 42),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(96, 42),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          child: const Text('Keluar'),
        ),
      ],
    );
  }
}
