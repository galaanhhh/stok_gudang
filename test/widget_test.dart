import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stok_gudang/main.dart';

void main() {
  testWidgets('LoginScreen navigates to HomeScreen and confirms receipt', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StokGudangApp());

    // Verifikasi elemen utama halaman Login tampil.
    expect(find.text('Stok Gudang & Permintaan Barang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // Isi form login dummy dan tekan Masuk.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'budi');
    await tester.enterText(fields.at(1), 'rahasia123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Verifikasi navigasi ke Beranda Staf.
    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
    expect(find.text('Ringkasan Pengajuan Saya'), findsOneWidget);
    expect(find.text('Kertas A4 80gsm'), findsOneWidget);
    expect(find.text('Konfirmasi Penerimaan'), findsOneWidget);

    // Konfirmasi penerimaan barang dan pastikan tombol menghilang & status berubah.
    await tester.ensureVisible(find.text('Konfirmasi Penerimaan'));
    await tester.tap(find.text('Konfirmasi Penerimaan'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Penerimaan'), findsNothing);
    expect(find.text('15'), findsOneWidget);
  });
}
