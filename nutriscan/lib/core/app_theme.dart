import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // New Palette: Beige & Pastel Green
  static const primaryGreen = Color(0xFF6B8E23); // Olive Green
  static const pastelGreen = Color(0xFFA7D49B);  // Soft Pastel Green
  static const beigeBg = Color(0xFFFEFAE0);      // Creamy Beige
  static const surfaceBeige = Color(0xFFFDF5E6); // Old Lace Beige
  
  static const warningAmber = Color(0xFFFFB703);
  static const dangerRed = Color(0xFFD00000);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pastelGreen,
        primary: primaryGreen,
        secondary: pastelGreen,
        surface: surfaceBeige,
        error: dangerRed,
      ),
      scaffoldBackgroundColor: beigeBg,
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.light().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: beigeBg,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryGreen),
        titleTextStyle: TextStyle(
          color: primaryGreen,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

}
