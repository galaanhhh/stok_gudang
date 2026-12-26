import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/admin/detail_permintaan_admin_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';

enum _FilterStatus {
  semua('Semua'),
  diajukan('Diajukan'),
  disetujui('Disetujui'),
  ditolak('Ditolak'),
  diterima('Diterima');

  const _FilterStatus(this.label);

  final String label;

  bool cocok(StatusTransaksi status) {
    return switch (this) {
      _FilterStatus.semua => true,
      _FilterStatus.diajukan => status == StatusTransaksi.diajukan,
      _FilterStatus.disetujui => status == StatusTransaksi.disetujui,
      _FilterStatus.ditolak => status == StatusTransaksi.ditolak,
      _FilterStatus.diterima => status == StatusTransaksi.diterima,
    };
  }
}

class KelolaPermintaanScreen extends StatefulWidget {
  const KelolaPermintaanScreen({
    super.key,
    this.filterAwal,
  });

  final StatusTransaksi? filterAwal;

  @override
  State<KelolaPermintaanScreen> createState() => _KelolaPermintaanScreenState();
}

class _KelolaPermintaanScreenState extends State<KelolaPermintaanScreen> {
  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final TextEditingController _searchController = TextEditingController();
  final Map<String, String> _alasanPenolakanById = {};

  late List<TransaksiPermintaan> _daftarTransaksi;
  late _FilterStatus _filterAktif;

  @override
  void initState() {
    super.initState();
    _syncFromStore();
    GudangStore.instance.addListener(_onStoreChanged);

    _filterAktif = switch (widget.filterAwal) {
      StatusTransaksi.diajukan => _FilterStatus.diajukan,
      StatusTransaksi.disetujui => _FilterStatus.disetujui,
      StatusTransaksi.ditolak => _FilterStatus.ditolak,
      StatusTransaksi.diterima => _FilterStatus.diterima,
      null => _FilterStatus.semua,
    };
  }

