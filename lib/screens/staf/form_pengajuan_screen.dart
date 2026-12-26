import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/shared/barcode_scanner_screen.dart';
import 'package:stok_gudang/screens/staf/katalog_staf_screen.dart';
import 'package:stok_gudang/services/gudang_store.dart';
import 'package:stok_gudang/theme/app_theme.dart';

class FormPengajuanScreen extends StatefulWidget {
  const FormPengajuanScreen({
    super.key,
    this.barangAwal,
    this.daftarBarang,
    this.currentUserId,
    this.kembalikanAksi = false,
  });

  final BarangStaf? barangAwal;
  final List<BarangStaf>? daftarBarang;
  final String? currentUserId;
  final bool kembalikanAksi;

  @override
  State<FormPengajuanScreen> createState() => _FormPengajuanScreenState();
}

class _FormPengajuanScreenState extends State<FormPengajuanScreen> {
  final _searchController = TextEditingController();
  final _alasanController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final List<BarangStaf> _barang;
  BarangStaf? _terpilih;
  int _jumlah = 0;
  bool _menampilkanHasil = false;

  @override
  void initState() {
    super.initState();
    _barang = widget.daftarBarang ?? BarangStaf.contoh;
    _terpilih = widget.barangAwal;
    _jumlah = _terpilih == null ? 0 : 1;
    _searchController.addListener(() => setState(() => _menampilkanHasil = _searchController.text.trim().isNotEmpty));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  List<BarangStaf> get _hasilCari {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return _barang.where((b) => b.nama.toLowerCase().contains(query) || b.kode.toLowerCase().contains(query) || b.kodeBarcode.contains(query)).toList();
  }

  void _pilihBarang(BarangStaf barang) {
    setState(() {
      _terpilih = barang;
      _jumlah = barang.stok > 0 ? 1 : 0;
      _searchController.clear();
      _menampilkanHasil = false;
    });
  }

  Future<void> _bukaScanner() async {
    final kode = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (_) => const BarcodeScannerScreen()));
    if (!mounted || kode == null || kode.trim().isEmpty) return;
    final hasil = _barang.where((b) => b.kodeBarcode == kode.trim() || b.kode == kode.trim()).toList();
    if (hasil.isEmpty) {
      await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
        title: const Text('Barang Tidak Terdaftar', style: AppTypography.sectionTitle),
        content: Text('Kode barcode $kode belum terdaftar di katalog. Silakan cari barang secara manual.', style: AppTypography.bodySm),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Mengerti'))],
      ));
      return;
    }
    _pilihBarang(hasil.first);
  }

  void _ubahJumlah(int perubahan) {
    if (_terpilih == null) return;
    final berikutnya = (_jumlah + perubahan).clamp(0, _terpilih!.stok);
    setState(() => _jumlah = berikutnya);
  }

  Future<void> _kirimPermintaan() async {
    if (_terpilih == null) {
      _beriPesan('Pilih barang terlebih dahulu.');
      return;
    }
    if (_jumlah < 1 || _jumlah > _terpilih!.stok) {
      _beriPesan('Jumlah permintaan harus sesuai stok yang tersedia.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final transaksi = GudangStore.instance.tambahPengajuan(
      idUser: widget.currentUserId ?? GudangStore.instance.activeUserId,
      idBarang: _terpilih!.id,
      jumlahPermintaan: _jumlah,
      alasanPermintaan: _alasanController.text.trim(),
    );
    final aksi = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => _KonfirmasiPengajuanScreen(
          idTransaksi: transaksi.idTransaksi,
          barang: _terpilih!,
          jumlah: _jumlah,
        ),
      ),
    );
    if (!mounted) return;
    if (widget.kembalikanAksi) {
      Navigator.of(context).pop(aksi);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _beriPesan(String pesan) {
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasilCari;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(backgroundColor: AppColors.surface, surfaceTintColor: Colors.transparent, elevation: 0, title: const Text('Ajukan Permintaan Barang', style: AppTypography.sectionTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
          child: Form(
            key: _formKey,
            child: Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, AppSpacing.sm, AppSpacing.screenX, AppSpacing.xl),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: TextField(
                        controller: _searchController,
                        style: AppTypography.bodySm,
                        decoration: const InputDecoration(hintText: 'Cari nama atau kode barang...', prefixIcon: Icon(Icons.search, size: 18)),
                      )),
                      const SizedBox(width: AppSpacing.sm),
                      Column(children: [
                        Material(
                          color: AppColors.fab,
                          borderRadius: BorderRadius.circular(AppRadii.tile),
                          child: InkWell(
                            onTap: _bukaScanner,
                            borderRadius: BorderRadius.circular(AppRadii.tile),
                            child: const SizedBox(width: 48, height: 48, child: Icon(Icons.qr_code_scanner, color: AppColors.fabIcon, size: 22)),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text('Scan', style: AppTypography.badgeXs.copyWith(color: AppColors.inkSecondary)),
                      ]),
                    ]),
                    if (_menampilkanHasil) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _HasilPencarian(hasil: hasil, onSelect: _pilihBarang),
                    ],
                    if (_terpilih != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      _BarangTerpilih(barang: _terpilih!),
                    ] else ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.card), border: Border.all(color: AppColors.borderHairline)),
                        child: Column(children: [
                          const Icon(Icons.inventory_2_outlined, size: 28, color: AppColors.inkMuted),
                          const SizedBox(height: AppSpacing.sm),
                          const Text('Pilih Barang', style: AppTypography.sectionTitle),
                          const SizedBox(height: AppSpacing.xs),
                          Text('Cari barang secara manual atau gunakan pemindai barcode.', textAlign: TextAlign.center, style: AppTypography.metaXs),
                        ]),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.card), border: Border.all(color: AppColors.borderHairline)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const Text('Jumlah Permintaan', style: AppTypography.bodySm),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                          decoration: BoxDecoration(color: AppColors.surfaceInput, borderRadius: BorderRadius.circular(AppRadii.tile)),
                          child: Row(children: [
                            IconButton(onPressed: _jumlah > 0 ? () => _ubahJumlah(-1) : null, icon: const Icon(Icons.remove, size: 18), visualDensity: VisualDensity.compact),
                            Expanded(child: Text('$_jumlah', textAlign: TextAlign.center, style: AppTypography.metricValue.copyWith(fontSize: 18))),
                            if (_terpilih != null) Text(_terpilih!.satuan, style: AppTypography.metaXs),
                            IconButton(onPressed: _terpilih != null && _jumlah < _terpilih!.stok ? () => _ubahJumlah(1) : null, icon: const Icon(Icons.add, size: 18), visualDensity: VisualDensity.compact),
                          ]),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_terpilih == null ? 'Pilih barang untuk melihat batas stok.' : 'Maksimal sesuai stok tersedia (${_terpilih!.stok} ${_terpilih!.satuan}).', style: AppTypography.metaXs.copyWith(color: AppColors.inkSecondary)),
                        const SizedBox(height: AppSpacing.lg),
                        const Text('Alasan Permintaan', style: AppTypography.bodySm),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _alasanController,
                          minLines: 3,
                          maxLines: 4,
                          style: AppTypography.bodySm,
                          decoration: const InputDecoration(hintText: 'Tuliskan kebutuhan penggunaan barang...', alignLabelWithHint: true),
                          validator: (value) => value == null || value.trim().isEmpty ? 'Alasan permintaan wajib diisi.' : null,
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, AppSpacing.md, AppSpacing.screenX, AppSpacing.md),
                  decoration: const BoxDecoration(color: AppColors.surfaceCard, border: Border(top: BorderSide(color: AppColors.borderHairline))),
                  child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _kirimPermintaan, child: const Text('Kirim Permintaan'))),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _HasilPencarian extends StatelessWidget {
  const _HasilPencarian({required this.hasil, required this.onSelect});
  final List<BarangStaf> hasil;
  final ValueChanged<BarangStaf> onSelect;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.tile), border: Border.all(color: AppColors.borderHairline)),
    child: hasil.isEmpty
        ? Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Text('Barang tidak ditemukan. Periksa kembali kata kunci.', style: AppTypography.metaXs))
        : Column(children: [for (var i = 0; i < hasil.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              dense: true,
              title: Text(hasil[i].nama, style: AppTypography.bodySm),
              subtitle: Text('${hasil[i].kode} · ${hasil[i].kategori}', style: AppTypography.metaXs),
              trailing: Text('Stok: ${hasil[i].stok}', style: AppTypography.badgeXs.copyWith(color: AppColors.statusReceivedText)),
              onTap: () => onSelect(hasil[i]),
            ),
          ]]),
  );
}

