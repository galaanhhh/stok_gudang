import 'package:stok_gudang/models/barang_model.dart';
import 'package:stok_gudang/models/kategori_model.dart';
import 'package:stok_gudang/models/pemasok_model.dart';
import 'package:stok_gudang/models/transaksi_permintaan_model.dart';
import 'package:stok_gudang/models/user_model.dart';

/// Kumpulan data dummy konsisten untuk seluruh layar sebelum integrasi Firestore.
class DummyData {
  DummyData._();

  static const List<User> users = [
    User(
      idUser: 'usr-001',
      nama: 'Kepala Gudang',
      username: 'kepala.gudang',
      role: UserRole.kepalaGudang,
    ),
    User(
      idUser: 'usr-002',
      nama: 'Budi Santoso',
      username: 'budi.santoso',
      role: UserRole.staf,
    ),
    User(
      idUser: 'usr-003',
      nama: 'Andi Rahmat',
      username: 'andi.rahmat',
      role: UserRole.staf,
    ),
    User(
      idUser: 'usr-004',
      nama: 'Rina Wijaya',
      username: 'rina.gudang',
      role: UserRole.staf,
    ),
  ];

  static const List<Kategori> kategoris = [
    Kategori(idKategori: 'kat-001', namaKategori: 'ATK & Kertas'),
    Kategori(idKategori: 'kat-002', namaKategori: 'Kemasan & Packing'),
    Kategori(idKategori: 'kat-003', namaKategori: 'Label & Barcode'),
    Kategori(idKategori: 'kat-004', namaKategori: 'Keselamatan Kerja'),
  ];

  static const List<Pemasok> pemasoks = [
    Pemasok(
      idPemasok: 'sup-001',
      namaPemasok: 'PT Sinar Kertas Nusantara',
      kontakPemasok: '021-5541-8890',
      alamatPemasok: 'Jl. Industri Raya No. 18, Bekasi',
    ),
    Pemasok(
      idPemasok: 'sup-002',
      namaPemasok: 'CV Kemas Jaya Abadi',
      kontakPemasok: '021-8890-3321',
      alamatPemasok: 'Kawasan Pergudangan Cikupa Blok C4, Tangerang',
    ),
    Pemasok(
      idPemasok: 'sup-003',
      namaPemasok: 'PT Mitra Label Indo',
      kontakPemasok: '022-7721-4500',
      alamatPemasok: 'Jl. Soekarno-Hatta No. 214, Bandung',
    ),
    Pemasok(
      idPemasok: 'sup-004',
      namaPemasok: 'UD Prima Safety',
      kontakPemasok: '031-8472-1902',
      alamatPemasok: 'Jl. Rungkut Industri III No. 9, Surabaya',
    ),
  ];

  static const List<Barang> barangs = [
    Barang(
      idBarang: 'brg-001',
      idKategori: 'kat-003',
      idPemasok: 'sup-003',
      kodeBarang: 'SKU-8841',
      namaBarang: 'Kertas Thermal 80mm',
      stok: 120,
      kodeBarcode: '8991002088411',
    ),
    Barang(
      idBarang: 'brg-002',
      idKategori: 'kat-002',
      idPemasok: 'sup-002',
      kodeBarang: 'SKU-4012',
      namaBarang: 'Kardus Packing 40x30',
      stok: 250,
      kodeBarcode: '8991002040129',
    ),
    Barang(
      idBarang: 'brg-003',
      idKategori: 'kat-001',
      idPemasok: 'sup-001',
      kodeBarang: 'SKU-1024',
      namaBarang: 'Kertas A4 80gsm',
      stok: 85,
      kodeBarcode: '8991002010245',
    ),
    Barang(
      idBarang: 'brg-004',
      idKategori: 'kat-002',
      idPemasok: 'sup-002',
      kodeBarang: 'SKU-3310',
      namaBarang: 'Lakban Bening 48mm',
      stok: 64,
      kodeBarcode: '8991002033107',
    ),
    Barang(
      idBarang: 'brg-005',
      idKategori: 'kat-002',
      idPemasok: 'sup-002',
      kodeBarang: 'SKU-5520',
      namaBarang: 'Bubble Wrap 125cm',
      stok: 18,
      kodeBarcode: '8991002055208',
    ),
    Barang(
      idBarang: 'brg-006',
      idKategori: 'kat-003',
      idPemasok: 'sup-003',
      kodeBarang: 'SKU-7190',
      namaBarang: 'Stiker Barcode 50x30',
      stok: 42,
      kodeBarcode: '8991002071901',
    ),
    Barang(
      idBarang: 'brg-007',
      idKategori: 'kat-004',
      idPemasok: 'sup-004',
      kodeBarang: 'SKU-9021',
      namaBarang: 'Sarung Tangan Kerja',
      stok: 95,
      kodeBarcode: '8991002090216',
    ),
    Barang(
      idBarang: 'brg-008',
      idKategori: 'kat-001',
      idPemasok: 'sup-001',
      kodeBarang: 'SKU-2045',
      namaBarang: 'Spidol Permanen Hitam',
      stok: 36,
      kodeBarcode: '8991002020459',
    ),
  ];

