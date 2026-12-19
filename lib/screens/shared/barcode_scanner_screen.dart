import 'package:flutter/material.dart';
import 'package:stok_gudang/theme/app_theme.dart';

/// Layar pemindai barcode.
/// Hasil dikembalikan ke pemanggil melalui Navigator.pop(context, kodeBarcode).
/// Integrasi kamera on-device memakai paket mobile_scanner pada fase integrasi
/// dependency bersama; layar ini tetap menyediakan input kode sebagai fallback.
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final _kodeController = TextEditingController();
  String? _pesanError;

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  void _kirimHasil() {
    final kode = _kodeController.text.trim();
    if (kode.isEmpty) {
      setState(() => _pesanError = 'Masukkan kode barcode terlebih dahulu.');
      return;
    }
    Navigator.of(context).pop(kode);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.scrim,
    appBar: AppBar(
      backgroundColor: AppColors.scrim,
      foregroundColor: AppColors.onPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        tooltip: 'Tutup pemindai',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close),
      ),
      title: const Text('Pindai Barcode Barang', style: AppTypography.sectionTitle),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.mobileMaxWidth),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.scrim,
                          borderRadius: BorderRadius.circular(AppRadii.confirm),
                          border: Border.all(color: AppColors.inkSecondary.withValues(alpha: 0.35)),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(Icons.qr_code_2, size: 150, color: AppColors.inkSecondary),
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: CustomPaint(painter: _ScannerFramePainter()),
                              ),
                            ),
                            Positioned(
                              left: 28, right: 28, top: 0,
                              child: Container(height: 2, decoration: BoxDecoration(color: AppColors.fab, borderRadius: BorderRadius.circular(AppRadii.full), boxShadow: const [BoxShadow(color: AppColors.fab, blurRadius: 10, spreadRadius: 1)])),
                            ),
                            Positioned(
                              bottom: AppSpacing.xl,
                              child: Text('Arahkan kamera ke barcode barang', style: AppTypography.metaXs.copyWith(color: AppColors.onPrimary)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenX, AppSpacing.lg, AppSpacing.screenX, AppSpacing.lg),
                decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.confirm))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Container(width: 34, height: 34, decoration: BoxDecoration(color: AppColors.surfaceHero, borderRadius: BorderRadius.circular(AppRadii.tile)), child: const Icon(Icons.qr_code_scanner, color: AppColors.fab, size: 18)),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text('Masukkan kode barcode secara manual jika kamera belum tersedia.', style: AppTypography.metaXs)),
                    ]),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _kodeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _kirimHasil(),
                      onChanged: (_) { if (_pesanError != null) setState(() => _pesanError = null); },
                      style: AppTypography.bodySm.copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Contoh: 8992761145021',
                        errorText: _pesanError,
                        prefixIcon: const Icon(Icons.qr_code_2, size: 19),
                        filled: true,
                        fillColor: AppColors.surfaceInput,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(onPressed: _kirimHasil, child: const Text('Gunakan Kode Barcode')),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Kembali ke Pencarian Manual')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ScannerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const length = 22.0;
    const stroke = 3.0;
    final paint = Paint()
      ..color = AppColors.onPrimary
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final corners = <Path>[
      Path()..moveTo(0, length)..lineTo(0, 0)..lineTo(length, 0),
      Path()..moveTo(size.width - length, 0)..lineTo(size.width, 0)..lineTo(size.width, length),
      Path()..moveTo(0, size.height - length)..lineTo(0, size.height)..lineTo(length, size.height),
      Path()..moveTo(size.width - length, size.height)..lineTo(size.width, size.height)..lineTo(size.width, size.height - length),
    ];
    for (final path in corners) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
