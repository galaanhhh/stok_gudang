import 'package:flutter/material.dart';

/// Palet warna resmi dari Gudang Studio — Design System (DESIGN.md).
class AppColors {
  AppColors._();

  // Brand & Interactive
  static const Color primary = Color(0xFF111318);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color fab = Color(0xFF7B68EE);
  static const Color fabIcon = Color(0xFFFFFFFF);

  // Surfaces
  static const Color surface = Color(0xFFF3F4F8);
  static const Color onSurface = Color(0xFF14161B);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color onSurfaceCard = Color(0xFF14161B);
  static const Color surfaceHero = Color(0xFFEBF0F7);
  static const Color onSurfaceHero = Color(0xFF14161B);
  static const Color surfaceInput = Color(0xFFEDF1F7);
  static const Color onSurfaceInput = Color(0xFF14161B);

  // Avatar & Inks
  static const Color avatarBg = Color(0xFFDCE6F2);
  static const Color onAvatar = Color(0xFF1E293B);
  static const Color inkSecondary = Color(0xFF667085);
  static const Color inkMuted = Color(0xFF98A2B3);

  // Borders & Scrim
  static const Color borderHairline = Color(0xFFE6E8EE);
  static const Color borderPill = Color(0xFFD0D5DD);
  static const Color scrim = Color(0xFF0F1115);

  // Semantic Status Badges
  static const Color statusPendingBg = Color(0xFFF5DFC9);
  static const Color statusPendingText = Color(0xFF4A3520);
  static const Color statusApprovedBg = Color(0xFFDCE9F8);
  static const Color statusApprovedText = Color(0xFF1D4ED8);
  static const Color statusReceivedBg = Color(0xFFDCEEEB);
  static const Color statusReceivedText = Color(0xFF115E59);
  static const Color statusRejectedBg = Color(0xFFFADBD8);
  static const Color statusRejectedText = Color(0xFF991B1B);

  // Ambient shadow (hanya untuk tombol melingkar mengambang)
  static const Color ambientShadow = Color(0x14111318);
}

/// Token jarak dan tata letak dari DESIGN.md.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double gap = 10.0;
  static const double md = 12.0;
  static const double screenX = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 28.0;
  static const double navHeight = 68.0;
  static const double mobileMaxWidth = 390.0;
}

/// Token radius sudut dari DESIGN.md.
class AppRadii {
  AppRadii._();

  static const double tile = 12.0;
  static const double metric = 14.0;
  static const double card = 16.0;
  static const double confirm = 20.0;
  static const double hero = 28.0;
  static const double full = 9999.0;
}

/// Token durasi dan kurva animasi dari DESIGN.md.
class AppMotion {
  AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 150);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve surfaceExitCurve = Cubic(0.3, 0.0, 1.0, 1.0);
}

/// Skala tipografi Plus Jakarta Sans sesuai DESIGN.md.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Plus Jakarta Sans';
  static const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];

  static const TextStyle displayGreeting = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28.0,
    fontWeight: FontWeight.w400,
    height: 34.0 / 28.0,
    letterSpacing: -0.56,
    color: AppColors.onSurface,
  );

  static const TextStyle heroPrompt = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26.0,
    fontWeight: FontWeight.w400,
    height: 32.0 / 26.0,
    letterSpacing: -0.52,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 26.0 / 20.0,
    letterSpacing: -0.20,
    color: AppColors.onSurface,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 20.0 / 15.0,
    letterSpacing: 0.0,
    color: AppColors.onSurface,
  );

  static const TextStyle metricValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    height: 20.0 / 15.0,
    letterSpacing: 0.0,
    color: AppColors.onSurface,
    fontFeatures: tabularNums,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    height: 20.0 / 14.0,
    letterSpacing: 0.0,
    color: AppColors.onSurface,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    height: 16.0 / 12.0,
    letterSpacing: 0.0,
    color: AppColors.onSurface,
  );

  static const TextStyle metaXs = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w400,
    height: 16.0 / 11.0,
    letterSpacing: 0.0,
    color: AppColors.inkSecondary,
  );

  static const TextStyle badgeXs = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.0,
    fontWeight: FontWeight.w600,
    height: 14.0 / 10.0,
    letterSpacing: 0.10,
    color: AppColors.onSurface,
  );
}

/// Konfigurasi ThemeData utama aplikasi Stok Gudang & Permintaan Barang.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.fab,
      onSecondary: AppColors.fabIcon,
      error: AppColors.statusRejectedText,
      onError: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerHighest: AppColors.surfaceHero,
      outline: AppColors.borderHairline,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: const TextTheme(
        displaySmall: AppTypography.displayGreeting,
        headlineMedium: AppTypography.heroPrompt,
        headlineSmall: AppTypography.headlineLg,
        titleMedium: AppTypography.sectionTitle,
        titleSmall: AppTypography.cardTitle,
        bodyMedium: AppTypography.bodySm,
        bodySmall: AppTypography.metaXs,
        labelSmall: AppTypography.badgeXs,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.borderHairline, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceInput,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenX,
          vertical: 13.0,
        ),
        hintStyle: AppTypography.bodySm.copyWith(color: AppColors.inkMuted),
        errorStyle: AppTypography.metaXs.copyWith(
          color: AppColors.statusRejectedText,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: const BorderSide(
            color: AppColors.borderHairline,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: const BorderSide(
            color: AppColors.borderHairline,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: const BorderSide(color: AppColors.fab, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: const BorderSide(
            color: AppColors.statusRejectedText,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          borderSide: const BorderSide(
            color: AppColors.statusRejectedText,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          disabledForegroundColor: AppColors.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(48.0),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: const StadiumBorder(),
          textStyle: AppTypography.cardTitle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceCard,
          foregroundColor: AppColors.onSurface,
          elevation: 0,
          side: const BorderSide(color: AppColors.borderPill, width: 1),
          shape: const StadiumBorder(),
          textStyle: AppTypography.bodySm,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderHairline,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