  static final List<TransaksiPermintaan> transaksiPermintaans = [
    TransaksiPermintaan(
      idTransaksi: 'trx-001',
      idUser: 'usr-003',
      idBarang: 'brg-001',
      jumlahPermintaan: 24,
      alasanPermintaan: 'Kebutuhan cetak resi pengiriman harian Divisi Packing',
      tanggalPengajuan: DateTime(2026, 12, 9, 9, 15),
      statusTransaksi: StatusTransaksi.diajukan,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-002',
      idUser: 'usr-004',
      idBarang: 'brg-002',
      jumlahPermintaan: 50,
      alasanPermintaan: 'Stok kardus pengemasan pesanan Gudang B menipis',
      tanggalPengajuan: DateTime(2026, 12, 9, 10, 30),
      statusTransaksi: StatusTransaksi.diajukan,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-003',
      idUser: 'usr-002',
      idBarang: 'brg-001',
      jumlahPermintaan: 10,
      alasanPermintaan: 'Penggantian roll printer pos penerimaan barang',
      tanggalPengajuan: DateTime(2026, 12, 9, 8, 45),
      statusTransaksi: StatusTransaksi.diajukan,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-004',
      idUser: 'usr-002',
      idBarang: 'brg-003',
      jumlahPermintaan: 5,
      alasanPermintaan: 'Cetak surat jalan dan berita acara serah terima',
      tanggalPengajuan: DateTime(2026, 12, 8, 14, 20),
      statusTransaksi: StatusTransaksi.disetujui,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-005',
      idUser: 'usr-003',
      idBarang: 'brg-004',
      jumlahPermintaan: 12,
      alasanPermintaan: 'Pengemasan paket ekspedisi akhir pekan',
      tanggalPengajuan: DateTime(2026, 12, 8, 11, 10),
      statusTransaksi: StatusTransaksi.disetujui,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-006',
      idUser: 'usr-004',
      idBarang: 'brg-005',
      jumlahPermintaan: 20,
      alasanPermintaan: 'Pelindung barang pecah belah area rak B2',
      tanggalPengajuan: DateTime(2026, 12, 7, 16, 5),
      statusTransaksi: StatusTransaksi.ditolak,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-007',
      idUser: 'usr-002',
      idBarang: 'brg-006',
      jumlahPermintaan: 8,
      alasanPermintaan: 'Pelabelan ulang rak penyimpanan blok A',
      tanggalPengajuan: DateTime(2026, 12, 6, 13, 40),
      statusTransaksi: StatusTransaksi.diterima,
    ),
    TransaksiPermintaan(
      idTransaksi: 'trx-008',
      idUser: 'usr-003',
      idBarang: 'brg-007',
      jumlahPermintaan: 15,
      alasanPermintaan: 'Perlengkapan keselamatan bongkar muat shift pagi',
      tanggalPengajuan: DateTime(2026, 12, 5, 9, 0),
      statusTransaksi: StatusTransaksi.diterima,
    ),
  ];

  static const Map<String, String> _satuanByBarangId = {
    'brg-001': 'Roll',
    'brg-002': 'Pcs',
    'brg-003': 'Rim',
    'brg-004': 'Roll',
    'brg-005': 'Roll',
    'brg-006': 'Roll',
    'brg-007': 'Pasang',
    'brg-008': 'Pcs',
  };

  static const Map<String, String> _divisiByUserId = {
    'usr-001': 'Manajemen Gudang',
    'usr-002': 'Operasional Gudang',
    'usr-003': 'Divisi Packing',
    'usr-004': 'Gudang B',
  };

  /// Mencari pengguna berdasarkan [idUser].
  static User? findUserById(String idUser) {
    for (final user in users) {
      if (user.idUser == idUser) return user;
    }
    return null;
  }

  /// Mencari barang berdasarkan [idBarang].
  static Barang? findBarangById(String idBarang) {
    for (final barang in barangs) {
      if (barang.idBarang == idBarang) return barang;
    }
    return null;
  }

  /// Mencari kategori berdasarkan [idKategori].
  static Kategori? findKategoriById(String idKategori) {
    for (final kategori in kategoris) {
      if (kategori.idKategori == idKategori) return kategori;
    }
    return null;
  }

  /// Mencari pemasok berdasarkan [idPemasok].
  static Pemasok? findPemasokById(String idPemasok) {
    for (final pemasok in pemasoks) {
      if (pemasok.idPemasok == idPemasok) return pemasok;
    }
    return null;
  }

  /// Mengembalikan label satuan barang untuk keperluan tampilan ringkas.
  static String satuanBarang(String idBarang) {
    return _satuanByBarangId[idBarang] ?? 'Unit';
  }

  /// Mengembalikan nama divisi/unit kerja staf untuk keperluan tampilan ringkas.
  static String divisiUser(String idUser) {
    return _divisiByUserId[idUser] ?? 'Staf Gudang';
  }
}
