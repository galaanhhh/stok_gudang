# AGENTS.md — Aturan Proyek stok_gudang (Kelompok 9)

## Stack & Referensi
- Framework: Flutter (Dart), Firebase Authentication, Cloud Firestore, dan pemindai barcode on-device (`mobile_scanner`).
- Ikuti aturan warna, tipografi, radius, dan komponen pada `DESIGN.md` serta tema bersama di `lib/theme/app_theme.dart`.
- Gunakan pola tata letak dan komponen yang sudah ada di `lib/screens/home_screen.dart` dan `lib/screens/login_screen.dart`.

## Bahasa & UI
- Semua label, pesan validasi, dialog, dan *empty state* wajib memakai Bahasa Indonesia.
- Hindari *hardcode* kode warna hex baru di luar `app_theme.dart`.
- Pastikan tata letak responsif tanpa *overflow* kuning-hitam di layar HP Android.

## Skema Data Firestore
- `User`: `id_user`, `nama`, `username`, `role` (`Kepala Gudang` | `Staf`)
- `Kategori`: `id_kategori`, `nama_kategori`
- `Pemasok`: `id_pemasok`, `nama_pemasok`, `kontak_pemasok`, `alamat_pemasok`
- `Barang`: `id_barang`, `id_kategori`, `id_pemasok`, `kode_barang`, `nama_barang`, `stok`, `kode_barcode`
- `Transaksi_Permintaan`: `id_transaksi`, `id_user`, `id_barang`, `jumlah_permintaan`, `alasan_permintaan`, `tanggal_pengajuan`, `status_transaksi` (`Diajukan` | `Disetujui` | `Ditolak` | `Diterima`)

## Batasan Kerja Tim (4 Orang)
- Jangan mengubah `app_theme.dart`, `main.dart`, `login_screen.dart`, `home_screen.dart`, atau `pubspec.yaml` di dalam *branch* fitur kecuali saat fase integrasi akhir.
- Orang 1 (`feat/auth-admin-dashboard`): `lib/models/`, `lib/widgets/logout_dialog.dart`, `lib/screens/auth/register_screen.dart`, `lib/screens/admin/admin_dashboard_screen.dart`.
- Orang 2 (`feat/staf-pengajuan-scan`): `lib/screens/staf/katalog_staf_screen.dart`, `lib/screens/staf/detail_barang_screen.dart`, `lib/screens/staf/form_pengajuan_screen.dart`, `lib/screens/shared/barcode_scanner_screen.dart` (kembalikan hasil pindai via `Navigator.pop(context, kodeBarcode)`).
- Orang 3 (`feat/transaksi-approval`): `lib/screens/staf/riwayat_staf_screen.dart`, `lib/screens/staf/detail_transaksi_staf_screen.dart`, `lib/screens/admin/kelola_permintaan_screen.dart`, `lib/screens/admin/detail_permintaan_admin_screen.dart`.
- Orang 4 (`feat/admin-master-crud`): `lib/screens/admin/daftar_barang_admin_screen.dart`, `lib/screens/admin/form_barang_screen.dart`, `lib/screens/admin/daftar_pemasok_screen.dart`, `lib/screens/admin/form_pemasok_screen.dart`.

## Verifikasi Sebelum PR
- Jalankan `flutter analyze` dan pastikan tidak ada error sebelum membuka Pull Request.