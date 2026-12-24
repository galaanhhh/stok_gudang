/// Model data kategori barang sesuai skema koleksi `Kategori` di Firestore.
class Kategori {
  const Kategori({
    required this.idKategori,
    required this.namaKategori,
  });

  final String idKategori;
  final String namaKategori;

  /// Membuat instance [Kategori] dari map Firestore.
  factory Kategori.fromMap(Map<String, dynamic> map) {
    return Kategori(
      idKategori: map['id_kategori'] as String? ?? '',
      namaKategori: map['nama_kategori'] as String? ?? '',
    );
  }

  /// Mengonversi [Kategori] menjadi map sesuai skema Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_kategori': idKategori,
      'nama_kategori': namaKategori,
    };
  }

  Kategori copyWith({
    String? idKategori,
    String? namaKategori,
  }) {
    return Kategori(
      idKategori: idKategori ?? this.idKategori,
      namaKategori: namaKategori ?? this.namaKategori,
    );
  }
}
