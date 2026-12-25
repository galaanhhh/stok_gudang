import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Halaman Detail Permintaan Masuk untuk Kepala Gudang beserta aksi persetujuan.
class DetailPermintaanAdminScreen extends StatefulWidget {
  const DetailPermintaanAdminScreen({
    super.key,
    required this.transaksi,
    this.alasanPenolakanAwal,
    this.onStatusDiperbarui,
  });

  final TransaksiPermintaan transaksi;

  /// Catatan alasan penolakan lokal opsional dari sesi daftar.
  final String? alasanPenolakanAwal;

  /// Callback opsional ketika status berhasil diperbarui secara lokal.
  final void Function(TransaksiPermintaan transaksi, String? alasanPenolakan)?
  onStatusDiperbarui;

  @override
  State<DetailPermintaanAdminScreen> createState() =>
      _DetailPermintaanAdminScreenState();
}

class _DetailPermintaanAdminScreenState
    extends State<DetailPermintaanAdminScreen> {
  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late TransaksiPermintaan _transaksi;
  String? _alasanPenolakan;
  bool _sudahDiubah = false;

  @override
  void initState() {
    super.initState();
    _transaksi = widget.transaksi;
    _alasanPenolakan = widget.alasanPenolakanAwal;
  }

  String _formatTanggalLengkap(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = _namaBulan[tanggal.month - 1];
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');
    return '$hari $bulan ${tanggal.year}, $jam:$menit WIB';
  }

  String _labelRole(UserRole role) {
    return switch (role) {
      UserRole.kepalaGudang => 'Kepala Gudang',
      UserRole.staf => 'Staf',
    };
  }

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

  Future<void> _tampilkanDialogSetujui() async {
    final barang = DummyData.findBarangById(_transaksi.idBarang);
    final pemohon = DummyData.findUserById(_transaksi.idUser);
    final satuan = DummyData.satuanBarang(_transaksi.idBarang);
    final namaBarang = barang?.namaBarang ?? 'barang ini';
    final namaPemohon = pemohon?.nama ?? 'pemohon';
    final stokSaatIni = barang?.stok ?? 0;
    final sisaStok = stokSaatIni - _transaksi.jumlahPermintaan;

    final dikonfirmasi = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surfaceCard,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenX,
            vertical: AppSpacing.xl,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.confirm),
            side: const BorderSide(color: AppColors.borderHairline, width: 1),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileMaxWidth,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.statusApprovedBg,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 28,
                      color: AppColors.statusApprovedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.screenX),
                  const Text(
                    'Setujui Permintaan?',
                    style: AppTypography.sectionTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Permintaan $namaBarang sebanyak ${_transaksi.jumlahPermintaan} $satuan oleh $namaPemohon akan disetujui untuk diambil.',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHero,
                      borderRadius: BorderRadius.circular(AppRadii.tile),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _transaksi.idTransaksi.toUpperCase(),
                              style: AppTypography.metaXs.copyWith(
                                fontFeatures: AppTypography.tabularNums,
                              ),
                            ),
                            const _StatusBadge(
                              status: StatusTransaksi.disetujui,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _DialogInfoRow(label: 'Barang', value: namaBarang),
                        const SizedBox(height: AppSpacing.xs),
                        _DialogInfoRow(
                          label: 'Jumlah Diminta',
                          value: '${_transaksi.jumlahPermintaan} $satuan',
                          tabular: true,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _DialogInfoRow(
                          label: 'Estimasi Sisa Stok',
                          value: '$stokSaatIni → $sisaStok $satuan',
                          tabular: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                          child: const Text(
                            'Batal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gap),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                          child: const Text(
                            'Ya, Setujui',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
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

    if (dikonfirmasi == true && mounted) {
      setState(() {
        _transaksi = _transaksi.copyWith(
          statusTransaksi: StatusTransaksi.disetujui,
        );
        _alasanPenolakan = null;
        _sudahDiubah = true;
      });
      widget.onStatusDiperbarui?.call(_transaksi, null);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Permintaan berhasil disetujui dan siap diambil oleh staf.',
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.tile),
            ),
          ),
        );
    }
  }

  Future<void> _tampilkanDialogTolak() async {
    final barang = DummyData.findBarangById(_transaksi.idBarang);
    final pemohon = DummyData.findUserById(_transaksi.idUser);
    final satuan = DummyData.satuanBarang(_transaksi.idBarang);
    final namaBarang = barang?.namaBarang ?? 'barang ini';
    final namaPemohon = pemohon?.nama ?? 'pemohon';

    final alasan = await showDialog<String>(
      context: context,
      barrierColor: AppColors.scrim.withValues(alpha: 0.45),
      builder: (_) => _DialogTolakPermintaan(
        idTransaksi: _transaksi.idTransaksi.toUpperCase(),
        namaBarang: namaBarang,
        namaPemohon: namaPemohon,
        jumlahLabel: '${_transaksi.jumlahPermintaan} $satuan',
      ),
    );

    if (alasan != null && mounted) {
      setState(() {
        _transaksi = _transaksi.copyWith(
          statusTransaksi: StatusTransaksi.ditolak,
        );
        _alasanPenolakan = alasan.trim();
        _sudahDiubah = true;
      });
      widget.onStatusDiperbarui?.call(_transaksi, _alasanPenolakan);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Permintaan telah ditolak.'),
            backgroundColor: AppColors.statusRejectedText,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.tile),
            ),
          ),
        );
    }
  }

  void _kembali() {
    Navigator.of(context).pop(_sudahDiubah ? _transaksi : null);
  }

  @override
  Widget build(BuildContext context) {
    final barang = DummyData.findBarangById(_transaksi.idBarang);
    final pemohon = DummyData.findUserById(_transaksi.idUser);
    final kategori = barang != null
        ? DummyData.findKategoriById(barang.idKategori)
        : null;
    final pemasok = barang != null
        ? DummyData.findPemasokById(barang.idPemasok)
        : null;
    final satuan = DummyData.satuanBarang(_transaksi.idBarang);
    final divisi = DummyData.divisiUser(_transaksi.idUser);
    final stok = barang?.stok ?? 0;
    final stokCukup = barang != null && stok >= _transaksi.jumlahPermintaan;
    final bisaDiproses = _transaksi.statusTransaksi == StatusTransaksi.diajukan;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _kembali();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.mobileMaxWidth,
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenX,
                        AppSpacing.screenX,
                        AppSpacing.screenX,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildStatusBanner(),
                          if (bisaDiproses && !stokCukup) ...[
                            const SizedBox(height: AppSpacing.md),
                            _buildPeringatanStok(
                              stok: stok,
                              jumlahDiminta: _transaksi.jumlahPermintaan,
                              satuan: satuan,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          _buildKartuPemohon(
                            namaPemohon: pemohon?.nama ?? 'Staf Gudang',
                            username: pemohon?.username ?? '-',
                            roleLabel: pemohon != null
                                ? _labelRole(pemohon.role)
                                : 'Staf',
                            divisi: divisi,
                            tanggal: _formatTanggalLengkap(
                              _transaksi.tanggalPengajuan,
                            ),
                            alasan: _transaksi.alasanPermintaan,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildKartuBarang(
                            barangDitemukan: barang != null,
                            namaBarang:
                                barang?.namaBarang ?? 'Barang tidak ditemukan',
                            kodeBarang: barang?.kodeBarang ?? '-',
                            namaKategori: kategori?.namaKategori ?? '-',
                            namaPemasok: pemasok?.namaPemasok ?? '-',
                            kodeBarcode: barang?.kodeBarcode ?? '-',
                            jumlah: _transaksi.jumlahPermintaan,
                            stok: stok,
                            satuan: satuan,
                            stokCukup: stokCukup,
                            tampilkanEstimasiSisa: bisaDiproses,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (bisaDiproses)
                    _buildBottomActions(
                      bisaSetujui: barang != null && stokCukup,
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
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        AppSpacing.lg,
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
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _kembali,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Permintaan',
                  style: AppTypography.headlineLg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _transaksi.idTransaksi.toUpperCase(),
                  style: AppTypography.metaXs.copyWith(
                    fontFeatures: AppTypography.tabularNums,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _StatusBadge(status: _transaksi.statusTransaksi),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final (
      bg,
      fg,
      icon,
      judul,
      deskripsi,
    ) = switch (_transaksi.statusTransaksi) {
      StatusTransaksi.diajukan => (
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
        Icons.pending_actions_rounded,
        'Menunggu Persetujuan Anda',
        'Periksa ketersediaan stok dan alasan pengajuan sebelum memproses.',
      ),
      StatusTransaksi.disetujui => (
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
        Icons.check_circle_outline_rounded,
        'Permintaan Telah Disetujui',
        'Barang siap diserahkan kepada staf untuk konfirmasi penerimaan.',
      ),
      StatusTransaksi.diterima => (
        AppColors.statusReceivedBg,
        AppColors.statusReceivedText,
        Icons.task_alt_rounded,
        'Barang Telah Diterima Staf',
        'Seluruh rangkaian transaksi permintaan ini telah selesai.',
      ),
      StatusTransaksi.ditolak => (
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
        Icons.cancel_outlined,
        'Permintaan Ditolak',
        'Pengajuan ini tidak disetujui oleh Kepala Gudang.',
      ),
    };

    final adaAlasanTolak =
        _transaksi.statusTransaksi == StatusTransaksi.ditolak &&
        _alasanPenolakan != null &&
        _alasanPenolakan!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.screenX),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: AppTypography.cardTitle.copyWith(color: fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      deskripsi,
                      style: AppTypography.bodySm.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (adaAlasanTolak) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(AppRadii.tile),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alasan Penolakan',
                    style: AppTypography.metaXs.copyWith(color: fg),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _alasanPenolakan!.trim(),
                    style: AppTypography.bodySm.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeringatanStok({
    required int stok,
    required int jumlahDiminta,
    required String satuan,
  }) {
    final selisih = jumlahDiminta - stok;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.statusRejectedBg,
        borderRadius: BorderRadius.circular(AppRadii.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: AppColors.statusRejectedText,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Stok tidak mencukupi (kurang $selisih $satuan). Tombol Setujui dinonaktifkan hingga stok tersedia.',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.statusRejectedText,
                fontFeatures: AppTypography.tabularNums,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuPemohon({
    required String namaPemohon,
    required String username,
    required String roleLabel,
    required String divisi,
    required String tanggal,
    required String alasan,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.screenX),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.borderHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Informasi Pemohon', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.avatarBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _inisialNama(namaPemohon),
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.onAvatar,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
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
                    const SizedBox(height: 2),
                    Text(
                      '@$username · $divisi',
                      style: AppTypography.metaXs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.avatarBg,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  roleLabel,
                  style: AppTypography.badgeXs.copyWith(
                    color: AppColors.onAvatar,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _InfoRow(label: 'Tanggal Pengajuan', value: tanggal, tabular: true),
          const SizedBox(height: AppSpacing.md),
          const Text('Alasan Permintaan', style: AppTypography.metaXs),
          const SizedBox(height: AppSpacing.xs),
          Text(
            alasan.trim().isEmpty ? '-' : alasan,
            style: AppTypography.bodySm,
          ),
        ],
      ),
    );
  }

  Widget _buildKartuBarang({
    required bool barangDitemukan,
    required String namaBarang,
    required String kodeBarang,
    required String namaKategori,
    required String namaPemasok,
    required String kodeBarcode,
    required int jumlah,
    required int stok,
    required String satuan,
    required bool stokCukup,
    required bool tampilkanEstimasiSisa,
  }) {
    final sisaStok = stok - jumlah;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.screenX),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.borderHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Informasi Barang', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHero,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 22,
                  color: AppColors.onAvatar,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(namaBarang, style: AppTypography.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      '$kodeBarang · $namaKategori',
                      style: AppTypography.metaXs.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _InfoRow(
            label: 'Jumlah Diminta',
            value: '$jumlah $satuan',
            tabular: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(
            label: 'Stok Tersedia',
            value: barangDitemukan ? '$stok $satuan' : '-',
            tabular: true,
            valueColor: !barangDitemukan
                ? AppColors.inkMuted
                : stokCukup
                ? AppColors.statusReceivedText
                : AppColors.statusRejectedText,
          ),
          if (tampilkanEstimasiSisa && barangDitemukan) ...[
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              label: 'Estimasi Sisa Stok',
              value: stokCukup
                  ? '$sisaStok $satuan'
                  : 'Kurang ${jumlah - stok} $satuan',
              tabular: true,
              valueColor: stokCukup
                  ? AppColors.onSurface
                  : AppColors.statusRejectedText,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(label: 'Pemasok', value: namaPemasok),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(label: 'Kode Barcode', value: kodeBarcode, tabular: true),
        ],
      ),
    );
  }

  Widget _buildBottomActions({required bool bisaSetujui}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        AppSpacing.md,
        AppSpacing.screenX,
        AppSpacing.screenX,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(
          top: BorderSide(color: AppColors.borderHairline, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _tampilkanDialogTolak,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppColors.statusRejectedText,
                side: const BorderSide(
                  color: AppColors.statusRejectedText,
                  width: 1,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text(
                'Tolak',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gap),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: bisaSetujui ? _tampilkanDialogSetujui : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text(
                'Setujui',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogTolakPermintaan extends StatefulWidget {
  const _DialogTolakPermintaan({
    required this.idTransaksi,
    required this.namaBarang,
    required this.namaPemohon,
    required this.jumlahLabel,
  });

  final String idTransaksi;
  final String namaBarang;
  final String namaPemohon;
  final String jumlahLabel;

  @override
  State<_DialogTolakPermintaan> createState() => _DialogTolakPermintaanState();
}

class _DialogTolakPermintaanState extends State<_DialogTolakPermintaan> {
  final _formKey = GlobalKey<FormState>();
  final _alasanController = TextEditingController();

  @override
  void dispose() {
    _alasanController.dispose();
    super.dispose();
  }

  void _kirimPenolakan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_alasanController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceCard,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenX,
        vertical: AppSpacing.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        side: const BorderSide(color: AppColors.borderHairline, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.statusRejectedBg,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                    ),
                    child: const Icon(
                      Icons.cancel_outlined,
                      size: 28,
                      color: AppColors.statusRejectedText,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.screenX),
                const Text(
                  'Tolak Permintaan?',
                  style: AppTypography.sectionTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tuliskan alasan penolakan permintaan ${widget.namaBarang} (${widget.jumlahLabel}) dari ${widget.namaPemohon}.',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHero,
                    borderRadius: BorderRadius.circular(AppRadii.tile),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.idTransaksi,
                        style: AppTypography.metaXs.copyWith(
                          fontFeatures: AppTypography.tabularNums,
                        ),
                      ),
                      const _StatusBadge(status: StatusTransaksi.ditolak),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text('Alasan Penolakan', style: AppTypography.bodySm),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _alasanController,
                  minLines: 2,
                  maxLines: 4,
                  textInputAction: TextInputAction.done,
                  style: AppTypography.bodySm,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Stok sedang dialokasikan untuk kebutuhan prioritas.',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Alasan penolakan wajib diisi.';
                    }
                    if (value.trim().length < 5) {
                      return 'Tuliskan alasan minimal 5 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Alasan akan ditampilkan sebagai keterangan penolakan.',
                  style: AppTypography.metaXs.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gap),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _kirimPenolakan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.statusRejectedText,
                          foregroundColor: AppColors.onPrimary,
                          minimumSize: const Size.fromHeight(44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                        ),
                        child: const Text(
                          'Ya, Tolak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.tabular = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool tabular;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Text(label, style: AppTypography.metaXs)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.bodySm.copyWith(
              color: valueColor ?? AppColors.onSurface,
              fontFeatures: tabular ? AppTypography.tabularNums : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogInfoRow extends StatelessWidget {
  const _DialogInfoRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Text(label, style: AppTypography.metaXs)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(
              fontFeatures: tabular ? AppTypography.tabularNums : null,
            ),
          ),
        ),
      ],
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
