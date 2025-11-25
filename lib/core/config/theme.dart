import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Couleurs
  static const Color primaryColor = Color(0xFF007AFF); // Un bleu moderne et accessible
  static const Color secondaryColor = Color(0xFF5AC8FA);
  static const Color backgroundColor = Color(0xFFF2F2F7);
  static const Color textColor = Color(0xFF1D1D1F);
  static const Color subtleTextColor = Color(0xFF6E6E73);

  static final ThemeData lightTheme = ThemeData(
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,

    // Thème de l'AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: backgroundColor,
      elevation: 0,
      iconTheme: const IconThemeData(color: primaryColor),
      titleTextStyle: GoogleFonts.nunito(
        color: textColor,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),

    // Thème de la barre de navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: primaryColor,
      unselectedItemColor: subtleTextColor,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),

    // Thème des textes
    textTheme: TextTheme(
      displayLarge: GoogleFonts.nunito(fontSize: 34, fontWeight: FontWeight.bold, color: textColor),
      displayMedium: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.bold, color: textColor),
      headlineSmall: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.normal, color: textColor),
      bodyLarge: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.normal, color: textColor),
      bodyMedium: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.normal, color: subtleTextColor),
    ),

    // Thème des boutons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
  );
}
