import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/admin/form_barang_screen.dart';
import 'package:stok_gudang/screens/admin/form_pemasok_screen.dart';
import 'package:stok_gudang/screens/shared/barcode_scanner_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class DaftarBarangAdminScreen extends StatefulWidget {
  const DaftarBarangAdminScreen({
    super.key,
    this.initialBarangs,
    this.initialKategoris,
    this.initialPemasoks,
    this.onBarangsChanged,
    this.onKategorisChanged,
    this.onPemasoksChanged,
  });

  final List<Barang>? initialBarangs;
  final List<Kategori>? initialKategoris;
  final List<Pemasok>? initialPemasoks;
  final ValueChanged<List<Barang>>? onBarangsChanged;
  final ValueChanged<List<Kategori>>? onKategorisChanged;
  final ValueChanged<List<Pemasok>>? onPemasoksChanged;

  @override
  State<DaftarBarangAdminScreen> createState() =>
      _DaftarBarangAdminScreenState();
}

class _DaftarBarangAdminScreenState extends State<DaftarBarangAdminScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late List<Barang> _barangs;
  late List<Kategori> _kategoris;
  late List<Pemasok> _pemasoks;

  int _activeTabIndex = 0;
  String? _selectedKategoriId;

  @override
  void initState() {
    super.initState();
    _barangs = List<Barang>.from(widget.initialBarangs ?? DummyData.barangs);
    _kategoris =
        List<Kategori>.from(widget.initialKategoris ?? DummyData.kategoris);
    _pemasoks = List<Pemasok>.from(widget.initialPemasoks ?? DummyData.pemasoks);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<Barang> get _barangTerfilter {
    final query = _searchController.text.trim().toLowerCase();
    return _barangs.where((barang) {
      if (_selectedKategoriId != null &&
          barang.idKategori != _selectedKategoriId) {
        return false;
      }
      if (query.isEmpty) return true;
      final namaKategori = _namaKategori(barang.idKategori).toLowerCase();
      final namaPemasok = _namaPemasok(barang.idPemasok).toLowerCase();
      return barang.namaBarang.toLowerCase().contains(query) ||
          barang.kodeBarang.toLowerCase().contains(query) ||
          barang.kodeBarcode.toLowerCase().contains(query) ||
          namaKategori.contains(query) ||
          namaPemasok.contains(query);
    }).toList();
  }

  String _namaKategori(String idKategori) {
    for (final kategori in _kategoris) {
      if (kategori.idKategori == idKategori) {
        return kategori.namaKategori;
      }
    }
    return 'Tanpa Kategori';
  }

  String _namaPemasok(String idPemasok) {
    for (final pemasok in _pemasoks) {
      if (pemasok.idPemasok == idPemasok) {
        return pemasok.namaPemasok;
      }
    }
    return 'Tanpa Pemasok';
  }

  String _kategoriDominanPemasok(String idPemasok) {
    for (final barang in _barangs) {
      if (barang.idPemasok == idPemasok) {
        return _namaKategori(barang.idKategori);
      }
    }
    return 'Umum';
  }

  int _hitungSkuPemasok(String idPemasok) {
    return _barangs.where((b) => b.idPemasok == idPemasok).length;
  }

  IconData _ikonBarang(Barang barang) {
    final gabungan =
        '${barang.namaBarang} ${_namaKategori(barang.idKategori)}'.toLowerCase();
    if (gabungan.contains('scanner') ||
        gabungan.contains('stiker') ||
        gabungan.contains('label') ||
        gabungan.contains('barcode')) {
      return Icons.qr_code_scanner;
    }
    if (gabungan.contains('thermal') || gabungan.contains('receipt')) {
      return Icons.receipt_long_outlined;
    }
    if (gabungan.contains('kertas') ||
        gabungan.contains('spidol') ||
        gabungan.contains('atk')) {
      return Icons.description_outlined;
    }
    if (gabungan.contains('lakban') || gabungan.contains('bubble')) {
      return Icons.inventory_outlined;
    }
    if (gabungan.contains('sarung') || gabungan.contains('keselamatan')) {
      return Icons.health_and_safety_outlined;
    }
    return Icons.inventory_2_outlined;
  }

  IconData _ikonPemasok(Pemasok pemasok) {
    final lower = pemasok.namaPemasok.toLowerCase();
    if (lower.startsWith('pt ') || lower.startsWith('pt.')) {
      return Icons.local_shipping_outlined;
    }
    if (lower.contains('kemas') || lower.contains('packing')) {
      return Icons.inventory_2_outlined;
    }
    return Icons.storefront_outlined;
  }

  (Color, Color) _warnaBadgeKategori(String namaKategori) {
    final lower = namaKategori.toLowerCase();
    if (lower.contains('atk') || lower.contains('kertas')) {
      return (AppColors.statusPendingBg, AppColors.statusPendingText);
    }
    if (lower.contains('kemasan') || lower.contains('packing')) {
      return (AppColors.statusReceivedBg, AppColors.statusReceivedText);
    }
    if (lower.contains('elektronik') ||
        lower.contains('label') ||
        lower.contains('barcode')) {
      return (AppColors.statusApprovedBg, AppColors.statusApprovedText);
    }
    return (AppColors.avatarBg, AppColors.onAvatar);
  }

  void _beritahuPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _kirimPerubahanBarang() {
    widget.onBarangsChanged?.call(List<Barang>.unmodifiable(_barangs));
  }

  void _kirimPerubahanKategori() {
    widget.onKategorisChanged?.call(List<Kategori>.unmodifiable(_kategoris));
  }

  void _kirimPerubahanPemasok() {
    widget.onPemasoksChanged?.call(List<Pemasok>.unmodifiable(_pemasoks));
  }

  Future<void> _pindaiBarcodePencarian() async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );
    if (!mounted || hasil == null || hasil.trim().isEmpty) return;

    final kode = hasil.trim();
    final cocok = _barangs.any(
      (b) => b.kodeBarcode.toLowerCase() == kode.toLowerCase(),
    );

    if (!cocok) {
      await _tampilkanBarcodeTidakDitemukan(kode);
      return;
    }

    setState(() {
      _selectedKategoriId = null;
      _searchController.text = kode;
    });
  }

  Future<void> _tampilkanBarcodeTidakDitemukan(String kode) async {
    final pindaiUlang = await showModalBottomSheet<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.72),
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.confirm + 4),
        ),
        side: BorderSide(color: AppColors.borderHairline),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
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
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.statusRejectedBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 28,
                        color: AppColors.statusRejectedText,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Barang Tidak Terdaftar',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineLg,
                  ),
                  const SizedBox(height: AppSpacing.screenX),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.tile),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Kode Terbaca: $kode',
                          textAlign: TextAlign.center,
                          style: AppTypography.cardTitle.copyWith(
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Kode barcode tersebut belum terdaftar di sistem gudang.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.screenX),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(true),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            textStyle: AppTypography.cardTitle,
                          ),
                          child: const Text('Pindai Ulang'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gap),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(false),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          child: const Text('Cari Manual'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (pindaiUlang == true) {
      await _pindaiBarcodePencarian();
    } else if (pindaiUlang == false) {
      _searchFocusNode.requestFocus();
    }
  }

  Future<void> _bukaFormTambahBarang() async {
    if (_kategoris.isEmpty) {
      _beritahuPesan('Tambahkan minimal satu kategori terlebih dahulu.');
      await _bukaSheetKategori();
      return;
    }
    if (_pemasoks.isEmpty) {
      _beritahuPesan('Tambahkan data pemasok terlebih dahulu.');
      setState(() => _activeTabIndex = 1);
      return;
    }

    final hasil = await Navigator.of(context).push<Barang>(
      MaterialPageRoute<Barang>(
        builder: (_) => FormBarangScreen(
          kategoris: _kategoris,
          pemasoks: _pemasoks,
          existingBarangs: _barangs,
        ),
      ),
    );
    if (!mounted || hasil == null) return;

    setState(() {
      _barangs.insert(0, hasil);
    });
    _kirimPerubahanBarang();
    _beritahuPesan('Barang ${hasil.namaBarang} berhasil ditambahkan.');
  }

  Future<void> _bukaFormEditBarang(Barang barang) async {
    final hasil = await Navigator.of(context).push<Barang>(
      MaterialPageRoute<Barang>(
        builder: (_) => FormBarangScreen(
          barang: barang,
          kategoris: _kategoris,
          pemasoks: _pemasoks,
          existingBarangs: _barangs,
        ),
      ),
    );
    if (!mounted || hasil == null) return;

    final index = _barangs.indexWhere((item) => item.idBarang == hasil.idBarang);
    if (index == -1) return;

    setState(() {
      _barangs[index] = hasil;
    });
    _kirimPerubahanBarang();
    _beritahuPesan('Barang ${hasil.namaBarang} berhasil diperbarui.');
  }

  Future<void> _bukaFormTambahPemasok() async {
    final hasil = await Navigator.of(context).push<Pemasok>(
      MaterialPageRoute<Pemasok>(
        builder: (_) => FormPemasokScreen(existingPemasoks: _pemasoks),
      ),
    );
    if (!mounted || hasil == null) return;

    setState(() {
      _pemasoks.insert(0, hasil);
    });
    _kirimPerubahanPemasok();
    _beritahuPesan('Pemasok ${hasil.namaPemasok} berhasil ditambahkan.');
  }

  Future<void> _bukaFormEditPemasok(Pemasok pemasok) async {
    final hasil = await Navigator.of(context).push<Pemasok>(
      MaterialPageRoute<Pemasok>(
        builder: (_) => FormPemasokScreen(
          pemasok: pemasok,
          existingPemasoks: _pemasoks,
        ),
      ),
    );
    if (!mounted || hasil == null) return;

    final index =
        _pemasoks.indexWhere((item) => item.idPemasok == hasil.idPemasok);
    if (index == -1) return;

    setState(() {
      _pemasoks[index] = hasil;
    });
    _kirimPerubahanPemasok();
    _beritahuPesan('Pemasok ${hasil.namaPemasok} berhasil diperbarui.');
  }

  Future<void> _konfirmasiHapusBarang(Barang barang) async {
    final hapus = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.8),
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.surfaceCard,
        surfaceTintColor: AppColors.surfaceCard,
        insetPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.confirm),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth - 32,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.statusRejectedBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    size: 24,
                    color: AppColors.statusRejectedText,
                  ),
                ),
                const SizedBox(height: AppSpacing.screenX),
                const Text(
                  'Hapus Data Master?',
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineLg,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Data yang sudah dihapus tidak dapat dikembalikan lagi. Pastikan item ini tidak sedang terhubung dengan transaksi aktif.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.screenX),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.tile),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  child: Text(
                    '${barang.namaBarang} • ${barang.kodeBarang}',
                    textAlign: TextAlign.center,
                    style: AppTypography.cardTitle.copyWith(
                      fontFeatures: AppTypography.tabularNums,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.screenX),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(dialogContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          textStyle: AppTypography.cardTitle,
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gap),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.statusRejectedText,
                          foregroundColor: AppColors.onPrimary,
                          minimumSize: const Size(0, 44),
                        ),
                        child: const Text('Ya, Hapus'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (hapus != true || !mounted) return;

    setState(() {
      _barangs.removeWhere((item) => item.idBarang == barang.idBarang);
    });
    _kirimPerubahanBarang();
    _beritahuPesan('Barang ${barang.namaBarang} berhasil dihapus.');
  }

  Future<void> _bukaSheetKategori() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.confirm),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> tambahKategori() async {
              final namaBaru = await showDialog<String>(
                context: sheetContext,
                barrierColor: AppColors.scrim.withValues(alpha: 0.72),
                builder: (_) => _KategoriFormDialog(
                  judul: 'Tambah Kategori',
                  namaTerpakai: _kategoris
                      .map((k) => k.namaKategori.toLowerCase())
                      .toList(),
                ),
              );
              if (namaBaru == null || !mounted) return;
              final kategoriBaru = Kategori(
                idKategori: 'kat-${DateTime.now().millisecondsSinceEpoch}',
                namaKategori: namaBaru,
              );
              setState(() {
                _kategoris.add(kategoriBaru);
              });
              setSheetState(() {});
              _kirimPerubahanKategori();
              _beritahuPesan('Kategori $namaBaru berhasil ditambahkan.');
            }

            Future<void> editKategori(Kategori kategori) async {
              final namaBaru = await showDialog<String>(
                context: sheetContext,
                barrierColor: AppColors.scrim.withValues(alpha: 0.72),
                builder: (_) => _KategoriFormDialog(
                  judul: 'Edit Kategori',
                  nilaiAwal: kategori.namaKategori,
                  namaTerpakai: _kategoris
                      .where((k) => k.idKategori != kategori.idKategori)
                      .map((k) => k.namaKategori.toLowerCase())
                      .toList(),
                ),
              );
              if (namaBaru == null || !mounted) return;
              final index = _kategoris.indexWhere(
                (item) => item.idKategori == kategori.idKategori,
              );
              if (index == -1) return;
              setState(() {
                _kategoris[index] = kategori.copyWith(namaKategori: namaBaru);
              });
              setSheetState(() {});
              _kirimPerubahanKategori();
              _beritahuPesan('Kategori berhasil diperbarui menjadi $namaBaru.');
            }

            Future<void> hapusKategori(Kategori kategori) async {
              final jumlahDipakai = _barangs
                  .where((barang) => barang.idKategori == kategori.idKategori)
                  .length;
              if (jumlahDipakai > 0) {
                await showDialog<void>(
                  context: sheetContext,
                  barrierColor: AppColors.scrim.withValues(alpha: 0.72),
                  builder: (dialogContext) => Dialog(
                    backgroundColor: AppColors.surfaceCard,
                    surfaceTintColor: AppColors.surfaceCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.confirm),
                      side: const BorderSide(color: AppColors.borderHairline),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.statusPendingBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.info_outline,
                              size: 24,
                              color: AppColors.statusPendingText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          const Text(
                            'Tidak Dapat Dihapus',
                            textAlign: TextAlign.center,
                            style: AppTypography.headlineLg,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Kategori ${kategori.namaKategori} masih digunakan oleh $jumlahDipakai barang. Pindahkan atau hapus barang terkait terlebih dahulu.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.screenX),
                          ElevatedButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Mengerti'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
                return;
              }

              final konfirmasi = await showDialog<bool>(
                context: sheetContext,
                barrierColor: AppColors.scrim.withValues(alpha: 0.8),
                builder: (dialogContext) => Dialog(
                  backgroundColor: AppColors.surfaceCard,
                  surfaceTintColor: AppColors.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.confirm),
                    side: const BorderSide(color: AppColors.borderHairline),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.statusRejectedBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            size: 24,
                            color: AppColors.statusRejectedText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.screenX),
                        const Text(
                          'Hapus Kategori?',
                          textAlign: TextAlign.center,
                          style: AppTypography.headlineLg,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Kategori ${kategori.namaKategori} akan dihapus permanen.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.screenX),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  textStyle: AppTypography.cardTitle,
                                ),
                                child: const Text('Batal'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gap),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.statusRejectedText,
                                  foregroundColor: AppColors.onPrimary,
                                  minimumSize: const Size(0, 44),
                                ),
                                child: const Text('Ya, Hapus'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );

              if (konfirmasi != true || !mounted) return;

              setState(() {
                _kategoris.removeWhere(
                  (item) => item.idKategori == kategori.idKategori,
                );
                if (_selectedKategoriId == kategori.idKategori) {
                  _selectedKategoriId = null;
                }
              });
              setSheetState(() {});
              _kirimPerubahanKategori();
              _beritahuPesan(
                'Kategori ${kategori.namaKategori} berhasil dihapus.',
              );
            }

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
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
                          const Expanded(
                            child: Text(
                              'Kelola Kategori',
                              style: AppTypography.headlineLg,
                            ),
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
                      Text(
                        '${_kategoris.length} kategori terdaftar',
                        style: AppTypography.metaXs.copyWith(
                          fontFeatures: AppTypography.tabularNums,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_kategoris.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadii.card),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: const Text(
                            'Belum ada kategori barang.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm,
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: _kategoris.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final kategori = _kategoris[index];
                              final jumlahBarang = _barangs
                                  .where(
                                    (b) => b.idKategori == kategori.idKategori,
                                  )
                                  .length;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.tile),
                                  border: Border.all(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceHero,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.tile,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.category_outlined,
                                        size: 18,
                                        color: AppColors.onAvatar,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            kategori.namaKategori,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.cardTitle,
                                          ),
                                          Text(
                                            '$jumlahBarang barang',
                                            style: AppTypography.metaXs.copyWith(
                                              fontFeatures:
                                                  AppTypography.tabularNums,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _IconCircleButton(
                                      icon: Icons.edit_outlined,
                                      tooltip: 'Edit kategori',
                                      backgroundColor: AppColors.surfaceInput,
                                      iconColor: AppColors.onSurface,
                                      onTap: () => editKategori(kategori),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    _IconCircleButton(
                                      icon: Icons.delete_outline,
                                      tooltip: 'Hapus kategori',
                                      backgroundColor:
                                          AppColors.statusRejectedBg,
                                      iconColor: AppColors.statusRejectedText,
                                      onTap: () => hapusKategori(kategori),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: AppSpacing.screenX),
                      ElevatedButton.icon(
                        onPressed: tambahKategori,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah Kategori Baru'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _resetFilter() {
    setState(() {
      _searchController.clear();
      _selectedKategoriId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final hasilBarang = _barangTerfilter;

    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: AppColors.fab,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.ambientShadow,
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: _activeTabIndex == 0
                ? _bukaFormTambahBarang
                : _bukaFormTambahPemasok,
            customBorder: const CircleBorder(),
            child: Tooltip(
              message: _activeTabIndex == 0
                  ? 'Tambah Barang Baru'
                  : 'Tambah Pemasok Baru',
              child: const Icon(
                Icons.add,
                size: 26,
                color: AppColors.fabIcon,
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth,
          ),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeader(topInset),
              ),
              if (_activeTabIndex == 0) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenX,
                      0,
                      AppSpacing.screenX,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSearchBar(),
                        const SizedBox(height: AppSpacing.md),
                        _buildFilterKategori(),
                      ],
                    ),
                  ),
                ),
                if (hasilBarang.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenX,
                        AppSpacing.sm,
                        AppSpacing.screenX,
                        96,
                      ),
                      child: _buildEmptyBarang(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenX,
                      0,
                      AppSpacing.screenX,
                      96,
                    ),
                    sliver: SliverList.separated(
                      itemCount: hasilBarang.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.gap),
                      itemBuilder: (context, index) {
                        final barang = hasilBarang[index];
                        final namaKategori = _namaKategori(barang.idKategori);
                        final (bgKat, textKat) =
                            _warnaBadgeKategori(namaKategori);
                        return _KartuBarangAdmin(
                          barang: barang,
                          namaKategori: namaKategori,
                          badgeBg: bgKat,
                          badgeText: textKat,
                          namaPemasok: _namaPemasok(barang.idPemasok),
                          ikon: _ikonBarang(barang),
                          onEdit: () => _bukaFormEditBarang(barang),
                          onHapus: () => _konfirmasiHapusBarang(barang),
                        );
                      },
                    ),
                  ),
              ] else ...[
                if (_pemasoks.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenX,
                        AppSpacing.sm,
                        AppSpacing.screenX,
                        96,
                      ),
                      child: _buildEmptyPemasok(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenX,
                      0,
                      AppSpacing.screenX,
                      96,
                    ),
                    sliver: SliverList.separated(
                      itemCount: _pemasoks.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.gap),
                      itemBuilder: (context, index) {
                        final pemasok = _pemasoks[index];
                        return _KartuRingkasPemasok(
                          pemasok: pemasok,
                          kategoriLabel:
                              _kategoriDominanPemasok(pemasok.idPemasok),
                          jumlahSku: _hitungSkuPemasok(pemasok.idPemasok),
                          ikon: _ikonPemasok(pemasok),
                          onTap: () => _bukaFormEditPemasok(pemasok),
                        );
                      },
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double topInset) {
    final bisaKembali = Navigator.of(context).canPop();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        topInset + AppSpacing.lg,
        AppSpacing.screenX,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (bisaKembali) ...[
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
                const SizedBox(width: AppSpacing.sm),
              ],
              const Expanded(
                child: Text(
                  'Data Stok Barang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Material(
                color: AppColors.surfaceCard,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.borderHairline),
                ),
                child: InkWell(
                  onTap: _bukaSheetKategori,
                  customBorder: const CircleBorder(),
                  child: const Tooltip(
                    message: 'Kelola Kategori',
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.category_outlined,
                        size: 18,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              borderRadius: BorderRadius.circular(AppRadii.full),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SegmentedTabPill(
                  label: 'Daftar Barang',
                  active: _activeTabIndex == 0,
                  onTap: () => setState(() => _activeTabIndex = 0),
                ),
                const SizedBox(width: AppSpacing.xs),
                _SegmentedTabPill(
                  label: 'Data Pemasok',
                  active: _activeTabIndex == 1,
                  onTap: () => setState(() => _activeTabIndex = 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.full),
      borderSide: const BorderSide(color: AppColors.borderHairline, width: 1),
    );

    return SizedBox(
      height: 44,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) => setState(() {}),
        textInputAction: TextInputAction.search,
        style: AppTypography.bodySm,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surfaceCard,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenX,
            vertical: 11,
          ),
          hintText: 'Cari nama atau kode barang...',
          border: pillBorder,
          enabledBorder: pillBorder,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.full),
            borderSide: const BorderSide(color: AppColors.fab, width: 1.5),
          ),
          prefixIcon: const Icon(
            Icons.search,
            size: 18,
            color: AppColors.inkSecondary,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  onPressed: () => setState(() => _searchController.clear()),
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.inkSecondary,
                  ),
                ),
              IconButton(
                onPressed: _pindaiBarcodePencarian,
                tooltip: 'Pindai barcode',
                icon: const Icon(
                  Icons.qr_code_scanner,
                  size: 19,
                  color: AppColors.fab,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterKategori() {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _ChipKategori(
            label: 'Semua',
            aktif: _selectedKategoriId == null,
            onTap: () => setState(() => _selectedKategoriId = null),
          ),
          for (final kategori in _kategoris) ...[
            const SizedBox(width: AppSpacing.sm),
            _ChipKategori(
              label: kategori.namaKategori,
              aktif: _selectedKategoriId == kategori.idKategori,
              onTap: () =>
                  setState(() => _selectedKategoriId = kategori.idKategori),
            ),
          ],
          const SizedBox(width: AppSpacing.sm),
          InkWell(
            onTap: _bukaSheetKategori,
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: Container(
              height: 32,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppRadii.full),
                border: Border.all(color: AppColors.borderPill),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add, size: 14, color: AppColors.onSurface),
                  SizedBox(width: AppSpacing.xs),
                  Text('Kategori', style: AppTypography.bodySm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBarang() {
    final filterAktif =
        _searchController.text.isNotEmpty || _selectedKategoriId != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 30,
              color: AppColors.fab,
            ),
          ),
          const SizedBox(height: AppSpacing.screenX),
          Text(
            filterAktif
                ? 'Barang Tidak Ditemukan'
                : 'Belum Ada Data Barang',
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            filterAktif
                ? 'Tidak ada barang yang cocok dengan pencarian atau filter kategori saat ini.'
                : 'Daftar barang masih kosong. Tambahkan barang pertama untuk mulai mengelola stok gudang.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.screenX),
          if (filterAktif)
            OutlinedButton(
              onPressed: _resetFilter,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Reset Filter'),
            )
          else
            ElevatedButton(
              onPressed: _bukaFormTambahBarang,
              child: const Text('+ Tambah Barang'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyPemasok() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              size: 30,
              color: AppColors.fab,
            ),
          ),
          const SizedBox(height: AppSpacing.screenX),
          const Text(
            'Belum Ada Data Pemasok',
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Daftar rekanan pemasok masih kosong. Tambahkan pemasok pertama untuk mulai mengelola inventaris gudang.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.screenX),
          ElevatedButton(
            onPressed: _bukaFormTambahPemasok,
            child: const Text('+ Tambah Pemasok'),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabPill extends StatelessWidget {
  const _SegmentedTabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        child: Text(
          label,
          style: AppTypography.bodySm.copyWith(
            color: active ? AppColors.onPrimary : AppColors.onAvatar,
          ),
        ),
      ),
    );
  }
}

class _ChipKategori extends StatelessWidget {
  const _ChipKategori({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.full),
          border: Border.all(
            color: aktif ? AppColors.primary : AppColors.borderPill,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySm.copyWith(
            color: aktif ? AppColors.onPrimary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _KartuBarangAdmin extends StatelessWidget {
  const _KartuBarangAdmin({
    required this.barang,
    required this.namaKategori,
    required this.badgeBg,
    required this.badgeText,
    required this.namaPemasok,
    required this.ikon,
    required this.onEdit,
    required this.onHapus,
  });

  final Barang barang;
  final String namaKategori;
  final Color badgeBg;
  final Color badgeText;
  final String namaPemasok;
  final IconData ikon;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final stokRendah = barang.stok <= 20;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              borderRadius: BorderRadius.circular(AppRadii.tile),
            ),
            child: Icon(ikon, size: 22, color: AppColors.onSurface),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  barang.namaBarang,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${barang.kodeBarang} · BC ${barang.kodeBarcode}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.metaXs.copyWith(
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Text(
                        namaKategori,
                        style: AppTypography.badgeXs.copyWith(color: badgeText),
                      ),
                    ),
                    Text(
                      namaPemasok,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metaXs,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Stok: ${barang.stok}',
                style: AppTypography.bodySm.copyWith(
                  color: stokRendah
                      ? AppColors.statusRejectedText
                      : AppColors.onSurface,
                  fontFeatures: AppTypography.tabularNums,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _IconCircleButton(
                    icon: Icons.edit_outlined,
                    tooltip: 'Edit ${barang.namaBarang}',
                    backgroundColor: AppColors.surfaceInput,
                    iconColor: AppColors.onSurface,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _IconCircleButton(
                    icon: Icons.delete_outline,
                    tooltip: 'Hapus ${barang.namaBarang}',
                    backgroundColor: AppColors.statusRejectedBg,
                    iconColor: AppColors.statusRejectedText,
                    onTap: onHapus,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KartuRingkasPemasok extends StatelessWidget {
  const _KartuRingkasPemasok({
    required this.pemasok,
    required this.kategoriLabel,
    required this.jumlahSku,
    required this.ikon,
    required this.onTap,
  });

  final Pemasok pemasok;
  final String kategoriLabel;
  final int jumlahSku;
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHero,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: Icon(ikon, size: 22, color: AppColors.onSurface),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pemasok.namaPemasok,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$kategoriLabel · $jumlahSku SKU Aktif',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metaXs.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.statusApprovedBg,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  'Aktif',
                  style: AppTypography.badgeXs.copyWith(
                    color: AppColors.statusApprovedText,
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

class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({
    required this.icon,
    required this.tooltip,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, size: 16, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _KategoriFormDialog extends StatefulWidget {
  const _KategoriFormDialog({
    required this.judul,
    required this.namaTerpakai,
    this.nilaiAwal,
  });

  final String judul;
  final List<String> namaTerpakai;
  final String? nilaiAwal;

  @override
  State<_KategoriFormDialog> createState() => _KategoriFormDialogState();
}

class _KategoriFormDialogState extends State<_KategoriFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.nilaiAwal ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceCard,
      surfaceTintColor: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.judul, style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.screenX),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _simpan(),
                style: AppTypography.bodySm,
                decoration: const InputDecoration(
                  hintText: 'Contoh: ATK & Kertas',
                ),
                validator: (value) {
                  final bersih = value?.trim() ?? '';
                  if (bersih.isEmpty) {
                    return 'Nama kategori wajib diisi';
                  }
                  if (widget.namaTerpakai.contains(bersih.toLowerCase())) {
                    return 'Nama kategori sudah terdaftar';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.screenX),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      textStyle: AppTypography.cardTitle,
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: AppSpacing.gap),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _simpan,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}