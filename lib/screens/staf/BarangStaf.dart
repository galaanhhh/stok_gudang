import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/staf/DetailBarangScreen.dart';
import 'package:stok_gudang/screens/staf/FormPengajuanScreen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Model ringan untuk menampilkan barang pada alur staf.
/// Model ini dapat diganti dengan model Firestore saat tahap integrasi.
class BarangStaf {
  const BarangStaf({
    required this.id,
    required this.kode,
    required this.nama,
    required this.kategori,
    required this.stok,
    required this.satuan,
    required this.kodeBarcode,
    required this.pemasok,
    required this.ikon,
  });

  final String id;
  final String kode;
  final String nama;
  final String kategori;
  final int stok;
  final String satuan;
  final String kodeBarcode;
  final String pemasok;
  final IconData ikon;

  static const List<BarangStaf> contoh = [
    BarangStaf(
      id: 'BRG-014', kode: 'BRG-014', nama: 'Kertas A4 80gsm',
      kategori: 'ATK', stok: 45, satuan: 'Rim',
      kodeBarcode: '8992761145021', pemasok: 'PT Mitra Abadi',
      ikon: Icons.description_outlined,
    ),
    BarangStaf(
      id: 'BRG-008', kode: 'BRG-008', nama: 'Lakban Bening 2 Inch',
      kategori: 'Kemasan', stok: 24, satuan: 'Roll',
      kodeBarcode: '8992761145007', pemasok: 'CV Sumber Makmur',
      ikon: Icons.inventory_2_outlined,
    ),
    BarangStaf(
      id: 'BRG-027', kode: 'BRG-027', nama: 'Scanner Barcode Wireless',
      kategori: 'Elektronik', stok: 3, satuan: 'Unit',
      kodeBarcode: '8992761145038', pemasok: 'PT Teknologi Niaga',
      ikon: Icons.qr_code_scanner,
    ),
    BarangStaf(
      id: 'BRG-004', kode: 'BRG-004', nama: 'Pulpen Gel Hitam',
      kategori: 'ATK', stok: 18, satuan: 'Box',
      kodeBarcode: '8992761145014', pemasok: 'PT Mitra Abadi',
      ikon: Icons.edit_outlined,
    ),
    BarangStaf(
      id: 'BRG-015', kode: 'BRG-015', nama: 'Kertas F4 70gsm',
      kategori: 'ATK', stok: 30, satuan: 'Rim',
      kodeBarcode: '8992761145045', pemasok: 'PT Mitra Abadi',
      ikon: Icons.description_outlined,
    ),
    BarangStaf(
      id: 'BRG-029', kode: 'BRG-029', nama: 'Kertas Stiker Glossy',
      kategori: 'Kemasan', stok: 12, satuan: 'Pack',
      kodeBarcode: '8992761145052', pemasok: 'CV Sumber Makmur',
      ikon: Icons.sticky_note_2_outlined,
    ),
  ];
}

/// Katalog barang yang dapat dicari dan difilter oleh staf.
class KatalogStafScreen extends StatefulWidget {
  const KatalogStafScreen({super.key, this.barang});

  final List<BarangStaf>? barang;

  @override
  State<KatalogStafScreen> createState() => _KatalogStafScreenState();
}

class _KatalogStafScreenState extends State<KatalogStafScreen> {
  final _searchController = TextEditingController();
  String _kategoriAktif = 'Semua';
  int _navIndex = 1;

