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
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth,
          ),
          child: Column(
            children: [
              _buildHeader(topInset),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenX),
                  child: Container(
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
                            label: 'Nama Pemasok',
                            child: TextFormField(
                              controller: _namaController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              style: AppTypography.bodySm,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: PT Sinar Kertas Nusantara',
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
                            label: 'Kontak / Nomor Telepon',
                            child: TextFormField(
                              controller: _kontakController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              style: AppTypography.bodySm.copyWith(
                                fontFeatures: AppTypography.tabularNums,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Contoh: 021-5541-8890',
                                prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  size: 18,
                                  color: AppColors.inkSecondary,
                                ),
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
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: 'Alamat Lengkap',
                            child: TextFormField(
                              controller: _alamatController,
                              minLines: 3,
                              maxLines: 4,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              style: AppTypography.bodySm,
                              decoration: const InputDecoration(
                                hintText:
                                    'Contoh: Jl. Industri Raya No. 18, Bekasi',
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
                          const SizedBox(height: AppSpacing.xl),
                          ElevatedButton(
                            onPressed: _simpan,
                            child: Text(
                              _isEdit ? 'Simpan Perubahan' : 'Simpan Pemasok',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                            ),
                            child: const Text('Batal'),
                          ),
                        ],
                      ),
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

  Widget _buildHeader(double topInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        topInset + AppSpacing.md,
        AppSpacing.screenX,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHero,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      child: Row(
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
                width: 36,
                height: 36,
                child: Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEdit ? 'Edit Pemasok' : 'Tambah Pemasok',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
                const SizedBox(height: 2),
                Text(
                  _isEdit
                      ? 'Perbarui identitas, kontak, dan alamat pemasok.'
                      : 'Tambahkan mitra pemasok barang gudang baru.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metaXs,
                ),
              ],
            ),
          ),
        ],
      ),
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