  void _syncFromStore() {
    _daftarTransaksi = List<TransaksiPermintaan>.from(
      GudangStore.instance.transaksiPermintaans,
    )..sort((a, b) => b.tanggalPengajuan.compareTo(a.tanggalPengajuan));
    _alasanPenolakanById
      ..clear()
      ..addAll(GudangStore.instance.alasanPenolakan);
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(_syncFromStore);
    }
  }

  @override
  void dispose() {
    GudangStore.instance.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  List<TransaksiPermintaan> get _transaksiTerfilter {
    final query = _searchController.text.trim().toLowerCase();

    return _daftarTransaksi.where((trx) {
      if (!_filterAktif.cocok(trx.statusTransaksi)) return false;
      if (query.isEmpty) return true;

      final barang = GudangStore.instance.findBarangById(trx.idBarang);
      final pemohon = GudangStore.instance.findUserById(trx.idUser);
      final divisi = GudangStore.instance.divisiUser(trx.idUser);

      return trx.idTransaksi.toLowerCase().contains(query) ||
          (barang?.namaBarang.toLowerCase().contains(query) ?? false) ||
          (barang?.kodeBarang.toLowerCase().contains(query) ?? false) ||
          (pemohon?.nama.toLowerCase().contains(query) ?? false) ||
          divisi.toLowerCase().contains(query);
    }).toList();
  }

  int _hitungBerdasarkanFilter(_FilterStatus filter) {
    return _daftarTransaksi
        .where((trx) => filter.cocok(trx.statusTransaksi))
        .length;
  }

  String _formatTanggalSingkat(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = _namaBulan[tanggal.month - 1];
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');
    return '$hari $bulan ${tanggal.year}, $jam:$menit';
  }

  void _perbaruiTransaksiLokal(
    TransaksiPermintaan transaksiBaru,
    String? alasanPenolakan,
  ) {
    final indeks = _daftarTransaksi.indexWhere(
      (item) => item.idTransaksi == transaksiBaru.idTransaksi,
    );
    if (indeks != -1) {
      _daftarTransaksi[indeks] = transaksiBaru;
    }

    if (transaksiBaru.statusTransaksi == StatusTransaksi.ditolak &&
        alasanPenolakan != null &&
        alasanPenolakan.trim().isNotEmpty) {
      _alasanPenolakanById[transaksiBaru.idTransaksi] = alasanPenolakan.trim();
    } else if (transaksiBaru.statusTransaksi != StatusTransaksi.ditolak) {
      _alasanPenolakanById.remove(transaksiBaru.idTransaksi);
    }

    TransaksiPermintaan? dataLama;
    for (final item in GudangStore.instance.transaksiPermintaans) {
      if (item.idTransaksi == transaksiBaru.idTransaksi) {
        dataLama = item;
        break;
      }
    }
    final alasanLama =
        GudangStore.instance.alasanPenolakanUntuk(transaksiBaru.idTransaksi);
    if (dataLama == null ||
        dataLama.statusTransaksi != transaksiBaru.statusTransaksi ||
        alasanLama != _alasanPenolakanById[transaksiBaru.idTransaksi]) {
      GudangStore.instance.updateStatusTransaksi(
        idTransaksi: transaksiBaru.idTransaksi,
        statusBaru: transaksiBaru.statusTransaksi,
        alasanPenolakan: alasanPenolakan,
      );
    }
  }

  Future<void> _bukaDetail(TransaksiPermintaan transaksi) async {
    final hasil = await Navigator.of(context).push<TransaksiPermintaan>(
      MaterialPageRoute<TransaksiPermintaan>(
        builder: (_) => DetailPermintaanAdminScreen(
          transaksi: transaksi,
          alasanPenolakanAwal: _alasanPenolakanById[transaksi.idTransaksi],
          onStatusDiperbarui: (updated, alasanPenolakan) {
            if (!mounted) return;
            _perbaruiTransaksiLokal(updated, alasanPenolakan);
          },
        ),
      ),
    );

    if (hasil != null && mounted) {
      _perbaruiTransaksiLokal(
        hasil,
        _alasanPenolakanById[hasil.idTransaksi],
      );
    }
  }

  void _resetFilter() {
    _searchController.clear();
    setState(() => _filterAktif = _FilterStatus.semua);
  }

  @override
  Widget build(BuildContext context) {
    final items = _transaksiTerfilter;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: AppSpacing.md),
                _buildSearchField(),
                _buildFilterChips(),
                Expanded(
                  child: items.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenX,
                            AppSpacing.xs,
                            AppSpacing.screenX,
                            AppSpacing.xl * 2,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final trx = items[index];
                            return _PermintaanAdminCard(
                              transaksi: trx,
                              tanggalLabel: _formatTanggalSingkat(
                                trx.tanggalPengajuan,
                              ),
                              alasanPenolakan:
                                  _alasanPenolakanById[trx.idTransaksi],
                              onTap: () => _bukaDetail(trx),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalMenunggu = _hitungBerdasarkanFilter(_FilterStatus.diajukan);
    final totalDiproses =
        _hitungBerdasarkanFilter(_FilterStatus.disetujui) +
        _hitungBerdasarkanFilter(_FilterStatus.diterima);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        AppSpacing.lg,
        AppSpacing.screenX,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHero,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop()) ...[
                Material(
                  color: AppColors.surfaceCard,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Permintaan',
                      style: AppTypography.headlineLg,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tinjau dan proses pengajuan barang dari staf',
                      style: AppTypography.metaXs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.screenX),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Perlu Ditinjau',
                  value: '$totalMenunggu',
                  icon: Icons.pending_actions_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.gap),
              Expanded(
                child: _MetricTile(
                  label: 'Disetujui / Diterima',
                  value: '$totalDiproses',
                  icon: Icons.task_alt_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: AppTypography.bodySm,
        decoration: InputDecoration(
          hintText: 'Cari nama pemohon, barang, SKU, atau ID...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.inkSecondary,
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.inkSecondary,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenX,
          vertical: AppSpacing.sm + 2,
        ),
        itemCount: _FilterStatus.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final filter = _FilterStatus.values[index];
          final aktif = _filterAktif == filter;
          final jumlah = _hitungBerdasarkanFilter(filter);

          return AnimatedContainer(
            duration: AppMotion.stateChange,
            curve: AppMotion.stateChangeCurve,
            decoration: BoxDecoration(
              color: aktif ? AppColors.primary : AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.full),
              border: Border.all(
                color: aktif ? AppColors.primary : AppColors.borderHairline,
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.full),
                onTap: () => setState(() => _filterAktif = filter),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md + 2,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        filter.label,
                        style: AppTypography.bodySm.copyWith(
                          color: aktif
                              ? AppColors.onPrimary
                              : AppColors.inkSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: aktif
                              ? AppColors.onPrimary.withValues(alpha: 0.16)
                              : AppColors.surfaceInput,
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        child: Text(
                          '$jumlah',
                          style: AppTypography.badgeXs.copyWith(
                            color: aktif
                                ? AppColors.onPrimary
                                : AppColors.inkSecondary,
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final adaPencarian = _searchController.text.trim().isNotEmpty;
    final adaFilterStatus = _filterAktif != _FilterStatus.semua;

    final String judul;
    final String deskripsi;
    if (adaPencarian) {
      judul = 'Permintaan tidak ditemukan';
      deskripsi =
          'Tidak ada hasil yang cocok dengan pencarian "${_searchController.text.trim()}".';
    } else if (adaFilterStatus) {
      judul = 'Belum ada data ${_filterAktif.label}';
      deskripsi =
          'Saat ini belum ada permintaan masuk berstatus ${_filterAktif.label}.';
    } else {
      judul = 'Belum ada permintaan masuk';
      deskripsi =
          'Pengajuan barang yang dikirim oleh staf akan tampil di halaman ini.';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              borderRadius: BorderRadius.circular(AppRadii.confirm),
              border: Border.all(color: AppColors.borderHairline, width: 1),
            ),
            child: Icon(
              adaPencarian ? Icons.search_off_rounded : Icons.inbox_outlined,
              size: 32,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.screenX),
          Text(
            judul,
            style: AppTypography.sectionTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            deskripsi,
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
            textAlign: TextAlign.center,
          ),
          if (adaPencarian || adaFilterStatus) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: _resetFilter,
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text('Reset Filter'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.metric),
        border: Border.all(color: AppColors.borderHairline, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceHero,
              borderRadius: BorderRadius.circular(AppRadii.tile),
            ),
            child: Icon(icon, size: 18, color: AppColors.onAvatar),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.metricValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: AppTypography.metaXs,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PermintaanAdminCard extends StatelessWidget {
  const _PermintaanAdminCard({
    required this.transaksi,
    required this.tanggalLabel,
    required this.onTap,
    this.alasanPenolakan,
  });

  final TransaksiPermintaan transaksi;
  final String tanggalLabel;
  final VoidCallback onTap;
  final String? alasanPenolakan;

  String _inisialNama(String nama) {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return 'ST';
    if (bagian.length == 1) {
      final kata = bagian.first;
      return kata.length >= 2
          ? kata.substring(0, 2).toUpperCase()
          : kata.toUpperCase();
    }
    return '${bagian.first[0]}${bagian[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final pemohon = GudangStore.instance.findUserById(transaksi.idUser);
    final divisi = GudangStore.instance.divisiUser(transaksi.idUser);
    final barang = GudangStore.instance.findBarangById(transaksi.idBarang);
    final satuan = GudangStore.instance.satuanBarang(transaksi.idBarang);
    final namaPemohon = pemohon?.nama ?? 'Staf Gudang';
    final namaBarang = barang?.namaBarang ?? 'Barang tidak ditemukan';
    final kodeBarang = barang?.kodeBarang ?? '-';
    final stok = barang?.stok ?? 0;
    final stokCukup = barang != null && stok >= transaksi.jumlahPermintaan;
    final perluTinjau = transaksi.statusTransaksi == StatusTransaksi.diajukan;
    final adaCatatanTolak =
        transaksi.statusTransaksi == StatusTransaksi.ditolak &&
        alasanPenolakan != null &&
        alasanPenolakan!.trim().isNotEmpty;

    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.screenX),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.borderHairline, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.avatarBg,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _inisialNama(namaPemohon),
                      style: AppTypography.badgeXs.copyWith(
                        color: AppColors.onAvatar,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaPemohon,
                          style: AppTypography.cardTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          divisi,
                          style: AppTypography.metaXs,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StatusBadge(status: transaksi.statusTransaksi),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHero,
                      borderRadius: BorderRadius.circular(AppRadii.tile),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      size: 20,
                      color: AppColors.onAvatar,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaBarang,
                          style: AppTypography.cardTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$kodeBarang · ${transaksi.jumlahPermintaan} $satuan',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.inkSecondary,
                            fontFeatures: AppTypography.tabularNums,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (perluTinjau) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: stokCukup
                            ? AppColors.statusReceivedBg
                            : AppColors.statusRejectedBg,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Text(
                        stokCukup ? 'Stok: $stok' : 'Kurang',
                        style: AppTypography.badgeXs.copyWith(
                          color: stokCukup
                              ? AppColors.statusReceivedText
                              : AppColors.statusRejectedText,
                          fontFeatures: AppTypography.tabularNums,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (adaCatatanTolak) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusRejectedBg,
                    borderRadius: BorderRadius.circular(AppRadii.tile),
                  ),
                  child: Text(
                    'Alasan ditolak: ${alasanPenolakan!.trim()}',
                    style: AppTypography.metaXs.copyWith(
                      color: AppColors.statusRejectedText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: AppColors.inkSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tanggalLabel,
                      style: AppTypography.metaXs.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    transaksi.idTransaksi.toUpperCase(),
                    style: AppTypography.metaXs.copyWith(
                      fontFeatures: AppTypography.tabularNums,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.inkMuted,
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final StatusTransaksi status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      StatusTransaksi.diajukan => (
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
      ),
      StatusTransaksi.disetujui => (
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
      ),
      StatusTransaksi.diterima => (
        AppColors.statusReceivedBg,
        AppColors.statusReceivedText,
      ),
      StatusTransaksi.ditolak => (
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        status.label,
        style: AppTypography.badgeXs.copyWith(color: fg),
      ),
    );
  }
}