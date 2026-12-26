import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class FormPemasokScreen extends StatefulWidget {
  const FormPemasokScreen({
    super.key,
    this.pemasok,
    this.existingPemasoks,
  });

  final Pemasok? pemasok;
  final List<Pemasok>? existingPemasoks;

  @override
  State<FormPemasokScreen> createState() => _FormPemasokScreenState();
}

class _FormPemasokScreenState extends State<FormPemasokScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _kontakController;
  late final TextEditingController _alamatController;
  late final List<Pemasok> _daftarPemasok;

  bool get _isEdit => widget.pemasok != null;

  @override
  void initState() {
    super.initState();
    _daftarPemasok = widget.existingPemasoks ?? DummyData.pemasoks;

    final awal = widget.pemasok;
    _namaController = TextEditingController(text: awal?.namaPemasok ?? '');
    _kontakController = TextEditingController(text: awal?.kontakPemasok ?? '');
    _alamatController = TextEditingController(text: awal?.alamatPemasok ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kontakController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final hasil = Pemasok(
      idPemasok: widget.pemasok?.idPemasok ??
          'sup-${DateTime.now().millisecondsSinceEpoch}',
      namaPemasok: _namaController.text.trim(),
      kontakPemasok: _kontakController.text.trim(),
      alamatPemasok: _alamatController.text.trim(),
    );

    Navigator.of(context).pop(hasil);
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
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenX,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.screenX),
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
                                label: 'Nama Pemasok',
                                wajib: !_isEdit,
                                child: TextFormField(
                                  controller: _namaController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: AppTypography.bodySm,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Masukkan nama perusahaan atau pemasok',
                                  ),
                                  validator: (value) {
                                    final bersih = value?.trim() ?? '';
                                    if (bersih.isEmpty) {
                                      return 'Nama pemasok wajib diisi';
                                    }
                                    final duplikat = _daftarPemasok.any(
                                      (item) =>
                                          item.idPemasok !=
                                              widget.pemasok?.idPemasok &&
                                          item.namaPemasok.toLowerCase() ==
                                              bersih.toLowerCase(),
                                    );
                                    if (duplikat) {
                                      return 'Nama pemasok sudah terdaftar';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.screenX),
                              _LabeledField(
                                label: 'Kontak Pemasok',
                                wajib: !_isEdit,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextFormField(
                                      controller: _kontakController,
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.next,
                                      style: AppTypography.bodySm.copyWith(
                                        fontFeatures: AppTypography.tabularNums,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: 'Contoh: 081234567890',
                                      ),
                                      validator: (value) {
                                        final bersih = value?.trim() ?? '';
                                        if (bersih.isEmpty) {
                                          return 'Kontak pemasok wajib diisi';
                                        }
                                        if (bersih.length < 6 ||
                                            !RegExp(r'\d').hasMatch(bersih)) {
                                          return 'Masukkan nomor kontak yang valid';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Masukkan nomor telepon aktif',
                                      style: AppTypography.metaXs.copyWith(
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.screenX),
                              _LabeledField(
                                label: 'Alamat Pemasok',
                                wajib: !_isEdit,
                                child: TextFormField(
                                  controller: _alamatController,
                                  minLines: 3,
                                  maxLines: 4,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  textInputAction: TextInputAction.done,
                                  style: AppTypography.bodySm,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Masukkan alamat lengkap pemasok',
                                    contentPadding:
                                        EdgeInsets.all(AppSpacing.md),
                                  ),
                                  validator: (value) {
                                    final bersih = value?.trim() ?? '';
                                    if (bersih.isEmpty) {
                                      return 'Alamat pemasok wajib diisi';
                                    }
                                    if (bersih.length < 5) {
                                      return 'Alamat terlalu singkat';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    onPressed: _simpan,
                    child: Text(
                      _isEdit ? 'Simpan Perubahan' : 'Simpan Pemasok',
                    ),
                  ),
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
            onTap: () => Navigator.of(context).pop(),
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            _isEdit ? 'Ubah Data Pemasok' : 'Tambah Pemasok',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineLg,
          ),
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.wajib = false,
  });

  final String label;
  final Widget child;
  final bool wajib;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppTypography.bodySm),
            if (wajib)
              Text(
                ' *',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.statusRejectedText,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}