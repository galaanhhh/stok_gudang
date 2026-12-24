/// Model data pemasok sesuai skema koleksi `Pemasok` di Firestore.
class Pemasok {
  const Pemasok({
    required this.idPemasok,
    required this.namaPemasok,
    required this.kontakPemasok,
    required this.alamatPemasok,
  });

  final String idPemasok;
  final String namaPemasok;
  final String kontakPemasok;
  final String alamatPemasok;

  /// Membuat instance [Pemasok] dari map Firestore.
  factory Pemasok.fromMap(Map<String, dynamic> map) {
    return Pemasok(
      idPemasok: map['id_pemasok'] as String? ?? '',
      namaPemasok: map['nama_pemasok'] as String? ?? '',
      kontakPemasok: map['kontak_pemasok'] as String? ?? '',
      alamatPemasok: map['alamat_pemasok'] as String? ?? '',
    );
  }

  /// Mengonversi [Pemasok] menjadi map sesuai skema Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_pemasok': idPemasok,
      'nama_pemasok': namaPemasok,
      'kontak_pemasok': kontakPemasok,
      'alamat_pemasok': alamatPemasok,
    };
  }

  Pemasok copyWith({
    String? idPemasok,
    String? namaPemasok,
    String? kontakPemasok,
    String? alamatPemasok,
  }) {
    return Pemasok(
      idPemasok: idPemasok ?? this.idPemasok,
      namaPemasok: namaPemasok ?? this.namaPemasok,
      kontakPemasok: kontakPemasok ?? this.kontakPemasok,
      alamatPemasok: alamatPemasok ?? this.alamatPemasok,
    );
  }
}
