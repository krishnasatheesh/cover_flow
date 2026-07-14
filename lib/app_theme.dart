import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFFE07B00);
  static const Color primaryDark = Color(0xFFC06500);
  static const Color primaryLight = Color(0xFFFFF3E0);
  static const Color accent = Color(0xFF388E3C);
  static const Color danger = Color(0xFFC62828);
  static const Color surface = Color(0xFFFFFBF5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMid = Color(0xFF5D4037);
  static const Color textLight = Color(0xFF8D6E63);
  static const Color divider = Color(0xFFE8D5C4);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: surface,
      ),
      scaffoldBackgroundColor: surface,
      textTheme: GoogleFonts.notoSansTextTheme().copyWith(
        displayLarge: GoogleFonts.notoSans(
            fontSize: 32, fontWeight: FontWeight.bold, color: textDark),
        headlineMedium: GoogleFonts.notoSans(
            fontSize: 26, fontWeight: FontWeight.bold, color: textDark),
        titleLarge: GoogleFonts.notoSans(
            fontSize: 22, fontWeight: FontWeight.w600, color: textDark),
        titleMedium: GoogleFonts.notoSans(
            fontSize: 19, fontWeight: FontWeight.w600, color: textDark),
        bodyLarge: GoogleFonts.notoSans(
            fontSize: 18, fontWeight: FontWeight.normal, color: textDark),
        bodyMedium: GoogleFonts.notoSans(fontSize: 16, color: textMid),
        labelLarge: GoogleFonts.notoSans(
            fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.notoSans(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white, size: 28),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          textStyle: GoogleFonts.notoSans(
              fontSize: 18, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          elevation: 2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2.5),
        ),
        labelStyle: GoogleFonts.notoSans(fontSize: 16, color: textMid),
        hintStyle: GoogleFonts.notoSans(fontSize: 16, color: textLight),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      ),
  cardTheme: CardThemeData(
  color: cardBg,
  elevation: 2,
  shadowColor: Colors.black12,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: textLight,
        selectedLabelStyle: GoogleFonts.notoSans(
            fontSize: 14, fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.notoSans(fontSize: 13),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedIconTheme: const IconThemeData(size: 30),
        unselectedIconTheme: const IconThemeData(size: 26),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        sizeConstraints: BoxConstraints.tightFor(width: 64, height: 64),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textDark,
        contentTextStyle:
            GoogleFonts.notoSans(fontSize: 16, color: Colors.white),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    );
  }
}