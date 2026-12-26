import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/shared/barcode_scanner_screen.dart';
import 'package:stok_gudang/screens/staf/detail_transaksi_staf_screen.dart';
import 'package:stok_gudang/screens/staf/form_pengajuan_screen.dart';
import 'package:stok_gudang/screens/staf/katalog_staf_screen.dart';
import 'package:stok_gudang/screens/staf/riwayat_staf_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';
import 'package:stok_gudang/widgets/logout_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.userName = 'Budi Santoso',
    this.currentUserId = 'usr-002',
  });

  final String userName;
  final String currentUserId;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    GudangStore.instance.setActiveUser(widget.currentUserId);
    GudangStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    GudangStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _formatTanggal(DateTime tanggal) {
    const bulan = [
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
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '$hari ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  void _confirmReceipt(TransaksiPermintaan item, String namaBarang) {
    if (item.statusTransaksi != StatusTransaksi.disetujui) return;

    GudangStore.instance.updateStatusTransaksi(
      idTransaksi: item.idTransaksi,
      statusBaru: StatusTransaksi.diterima,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Penerimaan $namaBarang berhasil dikonfirmasi.'),
        ),
      );
  }

  Future<void> _openFormPengajuan({BarangStaf? barangAwal}) async {
    final aksi = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => FormPengajuanScreen(
          barangAwal: barangAwal,
          daftarBarang: GudangStore.instance.toBarangStafList(),
          currentUserId: widget.currentUserId,
          kembalikanAksi: true,
        ),
      ),
    );
    if (mounted && aksi == 'riwayat') {
      setState(() => _selectedNavIndex = 2);
    }
  }

  Future<void> _openBarcodeScanner() async {
    final kode = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const BarcodeScannerScreen()),
    );
    if (!mounted || kode == null || kode.trim().isEmpty) return;

    final normalized = kode.trim();
    final daftar = GudangStore.instance.toBarangStafList();
    BarangStaf? cocok;
    for (final item in daftar) {
      if (item.kodeBarcode.trim() == normalized ||
          item.kode.trim() == normalized) {
        cocok = item;
        break;
      }
    }

    if (cocok == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Kode barcode $normalized belum terdaftar di katalog.',
            ),
          ),
        );
      return;
    }

    await _openFormPengajuan(barangAwal: cocok);
  }

  @override
  Widget build(BuildContext context) {
    final store = GudangStore.instance;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth,
          ),
          child: switch (_selectedNavIndex) {
            1 => KatalogStafScreen(barang: store.toBarangStafList()),
            2 => RiwayatStafScreen(currentUserId: widget.currentUserId),
            _ => _buildDashboardBody(context, store),
          },
        ),
      ),
      bottomNavigationBar: _BottomNavBar(
        selectedIndex: _selectedNavIndex,
        onSelected: (index) => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context, GudangStore store) {
    final topInset = MediaQuery.paddingOf(context).top;
    final myTransactions = store.transaksiByUser(widget.currentUserId)
      ..sort((a, b) => b.tanggalPengajuan.compareTo(a.tanggalPengajuan));

    final pendingCount = myTransactions
        .where((trx) => trx.statusTransaksi == StatusTransaksi.diajukan)
        .length;
    final approvedCount = myTransactions
        .where((trx) => trx.statusTransaksi == StatusTransaksi.disetujui)
        .length;
    final rejectedCount = myTransactions
        .where((trx) => trx.statusTransaksi == StatusTransaksi.ditolak)
        .length;
    final receivedCount = myTransactions
        .where((trx) => trx.statusTransaksi == StatusTransaksi.diterima)
        .length;

    final recentRequests = myTransactions.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroHeader(
            userName: widget.userName,
            topPadding: topInset + AppSpacing.lg,
            onLogoutPressed: () => LogoutDialog.confirmAndLogout(
              context,
              userName: widget.userName,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenX,
              AppSpacing.screenX,
              AppSpacing.screenX,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummarySection(
                  pendingCount: pendingCount,
                  approvedCount: approvedCount,
                  rejectedCount: rejectedCount,
                  receivedCount: receivedCount,
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildQuickActionsSection(),
                const SizedBox(height: AppSpacing.lg),
                _buildRecentRequestsSection(store, recentRequests),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection({
    required int pendingCount,
    required int approvedCount,
    required int rejectedCount,
    required int receivedCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          icon: Icons.analytics_outlined,
          title: 'Ringkasan Pengajuan Saya',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                status: StatusTransaksi.diajukan,
                icon: Icons.schedule,
                value: pendingCount,
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _MetricTile(
                status: StatusTransaksi.disetujui,
                icon: Icons.thumb_up_outlined,
                value: approvedCount,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                status: StatusTransaksi.ditolak,
                icon: Icons.cancel_outlined,
                value: rejectedCount,
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _MetricTile(
                status: StatusTransaksi.diterima,
                icon: Icons.check_circle_outline,
                value: receivedCount,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(icon: Icons.bolt, title: 'Pintasan Cepat'),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.post_add_outlined,
                iconColor: AppColors.onSurface,
                label: 'Ajukan Barang',
                onTap: () => _openFormPengajuan(),
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.qr_code_scanner,
                iconColor: AppColors.fab,
                label: 'Scan Barcode',
                onTap: _openBarcodeScanner,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentRequestsSection(
    GudangStore store,
    List<TransaksiPermintaan> recentRequests,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _SectionHeading(
                icon: Icons.assignment_outlined,
                title: 'Pengajuan Aktif Terbaru',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            InkWell(
              onTap: () => setState(() => _selectedNavIndex = 2),
              borderRadius: BorderRadius.circular(6.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                child: Text(
                  'Lihat Semua',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (recentRequests.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.screenX),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.confirm),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Belum ada pengajuan barang.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => _openFormPengajuan(),
                  child: const Text('Ajukan Barang'),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < recentRequests.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            Builder(
              builder: (_) {
                final trx = recentRequests[i];
                final barang = store.findBarangById(trx.idBarang);
                final namaBarang = barang?.namaBarang ?? 'Barang Gudang';
                final satuan = store.satuanBarang(trx.idBarang);
                final ikon = barang != null
                    ? store.toBarangStaf(barang).ikon
                    : Icons.inventory_2_outlined;
                return _RequestCard(
                  item: trx,
                  title: namaBarang,
                  quantityLabel: '${trx.jumlahPermintaan} $satuan',
                  dateLabel: _formatTanggal(trx.tanggalPengajuan),
                  icon: ikon,
                  onTap: () async {
                    final hasil = await Navigator.of(
                      context,
                    ).push<TransaksiPermintaan>(
                      MaterialPageRoute<TransaksiPermintaan>(
                        builder: (_) =>
                            DetailTransaksiStafScreen(transaksi: trx),
                      ),
                    );
                    if (hasil != null && mounted) {
                      GudangStore.instance.updateStatusTransaksi(
                        idTransaksi: hasil.idTransaksi,
                        statusBaru: hasil.statusTransaksi,
                      );
                    }
                  },
                  onConfirmReceipt: () => _confirmReceipt(trx, namaBarang),
                );
              },
            ),
          ],
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.userName,
    required this.topPadding,
    required this.onLogoutPressed,
  });

  final String userName;
  final double topPadding;
  final VoidCallback onLogoutPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        topPadding,
        AppSpacing.screenX,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHero,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: AppColors.fab,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Halo, $userName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.avatarBg,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: Text(
                    'Staf',
                    style: AppTypography.badgeXs.copyWith(
                      color: AppColors.onAvatar,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Material(
            color: AppColors.surfaceCard,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.borderHairline),
            ),
            child: InkWell(
              onTap: onLogoutPressed,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  Icons.logout,
                  size: 18,
                  color: AppColors.onSurface,
                  semanticLabel: 'Keluar akun',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.onSurface),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.sectionTitle,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.status,
    required this.icon,
    required this.value,
  });

  final StatusTransaksi status;
  final IconData icon;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceHero,
        borderRadius: BorderRadius.circular(AppRadii.metric),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: _StatusBadge(status: status, compact: true)),
              const SizedBox(width: AppSpacing.xs),
              Icon(icon, size: 16, color: AppColors.onAvatar),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$value',
            style: AppTypography.headlineLg.copyWith(
              fontFeatures: AppTypography.tabularNums,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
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
          padding: const EdgeInsets.all(AppSpacing.screenX),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: iconColor),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.cardTitle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.item,
    required this.title,
    required this.quantityLabel,
    required this.dateLabel,
    required this.icon,
    required this.onTap,
    required this.onConfirmReceipt,
  });

  final TransaksiPermintaan item;
  final String title;
  final String quantityLabel;
  final String dateLabel;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onConfirmReceipt;

  @override
  Widget build(BuildContext context) {
    final showConfirmButton = item.statusTransaksi == StatusTransaksi.disetujui;

    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        side: const BorderSide(color: AppColors.borderHairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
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
                    child: Icon(icon, size: 22, color: AppColors.onSurface),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTypography.cardTitle),
                        const SizedBox(height: 2),
                        Text(
                          '$quantityLabel · $dateLabel',
                          style: AppTypography.metaXs.copyWith(
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StatusBadge(status: item.statusTransaksi),
                ],
              ),
              if (showConfirmButton) ...[
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: onConfirmReceipt,
                  child: const Text('Konfirmasi Penerimaan'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, this.compact = false});

  final StatusTransaksi status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, bgColor, textColor) = switch (status) {
      StatusTransaksi.diajukan => (
        'Diajukan',
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
      ),
      StatusTransaksi.disetujui => (
        'Disetujui',
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
      ),
      StatusTransaksi.ditolak => (
        'Ditolak',
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
      ),
      StatusTransaksi.diterima => (
        'Diterima',
        AppColors.statusReceivedBg,
        AppColors.statusReceivedText,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        label,
        style: AppTypography.badgeXs.copyWith(color: textColor),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.borderHairline)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth,
          ),
          child: SizedBox(
            height: AppSpacing.navHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenX,
              ),
              child: Row(
                children: [
                  _NavItem(
                    icon: selectedIndex == 0 ? Icons.home : Icons.home_outlined,
                    label: 'Beranda',
                    isActive: selectedIndex == 0,
                    onTap: () => onSelected(0),
                  ),
                  _NavItem(
                    icon: selectedIndex == 1
                        ? Icons.inventory_2
                        : Icons.inventory_2_outlined,
                    label: 'Katalog Barang',
                    isActive: selectedIndex == 1,
                    onTap: () => onSelected(1),
                  ),
                  _NavItem(
                    icon: Icons.history,
                    label: 'Riwayat',
                    isActive: selectedIndex == 2,
                    onTap: () => onSelected(2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.onSurface : AppColors.inkSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.badgeXs.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}