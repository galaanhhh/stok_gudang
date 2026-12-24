/// Status transaksi permintaan barang sesuai skema Firestore.
enum StatusTransaksi {
  diajukan('Diajukan'),
  disetujui('Disetujui'),
  ditolak('Ditolak'),
  diterima('Diterima');

  const StatusTransaksi(this.label);

  /// Label status dalam Bahasa Indonesia.
  final String label;

  /// Mengonversi string status dari Firestore menjadi [StatusTransaksi].
  static StatusTransaksi fromLabel(String value) {
    final normalized = value.trim().toLowerCase();
    return switch (normalized) {
      'disetujui' => StatusTransaksi.disetujui,
      'ditolak' => StatusTransaksi.ditolak,
      'diterima' => StatusTransaksi.diterima,
      _ => StatusTransaksi.diajukan,
    };
  }
}

/// Model data permintaan barang sesuai skema `Transaksi_Permintaan` di Firestore.
class TransaksiPermintaan {
  const TransaksiPermintaan({
    required this.idTransaksi,
    required this.idUser,
    required this.idBarang,
    required this.jumlahPermintaan,
    required this.alasanPermintaan,
    required this.tanggalPengajuan,
    required this.statusTransaksi,
  });

  final String idTransaksi;
  final String idUser;
  final String idBarang;
  final int jumlahPermintaan;
  final String alasanPermintaan;
  final DateTime tanggalPengajuan;
  final StatusTransaksi statusTransaksi;

  /// Membuat instance [TransaksiPermintaan] dari map Firestore.
  factory TransaksiPermintaan.fromMap(Map<String, dynamic> map) {
    final rawDate = map['tanggal_pengajuan'];
    final DateTime parsedDate;
    if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(rawDate);
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return TransaksiPermintaan(
      idTransaksi: map['id_transaksi'] as String? ?? '',
      idUser: map['id_user'] as String? ?? '',
      idBarang: map['id_barang'] as String? ?? '',
      jumlahPermintaan: (map['jumlah_permintaan'] as num?)?.toInt() ?? 0,
      alasanPermintaan: map['alasan_permintaan'] as String? ?? '',
      tanggalPengajuan: parsedDate,
      statusTransaksi: StatusTransaksi.fromLabel(
        map['status_transaksi'] as String? ?? 'Diajukan',
      ),
    );
  }

  /// Mengonversi [TransaksiPermintaan] menjadi map sesuai skema Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_transaksi': idTransaksi,
      'id_user': idUser,
      'id_barang': idBarang,
      'jumlah_permintaan': jumlahPermintaan,
      'alasan_permintaan': alasanPermintaan,
      'tanggal_pengajuan': tanggalPengajuan.toIso8601String(),
      'status_transaksi': statusTransaksi.label,
    };
  }

  TransaksiPermintaan copyWith({
    String? idTransaksi,
    String? idUser,
    String? idBarang,
    int? jumlahPermintaan,
    String? alasanPermintaan,
    DateTime? tanggalPengajuan,
    StatusTransaksi? statusTransaksi,
  }) {
    return TransaksiPermintaan(
      idTransaksi: idTransaksi ?? this.idTransaksi,
      idUser: idUser ?? this.idUser,
      idBarang: idBarang ?? this.idBarang,
      jumlahPermintaan: jumlahPermintaan ?? this.jumlahPermintaan,
      alasanPermintaan: alasanPermintaan ?? this.alasanPermintaan,
      tanggalPengajuan: tanggalPengajuan ?? this.tanggalPengajuan,
      statusTransaksi: statusTransaksi ?? this.statusTransaksi,
    );
  }
}
