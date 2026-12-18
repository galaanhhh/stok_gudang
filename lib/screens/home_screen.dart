import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/login_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Status pengajuan permintaan barang staf.
enum RequestStatus { pending, approved, rejected, received }

/// Model data dummy untuk item pengajuan aktif di Beranda Staf.
class _DummyRequestItem {
  _DummyRequestItem({
    required this.title,
    required this.quantityLabel,
    required this.dateLabel,
    required this.icon,
    required this.status,
  });

  final String title;
  final String quantityLabel;
  final String dateLabel;
  final IconData icon;
  RequestStatus status;
}

/// Halaman Dasbor / Beranda Staf (layar 2 dari Stitch).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userName = 'Budi Santoso'});

  final String userName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;

  late final List<_DummyRequestItem> _recentRequests = [
    _DummyRequestItem(
      title: 'Kertas A4 80gsm',
      quantityLabel: '5 Rim',
      dateLabel: '09 Des 2026',
      icon: Icons.description_outlined,
      status: RequestStatus.approved,
    ),
    _DummyRequestItem(
      title: 'Kertas Thermal 80mm',
      quantityLabel: '10 Roll',
      dateLabel: '09 Des 2026',
      icon: Icons.receipt_long_outlined,
      status: RequestStatus.pending,
    ),
  ];

  // Angka ringkasan dummy yang sinkron dengan aksi konfirmasi penerimaan.
  final int _pendingCount = 2;
  int _approvedCount = 1;
  final int _rejectedCount = 1;
  int _receivedCount = 14;

  void _confirmReceipt(_DummyRequestItem item) {
    if (item.status != RequestStatus.approved) return;

    setState(() {
      item.status = RequestStatus.received;
      if (_approvedCount > 0) _approvedCount--;
      _receivedCount++;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Penerimaan ${item.title} berhasil dikonfirmasi.'),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.confirm),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
        title: const Text('Keluar Akun?', style: AppTypography.headlineLg),
        content: Text(
          'Anda akan keluar dari sesi ${widget.userName} dan kembali ke halaman login.',
          style: AppTypography.bodySm.copyWith(color: AppColors.inkSecondary),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(100, 42),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _showShortcutFeedback(String featureName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$featureName tersedia pada tahap integrasi penuh.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.mobileMaxWidth,
          ),
          child: _selectedNavIndex == 0
              ? _buildDashboardBody(context)
              : _buildSecondaryTabPlaceholder(),
        ),
      ),
      bottomNavigationBar: _BottomNavBar(
        selectedIndex: _selectedNavIndex,
        onSelected: (index) => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroHeader(
            userName: widget.userName,
            topPadding: topInset + AppSpacing.lg,
            onLogoutPressed: _confirmLogout,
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
                _buildSummarySection(),
                const SizedBox(height: AppSpacing.lg),
                _buildQuickActionsSection(),
                const SizedBox(height: AppSpacing.lg),
                _buildRecentRequestsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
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
                status: RequestStatus.pending,
                icon: Icons.schedule,
                value: _pendingCount,
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _MetricTile(
                status: RequestStatus.approved,
                icon: Icons.thumb_up_outlined,
                value: _approvedCount,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                status: RequestStatus.rejected,
                icon: Icons.cancel_outlined,
                value: _rejectedCount,
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _MetricTile(
                status: RequestStatus.received,
                icon: Icons.check_circle_outline,
                value: _receivedCount,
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
                onTap: () => _showShortcutFeedback('Form Pengajuan Barang'),
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.qr_code_scanner,
                iconColor: AppColors.fab,
                label: 'Scan Barcode',
                onTap: () => _showShortcutFeedback('Pemindai Barcode'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentRequestsSection() {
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
        for (var i = 0; i < _recentRequests.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          _RequestCard(
            item: _recentRequests[i],
            onConfirmReceipt: () => _confirmReceipt(_recentRequests[i]),
          ),
        ],
      ],
    );
  }

  Widget _buildSecondaryTabPlaceholder() {
    final isCatalog = _selectedNavIndex == 1;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenX),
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
                  child: Icon(
                    isCatalog ? Icons.inventory_2_outlined : Icons.history,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isCatalog ? 'Katalog & Stok Barang' : 'Riwayat Permintaan',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Konversi saat ini mencakup layar Login dan Beranda Staf dengan data dummy.',
                  textAlign: TextAlign.center,
                  style: AppTypography.metaXs,
                ),
                const SizedBox(height: AppSpacing.screenX),
                ElevatedButton(
                  onPressed: () => setState(() => _selectedNavIndex = 0),
                  child: const Text('Kembali ke Beranda'),
                ),
              ],
            ),
          ),
        ),
      ),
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

  final RequestStatus status;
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
  const _RequestCard({required this.item, required this.onConfirmReceipt});

  final _DummyRequestItem item;
  final VoidCallback onConfirmReceipt;

  @override
  Widget build(BuildContext context) {
    final showConfirmButton = item.status == RequestStatus.approved;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.screenX),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.confirm),
        border: Border.all(color: AppColors.borderHairline),
      ),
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
                child: Icon(item.icon, size: 22, color: AppColors.onSurface),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppTypography.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      '${item.quantityLabel} · ${item.dateLabel}',
                      style: AppTypography.metaXs.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusBadge(status: item.status),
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
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, this.compact = false});

  final RequestStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, bgColor, textColor) = switch (status) {
      RequestStatus.pending => (
        'Diajukan',
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
      ),
      RequestStatus.approved => (
        'Disetujui',
        AppColors.statusApprovedBg,
        AppColors.statusApprovedText,
      ),
      RequestStatus.rejected => (
        'Ditolak',
        AppColors.statusRejectedBg,
        AppColors.statusRejectedText,
      ),
      RequestStatus.received => (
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
