// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:flutter/material.dart';

/// Renkler, gölgeler, köşe yarıçapları ve yazı tipi ölçeği burada;
/// tasarım değişince tek dosyaya dokunuyoruz.
class AppColors {
  static const background = Color(0xFFF6F8FB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF0F3F8);
  static const border = Color(0xFFE6EBF2);

  static const primary = Color(0xFF0E9E7C);
  static const primaryDark = Color(0xFF0A7159);
  static const danger = Color(0xFFE0484F);
  static const warning = Color(0xFFD9820F);
  static const info = Color(0xFF3566DC);
  static const purple = Color(0xFF7250D8);

  static const textPrimary = Color(0xFF0E1726);
  static const textSecondary = Color(0xFF5B6A7E);
  static const textMuted = Color(0xFF93A0B3);

  static const onPrimary = Color(0xFFFFFFFF);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0FA882), Color(0xFF06707F)],
  );
  static const onHero = Color(0xFFFFFFFF);
  static const onHeroMuted = Color(0xCCFFFFFF);

  static const chartPalette = [
    Color(0xFF0E9E7C),
    Color(0xFF3566DC),
    Color(0xFF7250D8),
    Color(0xFFD9820F),
    Color(0xFFE0484F),
    Color(0xFF128FA3),
  ];
}

/// Üç kademeli gölge: kartlar, yüzen öğeler ve vurgulu kartlar için.
class AppShadows {
  /// Kart gölgesi tek katman: listelerde onlarca kart olduğu için her
  /// ek bulanıklık katmanı kare süresine doğrudan yansıyor.
  static const card = [
    BoxShadow(color: Color(0x12101828), blurRadius: 10, offset: Offset(0, 3)),
  ];

  static const raised = [
    BoxShadow(color: Color(0x1A101828), blurRadius: 20, offset: Offset(0, 8)),
  ];

  static List<BoxShadow> tinted(Color c) => [
        BoxShadow(
            color: c.withValues(alpha: 0.24),
            blurRadius: 22,
            offset: const Offset(0, 10)),
      ];
}

/// Köşe yarıçapı ve boşluk ölçeği; dört katları kullanılır.
class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
}

/// Para gibi rakamlarda sütunların kaymaması için sabit genişlikli rakamlar.
const _tabular = [FontFeature.tabularFigures()];

class AppText {
  /// Büyük para tutarları — ayrı bir başlık yazı tipi kullanır.
  static const display = TextStyle(
    fontFamily: 'Jakarta',
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.4,
    height: 1.05,
    fontFeatures: _tabular,
  );

  static const money = TextStyle(
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    fontFeatures: _tabular,
  );

  static const sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static const label = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  static const overline = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
  );
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    final text = base.textTheme.apply(
      fontFamily: 'Jakarta',
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.info,
        surface: AppColors.surface,
        error: AppColors.danger,
        onPrimary: AppColors.onPrimary,
        onSurface: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Jakarta',
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      // Yazı rengini apply() belirler. copyWith'e sıfırdan bir TextStyle
      // verilirse renk kaybolup metin görünmez oluyor; bu yüzden mevcut
      // stilin üzerine ekleme yapılıyor.
      textTheme:
          text.copyWith(bodyMedium: text.bodyMedium?.copyWith(height: 1.45)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(
            color: AppColors.textMuted, fontWeight: FontWeight.w400),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(
            color: AppColors.primary, fontWeight: FontWeight.w600),
        prefixIconColor: AppColors.textMuted,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.primary, width: 1.6),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(
              fontFamily: 'Jakarta',
              fontSize: 15.5,
              fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(
              fontFamily: 'Jakarta', fontSize: 15, fontWeight: FontWeight.w600),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
              fontFamily: 'Jakarta', fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(
          color: AppColors.border, space: 1, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        titleTextStyle: const TextStyle(
            fontFamily: 'Jakarta',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(
            fontFamily: 'Jakarta',
            color: Colors.white,
            fontWeight: FontWeight.w500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color c, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: c, width: width),
      );
}
