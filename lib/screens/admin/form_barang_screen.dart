import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/shared/barcode_scanner_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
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
  late final TextEditingController _satuanController;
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
    _daftarKategori = widget.kategoris ?? GudangStore.instance.kategoris;
    _daftarPemasok = widget.pemasoks ?? GudangStore.instance.pemasoks;
    _daftarBarang = widget.existingBarangs ?? GudangStore.instance.barangs;

    final awal = widget.barang;
    _kodeController = TextEditingController(text: awal?.kodeBarang ?? '');
    _namaController = TextEditingController(text: awal?.namaBarang ?? '');
    _satuanController = TextEditingController(
      text: awal != null
          ? GudangStore.instance.satuanBarang(awal.idBarang)
          : '',
    );
    _stokController = TextEditingController(
      text: awal != null ? '${awal.stok}' : '10',
    );
    _barcodeController = TextEditingController(text: awal?.kodeBarcode ?? '');

    if (awal != null &&
        _daftarKategori.any((k) => k.idKategori == awal.idKategori)) {
      _selectedKategoriId = awal.idKategori;
    } else if (_daftarKategori.isNotEmpty) {
      _selectedKategoriId = _daftarKategori.first.idKategori;
    }

    if (awal != null &&
        _daftarPemasok.any((p) => p.idPemasok == awal.idPemasok)) {
      _selectedPemasokId = awal.idPemasok;
    } else if (_daftarPemasok.isNotEmpty) {
      _selectedPemasokId = _daftarPemasok.first.idPemasok;
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _satuanController.dispose();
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

  void _ubahStok(int delta, FormFieldState<String> field) {
    final saatIni = int.tryParse(_stokController.text.trim()) ?? 0;
    final hasil = saatIni + delta;
    final teksBaru = '${hasil < 0 ? 0 : hasil}';
    setState(() {
      _stokController.text = teksBaru;
    });
    field.didChange(teksBaru);
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final idBarang = widget.barang?.idBarang ??
        'brg-${DateTime.now().millisecondsSinceEpoch}';
    final kode = _isEdit
        ? widget.barang!.kodeBarang
        : _kodeController.text.trim().toUpperCase();
    final nama = _namaController.text.trim();
    final satuan = _satuanController.text.trim();
    final stok = int.parse(_stokController.text.trim());
    final barcode = _barcodeController.text.trim();

    if (satuan.isNotEmpty) {
      GudangStore.instance.setSatuanBarang(idBarang, satuan);
    }

    final hasil = Barang(
      idBarang: idBarang,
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
                                label: 'Kode Barang',
                                wajib: !_isEdit,
                                child: _isEdit
                                    ? Container(
                                        height: 44,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.screenX,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.tile,
                                          ),
                                          border: Border.all(
                                            color: AppColors.borderHairline,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                widget.barang!.kodeBarang,
                                                style: AppTypography.bodySm
                                                    .copyWith(
                                                  color: AppColors.inkSecondary,
                                                  fontFeatures:
                                                      AppTypography.tabularNums,
                                                ),
                                              ),
                                            ),
                                            const Icon(
                                              Icons.lock_outline,
                                              size: 16,
                                              color: AppColors.inkSecondary,
                                            ),
                                          ],
                                        ),
                                      )
                                    : TextFormField(
                                        controller: _kodeController,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        textInputAction: TextInputAction.next,
                                        style: AppTypography.bodySm.copyWith(
                                          fontFeatures:
                                              AppTypography.tabularNums,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: 'Contoh: BRG-001',
                                        ),
                                        validator: (value) {
                                          final bersih = value?.trim() ?? '';
                                          if (bersih.isEmpty) {
                                            return 'Kode barang wajib diisi';
                                          }
                                          final duplikat = _daftarBarang.any(
                                            (item) =>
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
                                wajib: !_isEdit,
                                child: TextFormField(
                                  controller: _namaController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: AppTypography.bodySm,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan nama barang',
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
                                label: 'Satuan',
                                wajib: true,
                                child: TextFormField(
                                  controller: _satuanController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: AppTypography.bodySm,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: Pcs, Rim, Box, atau Unit',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Satuan barang wajib diisi';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.screenX),
                              _LabeledField(
                                label: 'Kategori',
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
                                              'Pilih kategori',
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
                                          terpilih?.namaPemasok ??
                                              'Pilih pemasok',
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
                                label: 'Jumlah Stok',
                                child: FormField<String>(
                                  initialValue: _stokController.text,
                                  validator: (value) {
                                    final angka = int.tryParse(
                                      _stokController.text.trim(),
                                    );
                                    if (angka == null) {
                                      return 'Masukkan angka stok yang valid';
                                    }
                                    if (angka < 0) {
                                      return 'Stok tidak boleh bernilai negatif';
                                    }
                                    return null;
                                  },
                                  builder: (field) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding:
                                              const EdgeInsets.all(AppSpacing.xs),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceInput,
                                            borderRadius: BorderRadius.circular(
                                              AppRadii.tile,
                                            ),
                                            border: Border.all(
                                              color: field.hasError
                                                  ? AppColors.statusRejectedText
                                                  : AppColors.borderHairline,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              _TombolStepper(
                                                icon: Icons.remove,
                                                tooltip: 'Kurangi stok',
                                                onTap: () =>
                                                    _ubahStok(-1, field),
                                              ),
                                              Expanded(
                                                child: TextField(
                                                  controller: _stokController,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  textAlign: TextAlign.center,
                                                  textInputAction:
                                                      TextInputAction.next,
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly,
                                                  ],
                                                  onChanged: field.didChange,
                                                  style: AppTypography
                                                      .headlineLg
                                                      .copyWith(
                                                    fontFeatures: AppTypography
                                                        .tabularNums,
                                                  ),
                                                  decoration:
                                                      const InputDecoration(
                                                    filled: false,
                                                    isDense: true,
                                                    contentPadding:
                                                        EdgeInsets.zero,
                                                    border: InputBorder.none,
                                                    enabledBorder:
                                                        InputBorder.none,
                                                    focusedBorder:
                                                        InputBorder.none,
                                                    errorBorder:
                                                        InputBorder.none,
                                                    focusedErrorBorder:
                                                        InputBorder.none,
                                                  ),
                                                ),
                                              ),
                                              _TombolStepper(
                                                icon: Icons.add,
                                                tooltip: 'Tambah stok',
                                                onTap: () =>
                                                    _ubahStok(1, field),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          field.errorText ??
                                              'Stok minimal 0 (tidak boleh bernilai negatif)',
                                          style: AppTypography.metaXs.copyWith(
                                            color: field.hasError
                                                ? AppColors.statusRejectedText
                                                : AppColors.inkSecondary,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.screenX),
                              _LabeledField(
                                label: 'Kode Barcode',
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _barcodeController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) => _simpan(),
                                        style: AppTypography.bodySm.copyWith(
                                          fontFeatures:
                                              AppTypography.tabularNums,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText:
                                              'Masukkan atau pindai barcode',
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
                                                item.kodeBarcode
                                                        .toLowerCase() ==
                                                    bersih.toLowerCase(),
                                          );
                                          if (duplikat) {
                                            return 'Kode barcode sudah terdaftar';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    InkWell(
                                      onTap: _pindaiBarcode,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.tile,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: AppColors.fab,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.tile,
                                              ),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color:
                                                      AppColors.ambientShadow,
                                                  blurRadius: 14,
                                                  offset: Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.qr_code_scanner,
                                              size: 20,
                                              color: AppColors.fabIcon,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          const Text(
                                            'Scan',
                                            style: AppTypography.badgeXs,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
                      _isEdit ? 'Simpan Perubahan' : 'Simpan Barang',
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
            _isEdit ? 'Ubah Data Barang' : 'Tambah Data Barang',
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
      color: AppColors.surfaceCard,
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
            width: 40,
            height: 40,
            child: Icon(icon, size: 18, color: AppColors.onSurface),
          ),
        ),
      ),
    );
  }
}