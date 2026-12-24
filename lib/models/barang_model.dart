/// Model data barang gudang sesuai skema koleksi `Barang` di Firestore.
class Barang {
  const Barang({
    required this.idBarang,
    required this.idKategori,
    required this.idPemasok,
    required this.kodeBarang,
    required this.namaBarang,
    required this.stok,
    required this.kodeBarcode,
  });

  final String idBarang;
  final String idKategori;
  final String idPemasok;
  final String kodeBarang;
  final String namaBarang;
  final int stok;
  final String kodeBarcode;

  /// Membuat instance [Barang] dari map Firestore.
  factory Barang.fromMap(Map<String, dynamic> map) {
    return Barang(
      idBarang: map['id_barang'] as String? ?? '',
      idKategori: map['id_kategori'] as String? ?? '',
      idPemasok: map['id_pemasok'] as String? ?? '',
      kodeBarang: map['kode_barang'] as String? ?? '',
      namaBarang: map['nama_barang'] as String? ?? '',
      stok: (map['stok'] as num?)?.toInt() ?? 0,
      kodeBarcode: map['kode_barcode'] as String? ?? '',
    );
  }

  /// Mengonversi [Barang] menjadi map sesuai skema Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_barang': idBarang,
      'id_kategori': idKategori,
      'id_pemasok': idPemasok,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'stok': stok,
      'kode_barcode': kodeBarcode,
    };
  }

  Barang copyWith({
    String? idBarang,
    String? idKategori,
    String? idPemasok,
    String? kodeBarang,
    String? namaBarang,
    int? stok,
    String? kodeBarcode,
  }) {
    return Barang(
      idBarang: idBarang ?? this.idBarang,
      idKategori: idKategori ?? this.idKategori,
      idPemasok: idPemasok ?? this.idPemasok,
      kodeBarang: kodeBarang ?? this.kodeBarang,
      namaBarang: namaBarang ?? this.namaBarang,
      stok: stok ?? this.stok,
      kodeBarcode: kodeBarcode ?? this.kodeBarcode,
    );
  }
}