  List<BarangStaf> get _semuaBarang => widget.barang ?? BarangStaf.contoh;
  static const _kategori = ['Semua', 'Elektronik', 'ATK', 'Kemasan'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BarangStaf> get _hasilFilter {
    final query = _searchController.text.trim().toLowerCase();
    return _semuaBarang.where((barang) {
      final cocokKategori = _kategoriAktif == 'Semua' || barang.kategori == _kategoriAktif;
      final cocokQuery = query.isEmpty ||
          barang.nama.toLowerCase().contains(query) ||
          barang.kode.toLowerCase().contains(query) ||
          barang.kodeBarcode.toLowerCase().contains(query);
      return cocokKategori && cocokQuery;
    }).toList();
  }

  void _bukaDetail(BarangStaf barang) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DetailBarangScreen(barang: barang),
    ));
  }

  void _ajukan(BarangStaf barang) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => FormPengajuanScreen(barangAwal: barang, daftarBarang: _semuaBarang),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasilFilter;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Katalog Barang', style: AppTypography.headlineLg),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, 0, AppSpacing.screenX, AppSpacing.md),
                child: Text('Lihat ketersediaan stok barang di gudang', style: AppTypography.metaXs.copyWith(color: AppColors.inkSecondary)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: AppTypography.bodySm,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau kode barang...',
                    prefixIcon: const Icon(Icons.search, size: 19),
                    suffixIcon: _searchController.text.isEmpty ? null : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () { _searchController.clear(); setState(() {}); },
                      icon: const Icon(Icons.close, size: 17),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.full), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.full), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.full), borderSide: const BorderSide(color: AppColors.fab, width: 1.4)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
                  scrollDirection: Axis.horizontal,
                  itemCount: _kategori.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final label = _kategori[index];
                    final aktif = _kategoriAktif == label;
                    return ChoiceChip(
                      label: Text(label), selected: aktif,
                      onSelected: (_) => setState(() => _kategoriAktif = label),
                      showCheckmark: false,
                      labelStyle: AppTypography.metaXs.copyWith(color: aktif ? AppColors.onPrimary : AppColors.onSurface),
                      backgroundColor: AppColors.surfaceCard,
                      selectedColor: AppColors.primary,
                      side: BorderSide(color: aktif ? AppColors.primary : AppColors.borderHairline),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      visualDensity: VisualDensity.compact,
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: hasil.isEmpty
                    ? _EmptyCatalog(onReset: () { _searchController.clear(); setState(() => _kategoriAktif = 'Semua'); })
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, 0, AppSpacing.screenX, AppSpacing.xl),
                        itemCount: hasil.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) => _BarangCard(
                          barang: hasil[index],
                          onTap: () => _bukaDetail(hasil[index]),
                          onAjukan: () => _ajukan(hasil[index]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: AppSpacing.navHeight,
        backgroundColor: AppColors.surfaceCard,
        indicatorColor: AppColors.surfaceHero,
        selectedIndex: _navIndex,
        onDestinationSelected: (index) {
          setState(() => _navIndex = index);
          if (index != 1) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(index == 0 ? 'Kembali ke Beranda melalui navigasi aplikasi.' : 'Riwayat dikelola pada halaman tugas anggota lain.'),
            ));
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Katalog Barang'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}

class _BarangCard extends StatelessWidget {
  const _BarangCard({required this.barang, required this.onTap, required this.onAjukan});
  final BarangStaf barang;
  final VoidCallback onTap;
  final VoidCallback onAjukan;

  @override
  Widget build(BuildContext context) {
    final stokRendah = barang.stok <= 5;
    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadii.card), border: Border.all(color: AppColors.borderHairline)),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: AppColors.surfaceHero, borderRadius: BorderRadius.circular(AppRadii.tile)),
                child: Icon(barang.ikon, color: AppColors.onAvatar, size: 21),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(barang.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.cardTitle),
                  const SizedBox(height: 3),
                  Text('${barang.kode} · ${barang.kategori}', style: AppTypography.metaXs),
                  const SizedBox(height: 5),
                  _StokBadge(stok: barang.stok, satuan: barang.satuan, rendah: stokRendah),
                ]),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                TextButton(onPressed: onAjukan, style: TextButton.styleFrom(foregroundColor: AppColors.onSurface, visualDensity: VisualDensity.compact), child: const Text('Ajukan', style: AppTypography.bodySm)),
                TextButton(onPressed: onTap, style: TextButton.styleFrom(foregroundColor: AppColors.inkSecondary, visualDensity: VisualDensity.compact), child: const Text('Detail', style: AppTypography.metaXs)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _StokBadge extends StatelessWidget {
  const _StokBadge({required this.stok, required this.satuan, required this.rendah});
  final int stok;
  final String satuan;
  final bool rendah;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(color: rendah ? AppColors.statusRejectedBg : AppColors.statusReceivedBg, borderRadius: BorderRadius.circular(AppRadii.full)),
    child: Text('Stok: $stok $satuan', style: AppTypography.badgeXs.copyWith(color: rendah ? AppColors.statusRejectedText : AppColors.statusReceivedText, fontFeatures: AppTypography.tabularNums)),
  );
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.onReset});
  final VoidCallback onReset;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.search_off_outlined, size: 38, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        const Text('Barang Tidak Ditemukan', style: AppTypography.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text('Coba gunakan nama atau kode barang lain.', textAlign: TextAlign.center, style: AppTypography.metaXs),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(onPressed: onReset, child: const Text('Reset Pencarian')),
      ]),
    ),
  );
}
