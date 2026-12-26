import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/admin/form_pemasok_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class DaftarPemasokScreen extends StatefulWidget {
  const DaftarPemasokScreen({
    super.key,
    this.initialPemasoks,
    this.barangs,
    this.onPemasoksChanged,
  });

  final List<Pemasok>? initialPemasoks;
  final List<Barang>? barangs;
  final ValueChanged<List<Pemasok>>? onPemasoksChanged;

  @override
  State<DaftarPemasokScreen> createState() => _DaftarPemasokScreenState();
}

class _DaftarPemasokScreenState extends State<DaftarPemasokScreen> {
  final TextEditingController _searchController = TextEditingController();

  late List<Pemasok> _pemasoks;
  late List<Barang> _barangs;

  @override
  void initState() {
    super.initState();
    _pemasoks =
        List<Pemasok>.from(widget.initialPemasoks ?? DummyData.pemasoks);
    _barangs = List<Barang>.from(widget.barangs ?? DummyData.barangs);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Pemasok> get _pemasokTerfilter {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _pemasoks;

    return _pemasoks.where((pemasok) {
      return pemasok.namaPemasok.toLowerCase().contains(query) ||
          pemasok.kontakPemasok.toLowerCase().contains(query) ||
          pemasok.alamatPemasok.toLowerCase().contains(query);
    }).toList();
  }

  int _hitungBarangPemasok(String idPemasok) {
    return _barangs.where((barang) => barang.idPemasok == idPemasok).length;
  }

  IconData _ikonPemasok(String nama) {
    final lower = nama.trim().toLowerCase();
    if (lower.startsWith('pt ') || lower.startsWith('pt.')) {
      return Icons.apartment_outlined;
    }
    return Icons.storefront_outlined;
  }

  void _beritahuPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _kirimPerubahan() {
    widget.onPemasoksChanged?.call(List<Pemasok>.unmodifiable(_pemasoks));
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
    _kirimPerubahan();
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
    _kirimPerubahan();
    _beritahuPesan('Pemasok ${hasil.namaPemasok} berhasil diperbarui.');
  }

  Future<void> _konfirmasiHapusPemasok(Pemasok pemasok) async {
    final jumlahDipakai = _hitungBarangPemasok(pemasok.idPemasok);
    if (jumlahDipakai > 0) {
      await showDialog<void>(
        context: context,
        barrierColor: AppColors.scrim.withValues(alpha: 0.72),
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
                    'Pemasok ${pemasok.namaPemasok} masih terhubung dengan $jumlahDipakai barang. Ubah pemasok barang terkait terlebih dahulu.',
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
        ),
      );
      return;
    }

    final hapus = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.82),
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
                  'Hapus Data Pemasok?',
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineLg,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Data pemasok yang dihapus tidak dapat dikembalikan lagi. Pastikan tidak ada barang yang masih terhubung.',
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
                    '${pemasok.namaPemasok} • ${pemasok.kontakPemasok}',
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
      _pemasoks.removeWhere((item) => item.idPemasok == pemasok.idPemasok);
    });
    _kirimPerubahan();
    _beritahuPesan('Pemasok ${pemasok.namaPemasok} berhasil dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final hasilFilter = _pemasokTerfilter;
    final kosongPenuh = _pemasoks.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: kosongPenuh
          ? null
          : Container(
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
                  onTap: _bukaFormTambahPemasok,
                  customBorder: const CircleBorder(),
                  child: const Tooltip(
                    message: 'Tambah Pemasok Baru',
                    child: Icon(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(topInset),
              Expanded(
                child: hasilFilter.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenX,
                            AppSpacing.lg,
                            AppSpacing.screenX,
                            96,
                          ),
                          child: _buildEmptyState(kosongPenuh),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenX,
                          0,
                          AppSpacing.screenX,
                          96,
                        ),
                        itemCount: hasilFilter.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.gap),
                        itemBuilder: (context, index) {
                          final pemasok = hasilFilter[index];
                          return _KartuPemasok(
                            pemasok: pemasok,
                            ikon: _ikonPemasok(pemasok.namaPemasok),
                            onEdit: () => _bukaFormEditPemasok(pemasok),
                            onHapus: () => _konfirmasiHapusPemasok(pemasok),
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
    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.full),
      borderSide: const BorderSide(color: AppColors.borderHairline, width: 1),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        topInset + AppSpacing.lg,
        AppSpacing.screenX,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (bisaKembali) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Material(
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
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data Master Pemasok',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineLg,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Kelola daftar rekanan pemasok barang',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: TextField(
              controller: _searchController,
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
                hintText: 'Cari nama atau alamat pemasok...',
                border: pillBorder,
                enabledBorder: pillBorder,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  borderSide:
                      const BorderSide(color: AppColors.fab, width: 1.5),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 18,
                  color: AppColors.inkSecondary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() => _searchController.clear());
                        },
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.inkSecondary,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool kosongPenuh) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          Text(
            kosongPenuh
                ? 'Belum Ada Data Pemasok'
                : 'Pemasok Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            kosongPenuh
                ? 'Daftar rekanan pemasok masih kosong. Tambahkan pemasok pertama untuk mulai mengelola inventaris gudang.'
                : 'Tidak ada pemasok yang cocok dengan kata kunci pencarian Anda.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.screenX),
          if (kosongPenuh)
            ElevatedButton(
              onPressed: _bukaFormTambahPemasok,
              child: const Text('+ Tambah Pemasok'),
            )
          else
            OutlinedButton(
              onPressed: () {
                setState(() => _searchController.clear());
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Reset Pencarian'),
            ),
        ],
      ),
    );
  }
}

class _KartuPemasok extends StatelessWidget {
  const _KartuPemasok({
    required this.pemasok,
    required this.ikon,
    required this.onEdit,
    required this.onHapus,
  });

  final Pemasok pemasok;
  final IconData ikon;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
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
                  pemasok.namaPemasok,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.call_outlined,
                      size: 14,
                      color: AppColors.inkSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        pemasok.kontakPemasok,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        pemasok.alamatPemasok,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.metaXs,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            children: [
              _IconCircleButton(
                icon: Icons.edit_outlined,
                tooltip: 'Edit ${pemasok.namaPemasok}',
                backgroundColor: AppColors.surfaceInput,
                iconColor: AppColors.onSurface,
                onTap: onEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              _IconCircleButton(
                icon: Icons.delete_outline,
                tooltip: 'Hapus ${pemasok.namaPemasok}',
                backgroundColor: AppColors.statusRejectedBg,
                iconColor: AppColors.statusRejectedText,
                onTap: onHapus,
              ),
            ],
          ),
        ],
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