import 'package:flutter/material.dart';
import 'package:stok_gudang/models/models.dart';
import 'package:stok_gudang/screens/staf/katalog_staf_screen.dart';

class GudangStore extends ChangeNotifier {
  GudangStore._();

  static final GudangStore instance = GudangStore._();

  final List<User> _users = List<User>.of(DummyData.users);
  final List<Kategori> _kategoris = List<Kategori>.of(DummyData.kategoris);
  final List<Pemasok> _pemasoks = List<Pemasok>.of(DummyData.pemasoks);
  final List<Barang> _barangs = List<Barang>.of(DummyData.barangs);
  final List<TransaksiPermintaan> _transaksiPermintaans =
      List<TransaksiPermintaan>.of(DummyData.transaksiPermintaans);
  final Map<String, String> _alasanPenolakan = {};
  final Map<String, String> _satuanBarang = {};
  final Map<String, String> _divisiUser = {};
  String _activeUserId = 'usr-002';
  String get activeUserId => _activeUserId;

  void setActiveUser(String idUser) {
    _activeUserId = idUser;
  }

  List<User> get users => List<User>.unmodifiable(_users);
  List<Kategori> get kategoris => List<Kategori>.unmodifiable(_kategoris);
  List<Pemasok> get pemasoks => List<Pemasok>.unmodifiable(_pemasoks);
  List<Barang> get barangs => List<Barang>.unmodifiable(_barangs);
  List<TransaksiPermintaan> get transaksiPermintaans =>
      List<TransaksiPermintaan>.unmodifiable(_transaksiPermintaans);
  Map<String, String> get alasanPenolakan =>
      Map<String, String>.unmodifiable(_alasanPenolakan);

  User? findUserById(String idUser) {
    for (final user in _users) {
      if (user.idUser == idUser) return user;
    }
    return null;
  }

  User? findUserByUsername(String rawUsername) {
    final normalized = rawUsername.trim().toLowerCase();
    final target = switch (normalized) {
      'admin' || 'kepala' => 'kepala.gudang',
      'budi' => 'budi.santoso',
      'andi' => 'andi.rahmat',
      'rina' => 'rina.gudang',
      _ => normalized,
    };

    for (final user in _users) {
      if (user.username.trim().toLowerCase() == target) {
        return user;
      }
    }
    return null;
  }

  bool isUsernameTaken(String username) {
    final normalized = username.trim().toLowerCase();
    return _users.any((user) => user.username.trim().toLowerCase() == normalized);
  }

  User registerStaf({
    required String nama,
    required String username,
    String? divisi,
  }) {
    final userBaru = User(
      idUser: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      username: username.trim().toLowerCase(),
      role: UserRole.staf,
    );
    _users.add(userBaru);
    final divisiBersih = divisi?.trim();
    if (divisiBersih != null && divisiBersih.isNotEmpty) {
      _divisiUser[userBaru.idUser] = divisiBersih;
    }
    notifyListeners();
    return userBaru;
  }

  Barang? findBarangById(String idBarang) {
    for (final barang in _barangs) {
      if (barang.idBarang == idBarang) return barang;
    }
    return null;
  }

  Barang? findBarangByBarcode(String kodeBarcode) {
    final normalized = kodeBarcode.trim();
    for (final barang in _barangs) {
      if (barang.kodeBarcode.trim() == normalized) return barang;
    }
    return null;
  }

  Kategori? findKategoriById(String idKategori) {
    for (final kategori in _kategoris) {
      if (kategori.idKategori == idKategori) return kategori;
    }
    return null;
  }

  Pemasok? findPemasokById(String idPemasok) {
    for (final pemasok in _pemasoks) {
      if (pemasok.idPemasok == idPemasok) return pemasok;
    }
    return null;
  }

  void setSatuanBarang(String idBarang, String satuan) {
    final bersih = satuan.trim();
    if (bersih.isEmpty) return;
    _satuanBarang[idBarang] = bersih;
    notifyListeners();
  }

  void setDivisiUser(String idUser, String divisi) {
    final bersih = divisi.trim();
    if (bersih.isEmpty) return;
    _divisiUser[idUser] = bersih;
    notifyListeners();
  }

  String satuanBarang(String idBarang) {
    final dinamis = _satuanBarang[idBarang]?.trim();
    if (dinamis != null && dinamis.isNotEmpty) return dinamis;
    final dariDummy = DummyData.satuanBarang(idBarang).trim();
    return dariDummy.isNotEmpty ? dariDummy : 'Unit';
  }

