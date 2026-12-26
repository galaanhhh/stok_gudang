import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/admin/form_barang_screen.dart';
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
  });

  final List<Barang>? initialBarangs;
  final List<Kategori>? initialKategoris;
  final List<Pemasok>? initialPemasoks;
  final ValueChanged<List<Barang>>? onBarangsChanged;
  final ValueChanged<List<Kategori>>? onKategorisChanged;

  @override
  State<DaftarBarangAdminScreen> createState() =>
      _DaftarBarangAdminScreenState();
}

class _DaftarBarangAdminScreenState extends State<DaftarBarangAdminScreen> {
  final TextEditingController _searchController = TextEditingController();

  late List<Barang> _barangs;
  late List<Kategori> _kategoris;
  late List<Pemasok> _pemasoks;

  String? _selectedKategoriId;
  bool _hanyaStokMenipis = false;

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
    super.dispose();
  }

  List<Barang> get _barangTerfilter {
    final query = _searchController.text.trim().toLowerCase();
    return _barangs.where((barang) {
      if (_selectedKategoriId != null &&
          barang.idKategori != _selectedKategoriId) {
        return false;
      }
      if (_hanyaStokMenipis && barang.stok > 20) {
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

  int get _jumlahStokMenipis {
    return _barangs.where((barang) => barang.stok <= 20).length;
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

  IconData _ikonBarang(Barang barang) {
    final gabungan =
        '${barang.namaBarang} ${_namaKategori(barang.idKategori)}'.toLowerCase();
    if (gabungan.contains('stiker') ||
        gabungan.contains('label') ||
        gabungan.contains('barcode')) {
      return Icons.qr_code_2;
    }
    if (gabungan.contains('kertas') ||
        gabungan.contains('spidol') ||
        gabungan.contains('atk')) {
      return Icons.description_outlined;
    }
    if (gabungan.contains('sarung') || gabungan.contains('keselamatan')) {
      return Icons.health_and_safety_outlined;
    }
    return Icons.inventory_2_outlined;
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

  Future<void> _pindaiBarcodePencarian() async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );
    if (!mounted || hasil == null || hasil.trim().isEmpty) return;
    setState(() {
      _searchController.text = hasil.trim();
    });
  }

  Future<void> _bukaFormTambahBarang() async {
    if (_kategoris.isEmpty) {
      _beritahuPesan('Tambahkan minimal satu kategori terlebih dahulu.');
      await _bukaSheetKategori();
      return;
    }
    if (_pemasoks.isEmpty) {
      _beritahuPesan('Tambahkan data pemasok terlebih dahulu.');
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

  Future<void> _konfirmasiHapusBarang(Barang barang) async {
    final hapus = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.6),
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        surfaceTintColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.confirm),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        title: const Text('Hapus Barang?', style: AppTypography.headlineLg),
        content: Text(
          'Data ${barang.namaBarang} (${barang.kodeBarang}) akan dihapus dari daftar barang.',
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
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(96, 42),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusRejectedText,
              foregroundColor: AppColors.onPrimary,
              minimumSize: const Size(96, 42),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: const Text('Hapus'),
          ),
        ],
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
                barrierColor: AppColors.scrim.withValues(alpha: 0.6),
                builder: (_) => _KategoriFormDialog(
                  judul: 'Tambah Kategori',
                  namaTerpakai:
                      _kategoris.map((k) => k.namaKategori.toLowerCase()).toList(),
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
                barrierColor: AppColors.scrim.withValues(alpha: 0.6),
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
                  barrierColor: AppColors.scrim.withValues(alpha: 0.6),
                  builder: (dialogContext) => AlertDialog(
                    backgroundColor: AppColors.surfaceCard,
                    surfaceTintColor: AppColors.surfaceCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.confirm),
                      side: const BorderSide(color: AppColors.borderHairline),
                    ),
                    title: const Text(
                      'Tidak Dapat Dihapus',
                      style: AppTypography.headlineLg,
                    ),
                    content: Text(
                      'Kategori ${kategori.namaKategori} masih digunakan oleh $jumlahDipakai barang. Pindahkan atau hapus barang terkait terlebih dahulu.',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    actions: [
                      ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(110, 42),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                        ),
                        child: const Text('Mengerti'),
                      ),
                    ],
                  ),
                );
                return;
              }

              final konfirmasi = await showDialog<bool>(
                context: sheetContext,
                barrierColor: AppColors.scrim.withValues(alpha: 0.6),
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: AppColors.surfaceCard,
                  surfaceTintColor: AppColors.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.confirm),
                    side: const BorderSide(color: AppColors.borderHairline),
                  ),
                  title: const Text(
                    'Hapus Kategori?',
                    style: AppTypography.headlineLg,
                  ),
                  content: Text(
                    'Kategori ${kategori.namaKategori} akan dihapus secara permanen.',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  actions: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(96, 42),
                      ),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.statusRejectedText,
                        foregroundColor: AppColors.onPrimary,
                        minimumSize: const Size(96, 42),
                      ),
                      child: const Text('Hapus'),
                    ),
                  ],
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
                                    IconButton(
                                      onPressed: () => editKategori(kategori),
                                      tooltip: 'Edit kategori',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 19,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => hapusKategori(kategori),
                                      tooltip: 'Hapus kategori',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 19,
                                        color: AppColors.statusRejectedText,
                                      ),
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
      _hanyaStokMenipis = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final hasilFilter = _barangTerfilter;

    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambahBarang,
        backgroundColor: AppColors.fab,
        foregroundColor: AppColors.fabIcon,
        elevation: 2,
        shape: const CircleBorder(),
        tooltip: 'Tambah barang',
        child: const Icon(Icons.add, size: 24),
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
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenX,
                    AppSpacing.screenX,
                    AppSpacing.screenX,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildRingkasan(),
                      const SizedBox(height: AppSpacing.md),
                      _buildFilterKategori(),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: AppColors.onSurface,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Daftar Master Barang',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.sectionTitle,
                            ),
                          ),
                          Text(
                            '${hasilFilter.length} SKU',
                            style: AppTypography.metaXs.copyWith(
                              fontFeatures: AppTypography.tabularNums,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (hasilFilter.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenX,
                      0,
                      AppSpacing.screenX,
                      96,
                    ),
                    child: _buildEmptyState(),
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
                    itemCount: hasilFilter.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final barang = hasilFilter[index];
                      return _KartuBarangAdmin(
                        barang: barang,
                        namaKategori: _namaKategori(barang.idKategori),
                        namaPemasok: _namaPemasok(barang.idPemasok),
                        satuan: DummyData.satuanBarang(barang.idBarang),
                        ikon: _ikonBarang(barang),
                        onEdit: () => _bukaFormEditBarang(barang),
                        onHapus: () => _konfirmasiHapusBarang(barang),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double topInset) {
    final bisaKembali = Navigator.of(context).canPop();

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        topInset + AppSpacing.lg,
        AppSpacing.screenX,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHero,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kelola Barang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineLg,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_barangs.length} barang · ${_kategoris.length} kategori',
                      style: AppTypography.metaXs.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: _bukaSheetKategori,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
                icon: const Icon(Icons.category_outlined, size: 16),
                label: const Text('Kategori'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.screenX),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: AppTypography.bodySm,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceCard,
              hintText: 'Cari nama barang, SKU, atau barcode',
              prefixIcon: const Icon(
                Icons.search,
                size: 19,
                color: AppColors.inkSecondary,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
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
        ],
      ),
    );
  }

  Widget _buildRingkasan() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _hanyaStokMenipis = false),
            borderRadius: BorderRadius.circular(AppRadii.metric),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceHero,
                borderRadius: BorderRadius.circular(AppRadii.metric),
                border: Border.all(
                  color: !_hanyaStokMenipis
                      ? AppColors.primary
                      : AppColors.borderHairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Total Barang',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.metaXs,
                        ),
                      ),
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 16,
                        color: AppColors.onAvatar,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${_barangs.length}',
                    style: AppTypography.headlineLg.copyWith(
                      fontFeatures: AppTypography.tabularNums,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.gap),
        Expanded(
          child: InkWell(
            onTap: () {
              setState(() => _hanyaStokMenipis = !_hanyaStokMenipis);
            },
            borderRadius: BorderRadius.circular(AppRadii.metric),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceHero,
                borderRadius: BorderRadius.circular(AppRadii.metric),
                border: Border.all(
                  color: _hanyaStokMenipis
                      ? AppColors.statusPendingText
                      : AppColors.borderHairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Stok Menipis',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.metaXs,
                        ),
                      ),
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: AppColors.statusPendingText,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$_jumlahStokMenipis',
                    style: AppTypography.headlineLg.copyWith(
                      fontFeatures: AppTypography.tabularNums,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterKategori() {
    return SizedBox(
      height: 36,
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
              onTap: () {
                setState(() => _selectedKategoriId = kategori.idKategori);
              },
            ),
          ],
          const SizedBox(width: AppSpacing.sm),
          InkWell(
            onTap: _bukaSheetKategori,
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppRadii.full),
                border: Border.all(color: AppColors.borderPill),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add, size: 14, color: AppColors.onSurface),
                  SizedBox(width: AppSpacing.xs),
                  Text('Kelola', style: AppTypography.bodySm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final filterAktif = _searchController.text.isNotEmpty ||
        _selectedKategoriId != null ||
        _hanyaStokMenipis;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.onAvatar,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Barang tidak ditemukan',
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            filterAktif
                ? 'Ubah kata kunci pencarian atau filter kategori untuk melihat barang lain.'
                : 'Belum ada data barang tersimpan. Tekan tombol + untuk menambah barang baru.',
            textAlign: TextAlign.center,
            style: AppTypography.metaXs,
          ),
          if (filterAktif) ...[
            const SizedBox(height: AppSpacing.screenX),
            OutlinedButton(
              onPressed: _resetFilter,
              child: const Text('Reset Filter'),
            ),
          ],
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.full),
          border: Border.all(
            color: aktif ? AppColors.primary : AppColors.borderHairline,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySm.copyWith(
            color: aktif ? AppColors.onPrimary : AppColors.inkSecondary,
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
    required this.namaPemasok,
    required this.satuan,
    required this.ikon,
    required this.onEdit,
    required this.onHapus,
  });

  final Barang barang;
  final String namaKategori;
  final String namaPemasok;
  final String satuan;
  final IconData ikon;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final (labelStok, bgStok, textStok) = barang.stok <= 0
        ? ('Habis', AppColors.statusRejectedBg, AppColors.statusRejectedText)
        : barang.stok <= 20
            ? (
                'Menipis',
                AppColors.statusPendingBg,
                AppColors.statusPendingText,
              )
            : (
                'Tersedia',
                AppColors.statusReceivedBg,
                AppColors.statusReceivedText,
              );

    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenX),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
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
                        const SizedBox(height: 2),
                        Text(
                          '${barang.kodeBarang} · $namaKategori',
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
                      color: bgStok,
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    child: Text(
                      labelStok,
                      style: AppTypography.badgeXs.copyWith(color: textStok),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.layers_outlined,
                          size: 14,
                          color: AppColors.inkSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Stok: ',
                          style: AppTypography.metaXs,
                        ),
                        Text(
                          '${barang.stok} $satuan',
                          style: AppTypography.bodySm.copyWith(
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.qr_code_2,
                          size: 14,
                          color: AppColors.inkSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            barang.kodeBarcode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.metaXs.copyWith(
                              fontFeatures: AppTypography.tabularNums,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          size: 14,
                          color: AppColors.inkSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            namaPemasok,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.metaXs,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onHapus,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        foregroundColor: AppColors.statusRejectedText,
                        backgroundColor: AppColors.statusRejectedBg,
                        side: const BorderSide(
                          color: AppColors.statusRejectedBg,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ],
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
    return AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      surfaceTintColor: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      title: Text(widget.judul, style: AppTypography.headlineLg),
      content: Form(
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
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(96, 42),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _simpan,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(96, 42),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}