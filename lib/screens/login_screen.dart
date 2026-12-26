import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/admin/admin_dashboard_screen.dart';
import 'package:stok_gudang/screens/auth/register_screen.dart';
import 'package:stok_gudang/screens/home_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final rawUsername = _usernameController.text.trim();
    final user = GudangStore.instance.findUserByUsername(rawUsername);

    if (user == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Akun tidak ditemukan. Demo: kepala.gudang, budi.santoso, andi.rahmat, rina.gudang',
            ),
          ),
        );
      return;
    }

    GudangStore.instance.setActiveUser(user.idUser);

    final tujuan = user.role == UserRole.kepalaGudang
        ? AdminDashboardScreen(userName: user.nama)
        : HomeScreen(userName: user.nama, currentUserId: user.idUser);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => tujuan),
    );
  }

  void _onRegisterTapped() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenX,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.mobileMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildLoginCard(),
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
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surfaceHero,
            borderRadius: BorderRadius.circular(AppRadii.confirm),
            border: Border.all(color: AppColors.borderHairline),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            size: 28,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'Stok Gudang & Permintaan Barang',
          textAlign: TextAlign.center,
          style: AppTypography.headlineLg,
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            'Masuk untuk mengelola atau mengajukan inventaris',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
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
              label: 'Username',
              child: TextFormField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                style: AppTypography.bodySm,
                decoration: const InputDecoration(
                  hintText: 'Masukkan username staf',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Username wajib diisi';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            _LabeledField(
              label: 'Password',
              child: TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                style: AppTypography.bodySm,
                onFieldSubmitted: (_) => _submitLogin(),
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi',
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
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX + AppSpacing.xs),
            ElevatedButton(
              onPressed: _submitLogin,
              child: const Text('Masuk'),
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
          'Belum punya akun Staf? ',
          style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
        ),
        InkWell(
          onTap: _onRegisterTapped,
          borderRadius: BorderRadius.circular(6.0),
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            child: Text('Daftar Sekarang', style: AppTypography.cardTitle),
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