class _BarangTerpilih extends StatelessWidget {
  const _BarangTerpilih({required this.barang});
  final BarangStaf barang;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: AppColors.surfaceHero, borderRadius: BorderRadius.circular(AppRadii.card)),
    child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.tile)), child: Icon(barang.ikon, size: 21)),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(barang.kode, style: AppTypography.metaXs),
        const SizedBox(height: 2),
        Text(barang.nama, style: AppTypography.cardTitle),
        const SizedBox(height: 4),
        Text('Ketersediaan Gudang', style: AppTypography.metaXs),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(barang.kategori, style: AppTypography.badgeXs),
        const SizedBox(height: AppSpacing.sm),
        Text('Stok Tersedia: ${barang.stok}', style: AppTypography.badgeXs.copyWith(color: AppColors.statusReceivedText, fontFeatures: AppTypography.tabularNums)),
      ]),
    ]),
  );
}

class _KonfirmasiPengajuanScreen extends StatelessWidget {
  const _KonfirmasiPengajuanScreen({required this.idTransaksi, required this.barang, required this.jumlah});
  final String idTransaksi;
  final BarangStaf barang;
  final int jumlah;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.surface,
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
      child: Padding(padding: const EdgeInsets.all(AppSpacing.screenX), child: Center(child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.confirm), border: Border.all(color: AppColors.borderHairline)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 52, height: 52, decoration: const BoxDecoration(color: AppColors.statusReceivedBg, shape: BoxShape.circle), child: const Icon(Icons.check, color: AppColors.statusReceivedText, size: 27)),
          const SizedBox(height: AppSpacing.md),
          const Text('Permintaan Berhasil Diajukan', textAlign: TextAlign.center, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text('Pengajuan kamu telah dicatat dan siap diteruskan untuk pemeriksaan Kepala Gudang.', textAlign: TextAlign.center, style: AppTypography.metaXs),
          const SizedBox(height: AppSpacing.lg),
          Container(width: double.infinity, padding: const EdgeInsets.all(AppSpacing.md), decoration: BoxDecoration(color: AppColors.surfaceHero, borderRadius: BorderRadius.circular(AppRadii.tile)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('ID: $idTransaksi', style: AppTypography.metaXs.copyWith(fontFeatures: AppTypography.tabularNums)), Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs), decoration: BoxDecoration(color: AppColors.statusPendingBg, borderRadius: BorderRadius.circular(AppRadii.full)), child: Text('Diajukan', style: AppTypography.badgeXs.copyWith(color: AppColors.statusPendingText))) ]),
            const SizedBox(height: AppSpacing.sm),
            Text('Barang: ${barang.nama} ($jumlah ${barang.satuan})', style: AppTypography.bodySm),
          ])),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.of(context).pop('riwayat'), child: const Text('Lihat Riwayat Permintaan'))),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.of(context).pop('beranda'), child: const Text('Kembali ke Beranda'))),
        ]),
      ))),
    ))),
  );
}