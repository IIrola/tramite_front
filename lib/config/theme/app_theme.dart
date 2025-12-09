import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clase que define la configuración de diseño y colores de la aplicación.
class AppTheme {
  // Paleta de colores principal
  static const Color primaryDark = Color(0xFF064973);
  static const Color primaryTeal = Color(0xFF02B387);
  static const Color accentCyan = Color(0xFF04D9D9);
  static const Color accentLightCyan = Color(0xFF07C4D9);
  static const Color background = Color(0xFFF2F2F2);
  static const Color textDark = Color(0xFF333333);

  /// Obtiene el tema global de la aplicación.
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.robotoTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryDark,
        primary: primaryDark,
        secondary: primaryTeal,
        background: background,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
    );
  }

  /// Gradiente lineal predefinido utilizado en la UI.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primaryTeal],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
