import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// SSS Trading design tokens - mirrors the web design system
/// (deep wine magenta + antique zari gold on warm ivory cream).
class AppColors {
  static const primary = Color(0xFF8B0A50);
  static const accent = Color(0xFFC41E6B);
  static const primaryDeep = Color(0xFF3E0020);
  static const gold = Color(0xFFD4A574);
  static const goldLight = Color(0xFFE8C9A0);
  static const goldContainer = Color(0xFFFFEEE0);
  static const surface = Color(0xFFFFF8F0);
  static const card = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF7F0E8);
  static const ink = Color(0xFF1A1A2E);
  static const inkVariant = Color(0xFF4A4641);
  static const outline = Color(0xFFE8E1DA);
  static const success = Color(0xFF28A745);
  static const successContainer = Color(0xFFE6F4EA);
  static const onSuccessContainer = Color(0xFF137333);
  static const danger = Color(0xFFDC3545);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      textTheme: _textTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.gold),
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.inkVariant),
        labelStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.inkVariant),
        border: _inputBorder(AppColors.outline),
        enabledBorder: _inputBorder(AppColors.outline),
        focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outline),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.card,
        selectedColor: AppColors.primary,
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.inkVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryDeep,
        contentTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.outline, thickness: 1),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.primary : AppColors.card,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    return GoogleFonts.poppinsTextTheme(base).copyWith(
      displayLarge: GoogleFonts.playfairDisplay(textStyle: base.displayLarge, fontWeight: FontWeight.w700, color: AppColors.ink),
      displayMedium: GoogleFonts.playfairDisplay(textStyle: base.displayMedium, fontWeight: FontWeight.w700, color: AppColors.ink),
      headlineLarge: GoogleFonts.playfairDisplay(textStyle: base.headlineLarge, fontWeight: FontWeight.w700, color: AppColors.ink),
      headlineMedium: GoogleFonts.playfairDisplay(textStyle: base.headlineMedium, fontWeight: FontWeight.w600, color: AppColors.ink),
      headlineSmall: GoogleFonts.playfairDisplay(textStyle: base.headlineSmall, fontWeight: FontWeight.w600, color: AppColors.ink),
      titleLarge: GoogleFonts.playfairDisplay(textStyle: base.titleLarge, fontWeight: FontWeight.w600, color: AppColors.ink),
      titleMedium: GoogleFonts.poppins(textStyle: base.titleMedium, fontWeight: FontWeight.w600, color: AppColors.ink),
      titleSmall: GoogleFonts.poppins(textStyle: base.titleSmall, fontWeight: FontWeight.w600, color: AppColors.ink),
      bodyLarge: GoogleFonts.poppins(textStyle: base.bodyLarge, color: AppColors.ink),
      bodyMedium: GoogleFonts.poppins(textStyle: base.bodyMedium, color: AppColors.ink),
      bodySmall: GoogleFonts.poppins(textStyle: base.bodySmall, color: AppColors.inkVariant),
      labelLarge: GoogleFonts.poppins(textStyle: base.labelLarge, fontWeight: FontWeight.w600),
      labelMedium: GoogleFonts.poppins(textStyle: base.labelMedium, fontWeight: FontWeight.w600),
      labelSmall: GoogleFonts.poppins(textStyle: base.labelSmall, fontWeight: FontWeight.w600),
    );
  }
}

/// Small shared helpers used across screens.
class Ui {
  static final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static String rupees(num v) => currency.format(v);

  static Future<void> openWhatsApp({String text = 'Hi SSS Trading! I need help with saree ordering.'}) async {
    final uri = Uri.parse('https://wa.me/919942272799?text=${Uri.encodeComponent(text)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> callStore() async {
    await launchUrl(Uri.parse('tel:+919942272799'), mode: LaunchMode.externalApplication);
  }
}
