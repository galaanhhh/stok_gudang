import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class DetailTransaksiStafScreen extends StatefulWidget {
  const DetailTransaksiStafScreen({
    super.key,
    required this.transaksi,
    this.alasanPenolakanAwal,
  });

  final TransaksiPermintaan transaksi;
  final String? alasanPenolakanAwal;

  @override
  State<DetailTransaksiStafScreen> createState() =>
      _DetailTransaksiStafScreenState();
}

class _DetailTransaksiStafScreenState extends State<DetailTransaksiStafScreen> {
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
  bool _sudahDiubah = false;

  @override
  void initState() {
    super.initState();
    _transaksi = widget.transaksi;
  }

  String _formatTanggalLengkap(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = _namaBulan[tanggal.month - 1];
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');
    return '$hari $bulan ${tanggal.year}, $jam:$menit WIB';
  }

  Future<void> _tampilkanDialogKonfirmasi() async {
    final barang = GudangStore.instance.findBarangById(_transaksi.idBarang);
    final satuan = GudangStore.instance.satuanBarang(_transaksi.idBarang);
    final namaBarang = barang?.namaBarang ?? 'barang ini';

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
                      color: AppColors.statusReceivedBg,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      size: 28,
                      color: AppColors.statusReceivedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.screenX),
                  const Text(
                    'Konfirmasi Penerimaan Barang',
                    style: AppTypography.sectionTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pastikan kamu sudah menerima fisik barang $namaBarang sebanyak ${_transaksi.jumlahPermintaan} $satuan dalam kondisi baik.',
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
                              status: StatusTransaksi.diterima,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '$namaBarang · ${_transaksi.jumlahPermintaan} $satuan',
                          style: AppTypography.bodySm.copyWith(
                            fontFeatures: AppTypography.tabularNums,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                            'Ya, Diterima',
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
          statusTransaksi: StatusTransaksi.diterima,
        );
        _sudahDiubah = true;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Status permintaan berhasil diubah menjadi Diterima.',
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

  void _kembali() {
    Navigator.of(context).pop(_sudahDiubah ? _transaksi : null);
  }

  @override
  Widget build(BuildContext context) {
    final barang = GudangStore.instance.findBarangById(_transaksi.idBarang);
    final pemohon = GudangStore.instance.findUserById(_transaksi.idUser);
    final kategori = barang != null
        ? GudangStore.instance.findKategoriById(barang.idKategori)
        : null;
    final satuan = GudangStore.instance.satuanBarang(_transaksi.idBarang);
    final divisi = GudangStore.instance.divisiUser(_transaksi.idUser);
    final alasanAwal = widget.alasanPenolakanAwal?.trim();
    final alasanPenolakan = (alasanAwal != null && alasanAwal.isNotEmpty)
        ? alasanAwal
        : GudangStore.instance.alasanPenolakanUntuk(_transaksi.idTransaksi);
    final bisaKonfirmasi =
        _transaksi.statusTransaksi == StatusTransaksi.disetujui;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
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
                          _buildStatusBanner(alasanPenolakan: alasanPenolakan),
                          const SizedBox(height: AppSpacing.md),
                          _buildKartuBarang(
                            namaBarang:
                                barang?.namaBarang ?? 'Barang tidak ditemukan',
                            kodeBarang: barang?.kodeBarang ?? '-',
                            namaKategori: kategori?.namaKategori ?? '-',
                            kodeBarcode: barang?.kodeBarcode ?? '-',
                            jumlah: _transaksi.jumlahPermintaan,
                            satuan: satuan,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildKartuInformasi(
                            namaPemohon: pemohon?.nama ?? 'Staf Gudang',
                            divisi: divisi,
                            tanggal: _formatTanggalLengkap(
                              _transaksi.tanggalPengajuan,
                            ),
                            alasan: _transaksi.alasanPermintaan,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (bisaKonfirmasi) _buildBottomAction(),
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

  Widget _buildStatusBanner({String? alasanPenolakan}) {
    final alasanBersih = alasanPenolakan?.trim() ?? '';
    final adaAlasanTolak =
        _transaksi.statusTransaksi == StatusTransaksi.ditolak &&
        alasanBersih.isNotEmpty;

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
        Icons.schedule_rounded,
        'Menunggu Persetujuan',
        'Permintaan sedang ditinjau oleh Kepala Gudang.',
      ),
      StatusTransaksi.disetujui => (
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
        Icons.check_circle_outline_rounded,
        'Permintaan Disetujui',
        'Silakan ambil barang di gudang lalu konfirmasi penerimaan.',
      ),
      StatusTransaksi.diterima => (
        AppColors.statusReceivedBg,
        AppColors.statusReceivedText,
        Icons.task_alt_rounded,
        'Barang Telah Diterima',
        'Transaksi selesai dan barang telah diterima oleh pemohon.',
      ),
      StatusTransaksi.ditolak => (
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
        Icons.cancel_outlined,
        'Permintaan Ditolak',
        adaAlasanTolak
            ? 'Pengajuan ini tidak disetujui oleh Kepala Gudang.'
            : 'Permintaan tidak disetujui. Hubungi Kepala Gudang untuk detailnya.',
      ),
    };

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
                    alasanBersih,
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

  Widget _buildKartuBarang({
    required String namaBarang,
    required String kodeBarang,
    required String namaKategori,
    required String kodeBarcode,
    required int jumlah,
    required String satuan,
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
          _InfoRow(label: 'Kode Barcode', value: kodeBarcode, tabular: true),
        ],
      ),
    );
  }

  Widget _buildKartuInformasi({
    required String namaPemohon,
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
          const Text('Rincian Pengajuan', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          _InfoRow(label: 'Pemohon', value: namaPemohon),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(label: 'Unit / Divisi', value: divisi),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(label: 'Tanggal Pengajuan', value: tanggal, tabular: true),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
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

  Widget _buildBottomAction() {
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
      child: ElevatedButton.icon(
        onPressed: _tampilkanDialogKonfirmasi,
        icon: const Icon(Icons.check_rounded, size: 18),
        label: const Text(
          'Konfirmasi Barang Diterima',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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