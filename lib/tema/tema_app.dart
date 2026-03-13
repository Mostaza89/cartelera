import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================================
/// TemaApp — Tema visual "CineBox"
/// Paleta oscura con acentos púrpura extraída del diseño.
/// ============================================================
class TemaApp {
  // ─── Colores Principales ───────────────────────────────────
  static const Color fondoPrincipal = Color(0xFF0D0D15);
  static const Color superficie = Color(0xFF1A1C2A);
  static const Color superficieClara = Color(0xFF242638);
  static const Color acento = Color(0xFF7B2FF2);
  static const Color acentoClaro = Color(0xFFA855F7);
  static const Color textoPrimario = Color(0xFFFFFFFF);
  static const Color textoSecundario = Color(0xFF8E8EA0);
  static const Color amarilloRating = Color(0xFFF5C518);
  static const Color verdeConfirmacion = Color(0xFF2DD4BF);
  static const Color bordeSutil = Color(0xFF2A2D3E);
  static const Color badgeRojo = Color(0xFFEF4444);
  static const Color naranjaPendiente = Color(0xFFF97316);

  // ─── Gradientes ────────────────────────────────────────────
  static const LinearGradient gradienteBoton = LinearGradient(
    colors: [acento, acentoClaro],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient gradienteFondo = LinearGradient(
    colors: [fondoPrincipal, Color(0xFF12121F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Bordes Redondeados Reutilizables ──────────────────────
  static final BorderRadius bordeRedondeado4 = BorderRadius.circular(4);
  static final BorderRadius bordeRedondeado8 = BorderRadius.circular(8);
  static final BorderRadius bordeRedondeado12 = BorderRadius.circular(12);
  static final BorderRadius bordeRedondeado16 = BorderRadius.circular(16);
  static final BorderRadius bordeRedondeado24 = BorderRadius.circular(24);
  static final BorderRadius bordeRedondeado32 = BorderRadius.circular(32);

  // ─── Sombras ───────────────────────────────────────────────
  static List<BoxShadow> sombraCard = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> sombraAcento = [
    BoxShadow(
      color: acento.withValues(alpha: 0.4),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  // ─── Tema de Material App ──────────────────────────────────
  static ThemeData get temaCineBox {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: fondoPrincipal,
      primaryColor: acento,
      cardColor: superficie,
      colorScheme: const ColorScheme.dark(
        primary: acento,
        secondary: acentoClaro,
        surface: superficie,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fondoPrincipal,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: textoPrimario,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: textoPrimario),
      ),
      textTheme: TextTheme(
        // Título principal grande (ej. "CineBox Explorar")
        displayLarge: GoogleFonts.inter(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textoPrimario,
          letterSpacing: -1.0,
        ),
        // Título mediano (ej. nombre película en detalle)
        displayMedium: GoogleFonts.inter(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textoPrimario,
          letterSpacing: -0.5,
        ),
        // Título de sección (ej. "Sinopsis", "Relacionadas")
        titleLarge: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textoPrimario,
        ),
        // Subtítulo (ej. nombre en card de película)
        titleMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textoPrimario,
        ),
        // Título pequeño (ej. labels de sección)
        titleSmall: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textoSecundario,
          letterSpacing: 1.5,
        ),
        // Texto de cuerpo grande
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: textoSecundario,
          height: 1.6,
        ),
        // Texto de cuerpo normal
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: textoSecundario,
          height: 1.5,
        ),
        // Texto de cuerpo pequeño
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          color: textoSecundario,
          letterSpacing: 0.5,
        ),
        // Etiquetas de botón
        labelLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textoPrimario,
        ),
        // Etiquetas pequeñas (ej. "CATEGORÍAS", "PANTALLA")
        labelSmall: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textoSecundario,
          letterSpacing: 1.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: acento,
          foregroundColor: textoPrimario,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: bordeRedondeado16,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textoPrimario,
          side: const BorderSide(color: bordeSutil),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: bordeRedondeado16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: superficie,
        hintStyle: GoogleFonts.inter(color: textoSecundario, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: bordeRedondeado12,
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      dividerColor: bordeSutil,
    );
  }
}
