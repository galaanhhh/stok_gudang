import 'package:flutter/material.dart';
import 'package:stok_gudang/screens/login_screen.dart';
import 'package:stok_gudang/theme/app_theme.dart';

void main() {
  runApp(const StokGudangApp());
}

/// Aplikasi Stok Gudang dan Permintaan Barang.
class StokGudangApp extends StatelessWidget {
  const StokGudangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stok Gudang & Permintaan Barang',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
