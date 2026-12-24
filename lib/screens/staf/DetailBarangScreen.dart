import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/staf/FormPengajuanScreen.dart';
import 'package:stok_gudang/screens/staf/BarangStaf.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Detail informasi barang yang dipilih dari katalog staf.
class DetailBarangScreen extends StatelessWidget {
  const DetailBarangScreen({super.key, required this.barang});

  final BarangStaf barang;

  @override
  Widget build(BuildContext context) {
    final stokRendah = barang.stok <= 5;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Detail Barang', style: AppTypography.sectionTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, AppSpacing.sm, AppSpacing.screenX, AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
                        decoration: BoxDecoration(color: AppColors.surfaceHero, borderRadius: BorderRadius.circular(AppRadii.card)),
                        child: Column(children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.tile)),
                            child: Icon(barang.ikon, size: 27, color: AppColors.onSurface),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(barang.nama, textAlign: TextAlign.center, style: AppTypography.headlineLg),
                          const SizedBox(height: AppSpacing.xs),
                          Text(barang.kode, style: AppTypography.metaXs.copyWith(fontFeatures: AppTypography.tabularNums)),
                          const SizedBox(height: AppSpacing.sm),
                          _StatusStok(stok: barang.stok, satuan: barang.satuan, rendah: stokRendah),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(children: [
                        Expanded(child: _InfoTile(label: 'Kode Barang', value: barang.kode)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: _InfoTile(label: 'Kategori', value: barang.kategori)),
                      ]),
                      const SizedBox(height: AppSpacing.sm),
                      Row(children: [
                        Expanded(child: _InfoTile(label: 'Kode Barcode', value: barang.kodeBarcode, tabular: true)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: _InfoTile(label: 'Pemasok', value: barang.pemasok)),
                      ]),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.card), border: Border.all(color: AppColors.borderHairline)),
                        child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Ketersediaan Stok', style: AppTypography.bodySm),
                            const SizedBox(height: 3),
                            Text('Siap diajukan oleh staf', style: AppTypography.metaXs),
                          ])),
                          Text('${barang.stok} ${barang.satuan}', style: AppTypography.metricValue.copyWith(fontSize: 18, color: stokRendah ? AppColors.statusRejectedText : AppColors.onSurface)),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.card), border: Border.all(color: AppColors.borderHairline)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.info_outline, size: 18, color: AppColors.inkSecondary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(stokRendah ? 'Stok barang terbatas. Pastikan jumlah permintaan tidak melebihi stok tersedia.' : 'Periksa kembali satuan dan jumlah stok sebelum mengajukan permintaan.', style: AppTypography.metaXs.copyWith(color: AppColors.inkSecondary))),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, AppSpacing.md, AppSpacing.screenX, AppSpacing.md),
                  decoration: const BoxDecoration(color: AppColors.surfaceCard, border: Border(top: BorderSide(color: AppColors.borderHairline))),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: barang.stok <= 0 ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FormPengajuanScreen(barangAwal: barang))),
                      icon: const Icon(Icons.post_add_outlined, size: 18),
                      label: const Text('Ajukan Barang Ini'),
                    ),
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.tabular = false});
  final String label;
  final String value;
  final bool tabular;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 68),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.tile), border: Border.all(color: AppColors.borderHairline)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTypography.metaXs),
      const SizedBox(height: AppSpacing.xs),
      Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(fontFeatures: tabular ? AppTypography.tabularNums : null)),
    ]),
  );
}

class _StatusStok extends StatelessWidget {
  const _StatusStok({required this.stok, required this.satuan, required this.rendah});
  final int stok;
  final String satuan;
  final bool rendah;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
    decoration: BoxDecoration(color: rendah ? AppColors.statusRejectedBg : AppColors.statusReceivedBg, borderRadius: BorderRadius.circular(AppRadii.full)),
    child: Text('${rendah ? 'Stok Terbatas' : 'Tersedia'} · $stok $satuan', style: AppTypography.badgeXs.copyWith(color: rendah ? AppColors.statusRejectedText : AppColors.statusReceivedText, fontFeatures: AppTypography.tabularNums)),
  );
}
