import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/theme/app_theme.dart';
import 'package:stok_gudang/widgets/logout_dialog.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, this.userName});

  final String? userName;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedNavIndex = 0;
  bool _isSpeedDialOpen = false;

  late final User _currentAdmin = _resolveAdminUser();
  late final List<Barang> _barangs = List<Barang>.of(DummyData.barangs);
  late final List<Pemasok> _pemasoks = List<Pemasok>.of(DummyData.pemasoks);
  late final List<TransaksiPermintaan> _transaksiList =
      List<TransaksiPermintaan>.of(DummyData.transaksiPermintaans);

  User _resolveAdminUser() {
    final defaultAdmin = DummyData.users.firstWhere(
      (user) => user.role == UserRole.kepalaGudang,
      orElse: () => const User(
        idUser: 'usr-001',
        nama: 'Kepala Gudang',
        username: 'kepala.gudang',
        role: UserRole.kepalaGudang,
      ),
    );
    final customName = widget.userName?.trim();
    if (customName != null && customName.isNotEmpty) {
      return defaultAdmin.copyWith(nama: customName);
    }
    return defaultAdmin;
  }

  int _countByStatus(StatusTransaksi status) {
    return _transaksiList
        .where((trx) => trx.statusTransaksi == status)
        .length;
  }

  List<TransaksiPermintaan> get _pendingRequests {
    return _transaksiList
        .where((trx) => trx.statusTransaksi == StatusTransaksi.diajukan)
        .toList();
  }

  void _toggleSpeedDial() {
    setState(() {
      _isSpeedDialOpen = !_isSpeedDialOpen;
    });
  }

  void _closeSpeedDial() {
    if (!_isSpeedDialOpen) return;
    setState(() {
      _isSpeedDialOpen = false;
    });
  }

  void _selectNavTab(int index) {
    setState(() {
      _isSpeedDialOpen = false;
      _selectedNavIndex = index;
    });
  }

  void _updateTransactionStatus(
    TransaksiPermintaan target,
    StatusTransaksi nextStatus,
  ) {
    final index = _transaksiList.indexWhere(
      (item) => item.idTransaksi == target.idTransaksi,
    );
    if (index == -1) return;

    setState(() {
      _transaksiList[index] = target.copyWith(statusTransaksi: nextStatus);
    });

    final barang = DummyData.findBarangById(target.idBarang);
    final namaBarang = barang?.namaBarang ?? 'Barang';
    final statusLabel =
        nextStatus == StatusTransaksi.disetujui ? 'disetujui' : 'ditolak';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Permintaan $namaBarang telah $statusLabel.'),
        ),
      );
  }

  void _openReviewSheet(TransaksiPermintaan trx) {
    final requester = DummyData.findUserById(trx.idUser);
    final barang = DummyData.findBarangById(trx.idBarang);
    final satuan = DummyData.satuanBarang(trx.idBarang);
    final divisi = DummyData.divisiUser(trx.idUser);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.confirm),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tinjau Permintaan Barang',
                        style: AppTypography.headlineLg,
                      ),
                    ),
                    _StatusBadge(status: trx.statusTransaksi),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  barang?.namaBarang ?? 'Barang Gudang',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${barang?.kodeBarang ?? '-'} · ${trx.jumlahPermintaan} $satuan · Pemohon: ${requester?.nama ?? 'Staf'} ($divisi)',
                  style: AppTypography.metaXs.copyWith(
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHero,
                    borderRadius: BorderRadius.circular(AppRadii.tile),
                  ),
                  child: Text(
                    trx.alasanPermintaan,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.onSurfaceHero,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _updateTransactionStatus(trx, StatusTransaksi.ditolak);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          foregroundColor: AppColors.statusRejectedText,
                        ),
                        child: const Text('Tolak'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gap),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _updateTransactionStatus(
                            trx,
                            StatusTransaksi.disetujui,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Setujui'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final navTotalHeight = AppSpacing.navHeight + bottomInset;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.mobileMaxWidth,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _selectedNavIndex == 0
                        ? _buildDashboardBody(context, navTotalHeight)
                        : _buildSecondaryTabPlaceholder(navTotalHeight),
                  ),
                  Positioned.fill(
                    bottom: navTotalHeight,
                    child: IgnorePointer(
                      ignoring: !_isSpeedDialOpen,
                      child: AnimatedOpacity(
                        opacity: _isSpeedDialOpen ? 1.0 : 0.0,
                        duration: _isSpeedDialOpen
                            ? AppMotion.surfaceEnter
                            : AppMotion.surfaceExit,
                        curve: _isSpeedDialOpen
                            ? AppMotion.surfaceEnterCurve
                            : AppMotion.surfaceExitCurve,
                        child: _SpeedDialOverlay(
                          onDismiss: _closeSpeedDial,
                          onBarangTap: () => _selectNavTab(1),
                          onPermintaanTap: () => _selectNavTab(3),
                          onPemasokTap: () => _selectNavTab(2),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _AdminBottomNavBar(
                      selectedIndex: _selectedNavIndex,
                      isSpeedDialOpen: _isSpeedDialOpen,
                      bottomInset: bottomInset,
                      onTabSelected: _selectNavTab,
                      onFabPressed: _toggleSpeedDial,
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

  Widget _buildDashboardBody(BuildContext context, double navTotalHeight) {
    final topInset = MediaQuery.paddingOf(context).top;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: navTotalHeight + AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AdminHeroHeader(
            userName: _currentAdmin.nama,
            initials: _currentAdmin.inisial,
            topPadding: topInset + AppSpacing.lg,
            onLogoutPressed: () => LogoutDialog.confirmAndLogout(
              context,
              userName: _currentAdmin.nama,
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
                _buildMasterSummarySection(),
                const SizedBox(height: AppSpacing.lg),
                _buildRequestStatusSection(),
                const SizedBox(height: AppSpacing.lg),
                _buildIncomingRequestsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasterSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          icon: Icons.storage_outlined,
          title: 'Ringkasan Data Master',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MasterMetricCard(
                icon: Icons.inventory_2_outlined,
                label: 'Total Barang',
                value: _barangs.length,
                onTap: () => _selectNavTab(1),
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _MasterMetricCard(
                icon: Icons.local_shipping_outlined,
                label: 'Total Pemasok',
                value: _pemasoks.length,
                onTap: () => _selectNavTab(2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRequestStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          icon: Icons.assignment_outlined,
          title: 'Status Permintaan Barang',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatusMetricCard(
                status: StatusTransaksi.diajukan,
                icon: Icons.schedule,
                value: _countByStatus(StatusTransaksi.diajukan),
                onTap: () => _selectNavTab(3),
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _StatusMetricCard(
                status: StatusTransaksi.disetujui,
                icon: Icons.thumb_up_outlined,
                value: _countByStatus(StatusTransaksi.disetujui),
                onTap: () => _selectNavTab(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap),
        Row(
          children: [
            Expanded(
              child: _StatusMetricCard(
                status: StatusTransaksi.ditolak,
                icon: Icons.cancel_outlined,
                value: _countByStatus(StatusTransaksi.ditolak),
                onTap: () => _selectNavTab(3),
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _StatusMetricCard(
                status: StatusTransaksi.diterima,
                icon: Icons.check_circle_outline,
                value: _countByStatus(StatusTransaksi.diterima),
                onTap: () => _selectNavTab(3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIncomingRequestsSection() {
    final pendingList = _pendingRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _SectionHeading(
                icon: Icons.inbox_outlined,
                title: 'Pengajuan Terbaru Masuk',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            InkWell(
              onTap: () => _selectNavTab(3),
              borderRadius: BorderRadius.circular(6.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                child: Text(
                  'Semua',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (pendingList.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.screenX),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 28,
                  color: AppColors.inkSecondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Semua pengajuan masuk telah ditinjau.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < pendingList.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            _IncomingRequestCard(
              transaksi: pendingList[i],
              onReviewPressed: () => _openReviewSheet(pendingList[i]),
            ),
          ],
      ],
    );
  }

  Widget _buildSecondaryTabPlaceholder(double navTotalHeight) {
    final (icon, title, subtitle) = switch (_selectedNavIndex) {
      1 => (
        Icons.inventory_2_outlined,
        'Daftar & Stok Barang',
        'Terdapat ${_barangs.length} data barang master yang siap dikelola pada tahap integrasi penuh.',
      ),
      2 => (
        Icons.local_shipping_outlined,
        'Daftar Data Master Pemasok',
        'Terdapat ${_pemasoks.length} pemasok terdaftar yang siap dikelola pada tahap integrasi penuh.',
      ),
      _ => (
        Icons.assignment_outlined,
        'Daftar Permintaan Masuk',
        'Terdapat ${_transaksiList.length} transaksi permintaan barang untuk ditinjau pada tahap integrasi penuh.',
      ),
    };

    return SafeArea(
      bottom: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenX,
            AppSpacing.screenX,
            AppSpacing.screenX,
            navTotalHeight + AppSpacing.screenX,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.confirm),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHero,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                  ),
                  child: Icon(icon, color: AppColors.onSurface),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.metaXs,
                ),
                const SizedBox(height: AppSpacing.screenX),
                ElevatedButton(
                  onPressed: () => _selectNavTab(0),
                  child: const Text('Kembali ke Dasbor'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminHeroHeader extends StatelessWidget {
  const _AdminHeroHeader({
    required this.userName,
    required this.initials,
    required this.topPadding,
    required this.onLogoutPressed,
  });

  final String userName;
  final String initials;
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: AppColors.fab,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Halo, $userName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onAvatar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.avatarBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onAvatar,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Pantau stok & setujui permintaan masuk',
            style: AppTypography.heroPrompt,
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

class _MasterMetricCard extends StatelessWidget {
  const _MasterMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHero,
      borderRadius: BorderRadius.circular(AppRadii.metric),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.metric),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.onSurface),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metaXs.copyWith(
                        color: AppColors.onAvatar,
                      ),
                    ),
                    Text(
                      '$value',
                      style: AppTypography.headlineLg.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusMetricCard extends StatelessWidget {
  const _StatusMetricCard({
    required this.status,
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final StatusTransaksi status;
  final IconData icon;
  final int value;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: _StatusBadge(status: status)),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(icon, size: 16, color: AppColors.inkSecondary),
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
        ),
      ),
    );
  }
}

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({
    required this.transaksi,
    required this.onReviewPressed,
  });

  final TransaksiPermintaan transaksi;
  final VoidCallback onReviewPressed;

  @override
  Widget build(BuildContext context) {
    final user = DummyData.findUserById(transaksi.idUser);
    final barang = DummyData.findBarangById(transaksi.idBarang);
    final divisi = DummyData.divisiUser(transaksi.idUser);
    final satuan = DummyData.satuanBarang(transaksi.idBarang);
    final icon = transaksi.idBarang == 'brg-001'
        ? Icons.receipt_long_outlined
        : Icons.inventory_2_outlined;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.avatarBg,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        user?.inisial ?? 'ST',
                        style: AppTypography.metaXs.copyWith(
                          color: AppColors.onAvatar,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${user?.nama ?? 'Staf Gudang'} · $divisi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusBadge(status: transaksi.statusTransaksi),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHero,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: Icon(icon, size: 20, color: AppColors.onSurface),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barang?.namaBarang ?? 'Barang Gudang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle,
                    ),
                    Text(
                      '${barang?.kodeBarang ?? '-'} · ${transaksi.jumlahPermintaan} $satuan',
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
              OutlinedButton(
                onPressed: onReviewPressed,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Tinjau'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final StatusTransaksi status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      StatusTransaksi.diajukan => (
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
      ),
      StatusTransaksi.disetujui => (
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
      ),
      StatusTransaksi.ditolak => (
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
      ),
      StatusTransaksi.diterima => (
        AppColors.statusReceivedBg,
        AppColors.statusReceivedText,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.badgeXs.copyWith(color: textColor),
      ),
    );
  }
}

class _SpeedDialOverlay extends StatelessWidget {
  const _SpeedDialOverlay({
    required this.onDismiss,
    required this.onBarangTap,
    required this.onPermintaanTap,
    required this.onPemasokTap,
  });

  final VoidCallback onDismiss;
  final VoidCallback onBarangTap;
  final VoidCallback onPermintaanTap;
  final VoidCallback onPemasokTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDismiss,
      child: Container(
        color: AppColors.scrim.withValues(alpha: 0.8),
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(
          left: AppSpacing.screenX,
          right: AppSpacing.screenX,
          bottom: AppSpacing.xl + AppSpacing.lg,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _SpeedDialActionButton(
                icon: Icons.inventory_2_outlined,
                label: 'Barang',
                onTap: onBarangTap,
              ),
              const SizedBox(width: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: _SpeedDialActionButton(
                  icon: Icons.assignment_outlined,
                  label: 'Permintaan',
                  onTap: onPermintaanTap,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              _SpeedDialActionButton(
                icon: Icons.store_outlined,
                label: 'Pemasok',
                onTap: onPemasokTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeedDialActionButton extends StatelessWidget {
  const _SpeedDialActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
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
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Icon(icon, size: 24, color: AppColors.onSurface),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _AdminBottomNavBar extends StatelessWidget {
  const _AdminBottomNavBar({
    required this.selectedIndex,
    required this.isSpeedDialOpen,
    required this.bottomInset,
    required this.onTabSelected,
    required this.onFabPressed,
  });

  final int selectedIndex;
  final bool isSpeedDialOpen;
  final double bottomInset;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onFabPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.borderHairline)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: AppSpacing.navHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              _AdminNavItem(
                icon: selectedIndex == 0
                    ? Icons.dashboard
                    : Icons.dashboard_outlined,
                label: 'Dasbor',
                isActive: selectedIndex == 0,
                onTap: () => onTabSelected(0),
              ),
              _AdminNavItem(
                icon: selectedIndex == 1
                    ? Icons.inventory_2
                    : Icons.inventory_2_outlined,
                label: 'Barang',
                isActive: selectedIndex == 1,
                onTap: () => onTabSelected(1),
              ),
              Transform.translate(
                offset: const Offset(0, -AppSpacing.sm),
                child: Container(
                  width: 52,
                  height: 52,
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
                      onTap: onFabPressed,
                      customBorder: const CircleBorder(),
                      child: AnimatedSwitcher(
                        duration: AppMotion.stateChange,
                        switchInCurve: AppMotion.stateChangeCurve,
                        switchOutCurve: AppMotion.stateChangeCurve,
                        child: Icon(
                          isSpeedDialOpen ? Icons.close : Icons.add,
                          key: ValueKey<bool>(isSpeedDialOpen),
                          size: 24,
                          color: AppColors.fabIcon,
                          semanticLabel: isSpeedDialOpen
                              ? 'Tutup menu aksi cepat'
                              : 'Buka menu aksi cepat',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _AdminNavItem(
                icon: selectedIndex == 2
                    ? Icons.local_shipping
                    : Icons.local_shipping_outlined,
                label: 'Pemasok',
                isActive: selectedIndex == 2,
                onTap: () => onTabSelected(2),
              ),
              _AdminNavItem(
                icon: selectedIndex == 3
                    ? Icons.assignment
                    : Icons.assignment_outlined,
                label: 'Permintaan',
                isActive: selectedIndex == 3,
                onTap: () => onTabSelected(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminNavItem extends StatelessWidget {
  const _AdminNavItem({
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
