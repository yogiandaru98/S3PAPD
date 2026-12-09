import 'package:flutter/material.dart';

/// Token warna dan tema S3PAPD. Satu sumber untuk web dan Android.
abstract final class AppColors {
  static const navy950 = Color(0xFF050C26);
  static const navy900 = Color(0xFF08163D);
  static const navy800 = Color(0xFF0C2058);
  static const navy700 = Color(0xFF1D4ED8);
  static const navy600 = Color(0xFF2563EB);
  static const navy100 = Color(0xFFEAF1FF);
  static const cyan400 = Color(0xFF22D3EE);
  static const cyan500 = Color(0xFF06B6D4);
  static const canvas = Color(0xFFF4F7FD);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF8FAFF);
  static const surface3 = Color(0xFFEEF3FF);
  static const ink = Color(0xFF0B1633);
  static const inkSoft = Color(0xFF2F3F63);
  static const muted = Color(0xFF5B6B8C);
  static const line = Color(0xFFDCE5F6);
  static const lineStrong = Color(0xFFC3D0E8);
  static const danger = Color(0xFFDC2626);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFFFBEB);
  static const success = Color(0xFF059669);
  static const successSoft = Color(0xFFECFDF5);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFEFF6FF);
  static const indigo = Color(0xFF4F46E5);
  static const indigoSoft = Color(0xFFEEF2FF);
  static const slate = Color(0xFF64748B);
  static const slateSoft = Color(0xFFF1F5F9);

  static const darkCanvas = Color(0xFF060D20);
  static const darkSurface = Color(0xFF0D1730);
  static const darkSurface2 = Color(0xFF0A1329);
  static const darkSurface3 = Color(0xFF162348);
  static const darkInk = Color(0xFFEDF2FF);
  static const darkInkSoft = Color(0xFFC9D6F2);
  static const darkMuted = Color(0xFF9FB0D0);
  static const darkLine = Color(0xFF213159);
  static const darkLineStrong = Color(0xFF31446F);
}

abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final gelap = brightness == Brightness.dark;
    final canvas = gelap ? AppColors.darkCanvas : AppColors.canvas;
    final surface = gelap ? AppColors.darkSurface : AppColors.surface;
    final surface2 = gelap ? AppColors.darkSurface2 : AppColors.surface2;
    final ink = gelap ? AppColors.darkInk : AppColors.ink;
    final inkSoft = gelap ? AppColors.darkInkSoft : AppColors.inkSoft;
    final muted = gelap ? AppColors.darkMuted : AppColors.muted;
    final line = gelap ? AppColors.darkLine : AppColors.line;
    final lineStrong = gelap ? AppColors.darkLineStrong : AppColors.lineStrong;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy700,
      brightness: brightness,
    ).copyWith(
      primary: gelap ? const Color(0xFF93C5FD) : AppColors.navy700,
      onPrimary: gelap ? AppColors.navy950 : Colors.white,
      primaryContainer: gelap ? AppColors.darkSurface3 : AppColors.navy100,
      onPrimaryContainer: gelap ? AppColors.darkInk : AppColors.navy900,
      secondary: AppColors.cyan400,
      onSecondary: AppColors.navy950,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      error: gelap ? const Color(0xFFFCA5A5) : AppColors.danger,
      onError: gelap ? AppColors.navy950 : Colors.white,
      outline: lineStrong,
      outlineVariant: line,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      fontFamily: 'PlusJakartaSans',
    );

    final text = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontSize: 34,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        color: ink,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: ink,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: ink,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 18,
        height: 1.25,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: ink,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: ink,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: inkSoft,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: ink,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: muted,
      ),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: lineStrong),
    );

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: canvas,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 18),
      ),
      iconTheme: IconThemeData(color: inkSoft, size: 22),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder:
            inputBorder.copyWith(borderSide: BorderSide(color: line)),
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        labelStyle: text.bodyMedium?.copyWith(color: muted),
        floatingLabelStyle: text.labelLarge?.copyWith(color: scheme.primary),
        hintStyle:
            text.bodyMedium?.copyWith(color: muted.withValues(alpha: 0.75)),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: text.labelLarge
              ?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: BorderSide(color: lineStrong),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          foregroundColor: ink,
          textStyle: text.labelLarge
              ?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          foregroundColor: gelap ? const Color(0xFF93C5FD) : AppColors.navy700,
          textStyle: text.labelLarge
              ?.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: gelap ? AppColors.darkSurface3 : AppColors.navy950,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: line,
      ),
      dividerColor: line,
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static Color statusColor(String status, BuildContext context) {
    switch (status) {
      case 'diajukan':
        return AppColors.slate;
      case 'diverifikasi':
        return AppColors.info;
      case 'disetujui':
        return AppColors.indigo;
      case 'dikerjakan':
        return AppColors.warning;
      case 'selesai':
        return AppColors.success;
      case 'ditolak':
        return AppColors.danger;
      default:
        return Theme.of(context).colorScheme.outline;
    }
  }

  static Color priorityColor(String? priority) {
    switch (priority) {
      case 'tinggi':
        return AppColors.danger;
      case 'sedang':
        return AppColors.warning;
      case 'rendah':
        return AppColors.slate;
      default:
        return AppColors.slate;
    }
  }

  static Color prioritySoft(String? priority) {
    switch (priority) {
      case 'tinggi':
        return AppColors.dangerSoft;
      case 'sedang':
        return AppColors.warningSoft;
      case 'rendah':
        return AppColors.slateSoft;
      default:
        return AppColors.slateSoft;
    }
  }

  static Color statusSoft(String status) {
    switch (status) {
      case 'diajukan':
        return AppColors.slateSoft;
      case 'diverifikasi':
        return AppColors.infoSoft;
      case 'disetujui':
        return AppColors.indigoSoft;
      case 'dikerjakan':
        return AppColors.warningSoft;
      case 'selesai':
        return AppColors.successSoft;
      case 'ditolak':
        return AppColors.dangerSoft;
      default:
        return AppColors.slateSoft;
    }
  }
}
