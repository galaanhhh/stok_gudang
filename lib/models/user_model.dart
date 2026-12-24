/// Peran pengguna pada aplikasi Stok Gudang.
enum UserRole {
  kepalaGudang('Kepala Gudang'),
  staf('Staf');

  const UserRole(this.label);

  /// Label peran yang disimpan di Firestore dan ditampilkan pada UI.
  final String label;

  /// Mengonversi string peran dari Firestore menjadi [UserRole].
  static UserRole fromLabel(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'kepala gudang') {
      return UserRole.kepalaGudang;
    }
    return UserRole.staf;
  }
}

/// Model data pengguna sesuai skema koleksi `User` di Firestore.
class User {
  const User({
    required this.idUser,
    required this.nama,
    required this.username,
    required this.role,
  });

  final String idUser;
  final String nama;
  final String username;
  final UserRole role;

  /// Menghasilkan inisial maksimal 2 huruf dari nama pengguna.
  String get inisial {
    final parts = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Membuat instance [User] dari map Firestore.
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      idUser: map['id_user'] as String? ?? '',
      nama: map['nama'] as String? ?? '',
      username: map['username'] as String? ?? '',
      role: UserRole.fromLabel(map['role'] as String? ?? 'Staf'),
    );
  }

  /// Mengonversi [User] menjadi map sesuai skema Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_user': idUser,
      'nama': nama,
      'username': username,
      'role': role.label,
    };
  }

  User copyWith({
    String? idUser,
    String? nama,
    String? username,
    UserRole? role,
  }) {
    return User(
      idUser: idUser ?? this.idUser,
      nama: nama ?? this.nama,
      username: username ?? this.username,
      role: role ?? this.role,
    );
  }
}
