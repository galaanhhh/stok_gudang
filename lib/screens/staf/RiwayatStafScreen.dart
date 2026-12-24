import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/staf/DetailTransaksiStafScreen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Filter status pada halaman riwayat permintaan staf.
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

/// Halaman Riwayat Permintaan untuk pengguna dengan peran Staf.
class RiwayatStafScreen extends StatefulWidget {
  const RiwayatStafScreen({super.key, this.currentUserId = 'usr-002'});

  /// ID pengguna staf yang sedang aktif (default memakai Budi Santoso).
  final String currentUserId;

  @override
  State<RiwayatStafScreen> createState() => _RiwayatStafScreenState();
}

class _RiwayatStafScreenState extends State<RiwayatStafScreen> {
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

  late List<TransaksiPermintaan> _daftarTransaksi;
  _FilterStatus _filterAktif = _FilterStatus.semua;

  @override
  void initState() {
    super.initState();
    _daftarTransaksi =
        DummyData.transaksiPermintaans
            .where((trx) => trx.idUser == widget.currentUserId)
            .toList()
          ..sort((a, b) => b.tanggalPengajuan.compareTo(a.tanggalPengajuan));
  }

  List<TransaksiPermintaan> get _transaksiTerfilter {
    return _daftarTransaksi
        .where((trx) => _filterAktif.cocok(trx.statusTransaksi))
        .toList();
  }

  int _hitungBerdasarkanFilter(_FilterStatus filter) {
    return _daftarTransaksi
        .where((trx) => filter.cocok(trx.statusTransaksi))
        .length;
  }

  String _formatTanggalSingkat(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = _namaBulan[tanggal.month - 1];
    return '$hari $bulan ${tanggal.year}';
  }

  Future<void> _bukaDetail(TransaksiPermintaan transaksi) async {
    final hasil = await Navigator.of(context).push<TransaksiPermintaan>(
      MaterialPageRoute(
        builder: (_) => DetailTransaksiStafScreen(transaksi: transaksi),
      ),
    );

    if (hasil != null && mounted) {
      setState(() {
        final indeks = _daftarTransaksi.indexWhere(
          (item) => item.idTransaksi == hasil.idTransaksi,
        );
        if (indeks != -1) {
          _daftarTransaksi[indeks] = hasil;
        }
      });
    }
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
                _buildFilterChips(),
                Expanded(
                  child: items.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenX,
                            AppSpacing.md,
                            AppSpacing.screenX,
                            AppSpacing.xl * 4,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final trx = items[index];
                            return _TransaksiCard(
                              transaksi: trx,
                              tanggalLabel: _formatTanggalSingkat(
                                trx.tanggalPengajuan,
                              ),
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
    final totalDiajukan = _hitungBerdasarkanFilter(_FilterStatus.diajukan);
    final totalDisetujui = _hitungBerdasarkanFilter(_FilterStatus.disetujui);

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
                    Text('Riwayat Permintaan', style: AppTypography.headlineLg),
                    SizedBox(height: 2),
                    Text(
                      'Pantau status pengajuan barang gudang kamu',
                      style: AppTypography.metaXs,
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
                  label: 'Total Pengajuan',
                  value: '${_daftarTransaksi.length}',
                  icon: Icons.receipt_long_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.gap),
              Expanded(
                child: _MetricTile(
                  label: 'Menunggu / Siap',
                  value: '$totalDiajukan / $totalDisetujui',
                  icon: Icons.schedule_rounded,
                ),
              ),
            ],
          ),
        ],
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
    final labelStatus = _filterAktif == _FilterStatus.semua
        ? 'permintaan barang'
        : 'permintaan berstatus ${_filterAktif.label}';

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
            child: const Icon(
              Icons.inbox_outlined,
              size: 32,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.screenX),
          const Text(
            'Belum ada permintaan',
            style: AppTypography.sectionTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Saat ini belum ditemukan $labelStatus pada riwayat kamu.',
            style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
            textAlign: TextAlign.center,
          ),
          if (_filterAktif != _FilterStatus.semua) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () =>
                  setState(() => _filterAktif = _FilterStatus.semua),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text('Tampilkan Semua'),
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

class _TransaksiCard extends StatelessWidget {
  const _TransaksiCard({
    required this.transaksi,
    required this.tanggalLabel,
    required this.onTap,
  });

  final TransaksiPermintaan transaksi;
  final String tanggalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final barang = DummyData.findBarangById(transaksi.idBarang);
    final satuan = DummyData.satuanBarang(transaksi.idBarang);
    final namaBarang = barang?.namaBarang ?? 'Barang tidak ditemukan';
    final kodeBarang = barang?.kodeBarang ?? '-';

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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                namaBarang,
                                style: AppTypography.cardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _StatusBadge(status: transaksi.statusTransaksi),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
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
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm + 2),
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
