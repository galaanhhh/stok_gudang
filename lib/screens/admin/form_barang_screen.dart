import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/shared/barcode_scanner_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class FormBarangScreen extends StatefulWidget {
  const FormBarangScreen({
    super.key,
    this.barang,
    this.kategoris,
    this.pemasoks,
    this.existingBarangs,
  });

  final Barang? barang;
  final List<Kategori>? kategoris;
  final List<Pemasok>? pemasoks;
  final List<Barang>? existingBarangs;

  @override
  State<FormBarangScreen> createState() => _FormBarangScreenState();
}

class _FormBarangScreenState extends State<FormBarangScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _kodeController;
  late final TextEditingController _namaController;
  late final TextEditingController _stokController;
  late final TextEditingController _barcodeController;

  late final List<Kategori> _daftarKategori;
  late final List<Pemasok> _daftarPemasok;
  late final List<Barang> _daftarBarang;

  String? _selectedKategoriId;
  String? _selectedPemasokId;

  bool get _isEdit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    _daftarKategori = widget.kategoris ?? DummyData.kategoris;
    _daftarPemasok = widget.pemasoks ?? DummyData.pemasoks;
    _daftarBarang = widget.existingBarangs ?? DummyData.barangs;

    final awal = widget.barang;
    _kodeController = TextEditingController(text: awal?.kodeBarang ?? '');
    _namaController = TextEditingController(text: awal?.namaBarang ?? '');
    _stokController = TextEditingController(
      text: awal != null ? '${awal.stok}' : '0',
    );
    _barcodeController = TextEditingController(text: awal?.kodeBarcode ?? '');

    if (awal != null &&
        _daftarKategori.any((k) => k.idKategori == awal.idKategori)) {
      _selectedKategoriId = awal.idKategori;
    }
    if (awal != null &&
        _daftarPemasok.any((p) => p.idPemasok == awal.idPemasok)) {
      _selectedPemasokId = awal.idPemasok;
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _stokController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Kategori? _cariKategori(String? idKategori) {
    if (idKategori == null) return null;
    for (final kategori in _daftarKategori) {
      if (kategori.idKategori == idKategori) return kategori;
    }
    return null;
  }

  Pemasok? _cariPemasok(String? idPemasok) {
    if (idPemasok == null) return null;
    for (final pemasok in _daftarPemasok) {
      if (pemasok.idPemasok == idPemasok) return pemasok;
    }
    return null;
  }

  Future<String?> _bukaPicker({
    required String judul,
    required List<({String id, String label, String sublabel})> opsi,
    required String? terpilih,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.confirm),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65,
              maxWidth: AppSpacing.mobileMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenX,
                AppSpacing.md,
                AppSpacing.screenX,
                AppSpacing.screenX,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderPill,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.screenX),
                  Row(
                    children: [
                      Expanded(
                        child: Text(judul, style: AppTypography.headlineLg),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        tooltip: 'Tutup',
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (opsi.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: const Text(
                        'Belum ada data pilihan yang tersedia.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySm,
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: opsi.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = opsi[index];
                          final aktif = item.id == terpilih;
                          return Material(
                            color: aktif
                                ? AppColors.surfaceHero
                                : AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.tile),
                              side: BorderSide(
                                color: aktif
                                    ? AppColors.fab
                                    : AppColors.borderHairline,
                              ),
                            ),
                            child: InkWell(
                              onTap: () =>
                                  Navigator.of(sheetContext).pop(item.id),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.tile),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.cardTitle,
                                          ),
                                          if (item.sublabel.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              item.sublabel,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.metaXs,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (aktif)
                                      const Icon(
                                        Icons.check_circle,
                                        size: 20,
                                        color: AppColors.fab,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pindaiBarcode() async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );
    if (!mounted || hasil == null || hasil.trim().isEmpty) return;
    setState(() {
      _barcodeController.text = hasil.trim();
    });
  }

  void _ubahStok(int delta) {
    final saatIni = int.tryParse(_stokController.text.trim()) ?? 0;
    final hasil = saatIni + delta;
    setState(() {
      _stokController.text = '${hasil < 0 ? 0 : hasil}';
    });
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final kode = _kodeController.text.trim().toUpperCase();
    final nama = _namaController.text.trim();
    final stok = int.parse(_stokController.text.trim());
    final barcode = _barcodeController.text.trim();

    final hasil = Barang(
      idBarang:
          widget.barang?.idBarang ?? 'brg-${DateTime.now().millisecondsSinceEpoch}',
      idKategori: _selectedKategoriId!,
      idPemasok: _selectedPemasokId!,
      kodeBarang: kode,
      namaBarang: nama,
      stok: stok,
      kodeBarcode: barcode,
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
                            label: 'Kode Barang (SKU)',
                            child: TextFormField(
                              controller: _kodeController,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              style: AppTypography.bodySm.copyWith(
                                fontFeatures: AppTypography.tabularNums,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Contoh: SKU-8841',
                              ),
                              validator: (value) {
                                final bersih = value?.trim() ?? '';
                                if (bersih.isEmpty) {
                                  return 'Kode barang wajib diisi';
                                }
                                final duplikat = _daftarBarang.any(
                                  (item) =>
                                      item.idBarang !=
                                          widget.barang?.idBarang &&
                                      item.kodeBarang.toLowerCase() ==
                                          bersih.toLowerCase(),
                                );
                                if (duplikat) {
                                  return 'Kode barang sudah digunakan';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: 'Nama Barang',
                            child: TextFormField(
                              controller: _namaController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              style: AppTypography.bodySm,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: Kertas Thermal 80mm',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nama barang wajib diisi';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: 'Kategori Barang',
                            child: FormField<String>(
                              initialValue: _selectedKategoriId,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Kategori wajib dipilih';
                                }
                                return null;
                              },
                              builder: (field) {
                                final terpilih = _cariKategori(field.value);
                                return InkWell(
                                  onTap: () async {
                                    final hasil = await _bukaPicker(
                                      judul: 'Pilih Kategori',
                                      terpilih: field.value,
                                      opsi: _daftarKategori
                                          .map(
                                            (k) => (
                                              id: k.idKategori,
                                              label: k.namaKategori,
                                              sublabel: '',
                                            ),
                                          )
                                          .toList(),
                                    );
                                    if (hasil == null || !mounted) return;
                                    setState(
                                      () => _selectedKategoriId = hasil,
                                    );
                                    field.didChange(hasil);
                                  },
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.tile),
                                  child: InputDecorator(
                                    isEmpty: false,
                                    decoration: InputDecoration(
                                      errorText: field.errorText,
                                      suffixIcon: const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 20,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                    child: Text(
                                      terpilih?.namaKategori ??
                                          'Pilih kategori barang',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm.copyWith(
                                        color: terpilih == null
                                            ? AppColors.inkMuted
                                            : AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: 'Pemasok',
                            child: FormField<String>(
                              initialValue: _selectedPemasokId,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Pemasok wajib dipilih';
                                }
                                return null;
                              },
                              builder: (field) {
                                final terpilih = _cariPemasok(field.value);
                                return InkWell(
                                  onTap: () async {
                                    final hasil = await _bukaPicker(
                                      judul: 'Pilih Pemasok',
                                      terpilih: field.value,
                                      opsi: _daftarPemasok
                                          .map(
                                            (p) => (
                                              id: p.idPemasok,
                                              label: p.namaPemasok,
                                              sublabel: p.kontakPemasok,
                                            ),
                                          )
                                          .toList(),
                                    );
                                    if (hasil == null || !mounted) return;
                                    setState(
                                      () => _selectedPemasokId = hasil,
                                    );
                                    field.didChange(hasil);
                                  },
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.tile),
                                  child: InputDecorator(
                                    isEmpty: false,
                                    decoration: InputDecoration(
                                      errorText: field.errorText,
                                      suffixIcon: const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 20,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                    child: Text(
                                      terpilih?.namaPemasok ?? 'Pilih pemasok',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm.copyWith(
                                        color: terpilih == null
                                            ? AppColors.inkMuted
                                            : AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: _isEdit ? 'Jumlah Stok' : 'Stok Awal',
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _TombolStepper(
                                  icon: Icons.remove,
                                  tooltip: 'Kurangi stok',
                                  onTap: () => _ubahStok(-1),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: TextFormField(
                                    controller: _stokController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: AppTypography.metricValue,
                                    decoration: const InputDecoration(
                                      hintText: '0',
                                    ),
                                    validator: (value) {
                                      final angka =
                                          int.tryParse(value?.trim() ?? '');
                                      if (angka == null) {
                                        return 'Masukkan angka stok yang valid';
                                      }
                                      if (angka < 0) {
                                        return 'Stok tidak boleh negatif';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                _TombolStepper(
                                  icon: Icons.add,
                                  tooltip: 'Tambah stok',
                                  onTap: () => _ubahStok(1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          _LabeledField(
                            label: 'Kode Barcode',
                            child: TextFormField(
                              controller: _barcodeController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _simpan(),
                              style: AppTypography.bodySm.copyWith(
                                fontFeatures: AppTypography.tabularNums,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Contoh: 8991002088411',
                                suffixIcon: IconButton(
                                  onPressed: _pindaiBarcode,
                                  tooltip: 'Pindai barcode',
                                  icon: const Icon(
                                    Icons.qr_code_scanner,
                                    size: 20,
                                    color: AppColors.fab,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final bersih = value?.trim() ?? '';
                                if (bersih.isEmpty) {
                                  return 'Kode barcode wajib diisi';
                                }
                                final duplikat = _daftarBarang.any(
                                  (item) =>
                                      item.idBarang !=
                                          widget.barang?.idBarang &&
                                      item.kodeBarcode.toLowerCase() ==
                                          bersih.toLowerCase(),
                                );
                                if (duplikat) {
                                  return 'Kode barcode sudah terdaftar';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ElevatedButton(
                            onPressed: _simpan,
                            child: Text(
                              _isEdit ? 'Simpan Perubahan' : 'Simpan Barang',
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
                  _isEdit ? 'Edit Barang' : 'Tambah Barang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
                const SizedBox(height: 2),
                Text(
                  _isEdit
                      ? 'Perbarui detail SKU, stok, dan barcode barang.'
                      : 'Lengkapi data master barang baru gudang.',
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

class _TombolStepper extends StatelessWidget {
  const _TombolStepper({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.tile),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: AppColors.onSurface),
          ),
        ),
      ),
    );
  }
}