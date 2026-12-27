import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/home_screen.dart';
import 'package:stok_gudang/screens/login_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _divisiController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _passwordText = '';
  String _confirmPasswordText = '';

  @override
  void dispose() {
    _namaController.dispose();
    _divisiController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isPasswordPolicyMet {
    final hasMinLength = _passwordText.length >= 8;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(_passwordText);
    final hasDigit = RegExp(r'\d').hasMatch(_passwordText);
    return hasMinLength && hasLetter && hasDigit;
  }

  bool get _isConfirmMatched =>
      _confirmPasswordText.isNotEmpty && _confirmPasswordText == _passwordText;

  void _navigateBackToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _submitRegistration() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final nama = _namaController.text.trim();
    final divisi = _divisiController.text.trim();
    final username = _usernameController.text.trim();
    final newUser = GudangStore.instance.registerStaf(
      nama: nama,
      username: username,
      divisi: divisi.isEmpty ? null : divisi,
    );
    GudangStore.instance.setActiveUser(newUser.idUser);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Akun Staf untuk ${newUser.nama} berhasil dibuat.'),
        ),
      );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(
          userName: newUser.nama,
          currentUserId: newUser.idUser,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileMaxWidth,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenX,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildFormCard(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Material(
          color: AppColors.surfaceCard,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.borderHairline),
          ),
          child: InkWell(
            onTap: _navigateBackToLogin,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.onSurface,
                semanticLabel: 'Kembali ke Halaman Login',
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        const Expanded(
          child: Text(
            'Daftar Akun Staf',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineLg,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LabeledField(
              label: 'Nama Lengkap',
              child: TextFormField(
                controller: _namaController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                style: AppTypography.bodySm,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Rina Wijaya',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama lengkap wajib diisi';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            _LabeledField(
              label: 'Divisi / Unit',
              child: TextFormField(
                controller: _divisiController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.bodySm,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Operasional, Logistik, atau Umum',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Divisi wajib diisi';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            _LabeledField(
              label: 'Username',
              child: TextFormField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newUsername],
                style: AppTypography.bodySm,
                decoration: const InputDecoration(
                  hintText: 'Contoh: rina.gudang',
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Username wajib diisi';
                  }
                  if (trimmed.contains(' ')) {
                    return 'Username tidak boleh mengandung spasi';
                  }
                  final isTaken = GudangStore.instance.users.any(
                    (user) =>
                        user.username.toLowerCase() == trimmed.toLowerCase(),
                  );
                  if (isTaken) {
                    return 'Username sudah terdaftar, gunakan yang lain';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            _LabeledField(
              label: 'Password',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    style: AppTypography.bodySm,
                    onChanged: (value) {
                      setState(() {
                        _passwordText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Buat kata sandi',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        tooltip: _obscurePassword
                            ? 'Lihat sandi'
                            : 'Sembunyikan sandi',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi wajib diisi';
                      }
                      if (value.length < 8 ||
                          !RegExp(r'[A-Za-z]').hasMatch(value) ||
                          !RegExp(r'\d').hasMatch(value)) {
                        return 'Gunakan minimal 8 karakter dengan huruf dan angka';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _PasswordHintRow(
                    isEmpty: _passwordText.isEmpty,
                    isValid: _isPasswordPolicyMet,
                    text: 'Minimal 8 karakter dengan huruf dan angka',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            _LabeledField(
              label: 'Konfirmasi Password',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    style: AppTypography.bodySm,
                    onChanged: (value) {
                      setState(() {
                        _confirmPasswordText = value;
                      });
                    },
                    onFieldSubmitted: (_) => _submitRegistration(),
                    decoration: InputDecoration(
                      hintText: 'Ulangi kata sandi',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                        tooltip: _obscureConfirmPassword
                            ? 'Lihat konfirmasi sandi'
                            : 'Sembunyikan konfirmasi sandi',
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Konfirmasi kata sandi wajib diisi';
                      }
                      if (value != _passwordController.text) {
                        return 'Konfirmasi kata sandi tidak sama';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Pastikan kedua kata sandi sama persis',
                    style: AppTypography.metaXs.copyWith(
                      color: _confirmPasswordText.isEmpty
                          ? AppColors.inkSecondary
                          : (_isConfirmMatched
                                ? AppColors.statusReceivedText
                                : AppColors.statusRejectedText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.screenX + AppSpacing.xs),
            ElevatedButton(
              onPressed: _submitRegistration,
              child: const Text('Buat Akun Staf'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
        ),
        InkWell(
          onTap: _navigateBackToLogin,
          borderRadius: BorderRadius.circular(6.0),
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            child: Text('Masuk di sini', style: AppTypography.cardTitle),
          ),
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bodySm),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}

class _PasswordHintRow extends StatelessWidget {
  const _PasswordHintRow({
    required this.isEmpty,
    required this.isValid,
    required this.text,
  });

  final bool isEmpty;
  final bool isValid;
  final String text;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    if (isEmpty) {
      color = AppColors.statusReceivedText;
      icon = Icons.check_circle_outline;
    } else if (isValid) {
      color = AppColors.statusReceivedText;
      icon = Icons.check_circle;
    } else {
      color = AppColors.statusRejectedText;
      icon = Icons.error_outline;
    }

    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: AppTypography.metaXs.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}