  String divisiUser(String idUser) {
    final dinamis = _divisiUser[idUser]?.trim();
    if (dinamis != null && dinamis.isNotEmpty) return dinamis;
    final dariDummy = DummyData.divisiUser(idUser).trim();
    return dariDummy.isNotEmpty ? dariDummy : 'Umum';
  }

  String? alasanPenolakanUntuk(String idTransaksi) =>
      _alasanPenolakan[idTransaksi];

  List<TransaksiPermintaan> transaksiByUser(String idUser) {
    return _transaksiPermintaans
        .where((trx) => trx.idUser == idUser)
        .toList();
  }

  void updateBarangs(List<Barang> items) {
    _barangs
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void updateKategoris(List<Kategori> items) {
    _kategoris
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void updatePemasoks(List<Pemasok> items) {
    _pemasoks
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  TransaksiPermintaan tambahPengajuan({
    required String idUser,
    required String idBarang,
    required int jumlahPermintaan,
    required String alasanPermintaan,
  }) {
    final transaksi = TransaksiPermintaan(
      idTransaksi: 'trx-${DateTime.now().millisecondsSinceEpoch}',
      idUser: idUser,
      idBarang: idBarang,
      jumlahPermintaan: jumlahPermintaan,
      alasanPermintaan: alasanPermintaan.trim(),
      tanggalPengajuan: DateTime.now(),
      statusTransaksi: StatusTransaksi.diajukan,
    );
    _transaksiPermintaans.insert(0, transaksi);
    notifyListeners();
    return transaksi;
  }

  TransaksiPermintaan? updateStatusTransaksi({
    required String idTransaksi,
    required StatusTransaksi statusBaru,
    String? alasanPenolakan,
  }) {
    final index = _transaksiPermintaans.indexWhere(
      (trx) => trx.idTransaksi == idTransaksi,
    );
    if (index == -1) return null;

    final lama = _transaksiPermintaans[index];
    final diperbarui = TransaksiPermintaan(
      idTransaksi: lama.idTransaksi,
      idUser: lama.idUser,
      idBarang: lama.idBarang,
      jumlahPermintaan: lama.jumlahPermintaan,
      alasanPermintaan: lama.alasanPermintaan,
      tanggalPengajuan: lama.tanggalPengajuan,
      statusTransaksi: statusBaru,
    );
    _transaksiPermintaans[index] = diperbarui;

    if (alasanPenolakan != null && alasanPenolakan.trim().isNotEmpty) {
      _alasanPenolakan[idTransaksi] = alasanPenolakan.trim();
    } else if (statusBaru != StatusTransaksi.ditolak) {
      _alasanPenolakan.remove(idTransaksi);
    }

    notifyListeners();
    return diperbarui;
  }

  List<BarangStaf> toBarangStafList() {
    return _barangs.map(toBarangStaf).toList();
  }

  BarangStaf toBarangStaf(Barang barang) {
    final namaKategori =
        findKategoriById(barang.idKategori)?.namaKategori ?? 'Umum';
    final namaPemasok =
        findPemasokById(barang.idPemasok)?.namaPemasok ?? '-';
    return BarangStaf(
      id: barang.idBarang,
      kode: barang.kodeBarang,
      nama: barang.namaBarang,
      kategori: namaKategori,
      stok: barang.stok,
      satuan: satuanBarang(barang.idBarang),
      kodeBarcode: barang.kodeBarcode,
      pemasok: namaPemasok,
      ikon: _ikonDariBarang(barang.namaBarang, namaKategori),
    );
  }

  IconData _ikonDariBarang(String namaBarang, String namaKategori) {
    final teks = '$namaBarang $namaKategori'.toLowerCase();
    if (teks.contains('kertas')) return Icons.description_outlined;
    if (teks.contains('pulpen') || teks.contains('spidol')) {
      return Icons.edit_outlined;
    }
    if (teks.contains('barcode') || teks.contains('scanner')) {
      return Icons.qr_code_scanner;
    }
    if (teks.contains('label') || teks.contains('stiker')) {
      return Icons.sticky_note_2_outlined;
    }
    if (teks.contains('helm') ||
        teks.contains('sarung') ||
        teks.contains('masker') ||
        teks.contains('keselamatan')) {
      return Icons.health_and_safety_outlined;
    }
    return Icons.inventory_2_outlined;
  }
}