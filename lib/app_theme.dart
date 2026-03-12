// ============================================================
//  lib/theme/app_theme.dart
//  Thème visuel de l'application
// ============================================================
//
//  Toutes les couleurs, tailles et styles sont définis ici.
//  Modifier ce fichier change l'apparence de toute l'app.
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Couleurs principales ──────────────────────────────────────
  static const Color couleurPrimaire = Color(0xFF1565C0);    // Bleu profond
  static const Color couleurSecondaire = Color(0xFF42A5F5);  // Bleu clair
  static const Color couleurAccent = Color(0xFF00C853);      // Vert succès
  static const Color couleurErreur = Color(0xFFD32F2F);      // Rouge erreur
  static const Color couleurFond = Color(0xFFF8F9FA);        // Gris très clair
  static const Color couleurCarte = Color(0xFFFFFFFF);       // Blanc
  static const Color couleurTexte = Color(0xFF212121);       // Presque noir
  static const Color couleurTextSecondaire = Color(0xFF757575); // Gris

  // ─── Thème complet de l'application ───────────────────────────
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,

      // ── Couleurs ─────────────────────────────────────────────
      colorScheme: ColorScheme.fromSeed(
        seedColor: couleurPrimaire,
        primary: couleurPrimaire,
        secondary: couleurSecondaire,
        error: couleurErreur,
        surface: couleurCarte,
      ),

      // ── Fond général des écrans ───────────────────────────────
      scaffoldBackgroundColor: couleurFond,

      // ── Police de texte ──────────────────────────────────────
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        headlineMedium: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: couleurTexte,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: couleurTexte,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 15,
          color: couleurTexte,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 13,
          color: couleurTextSecondaire,
        ),
      ),

      // ── AppBar ───────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: couleurPrimaire,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),

      // ── Champs de texte ──────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: couleurPrimaire, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: couleurErreur),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: couleurTextSecondaire,
        ),
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFFBDBDBD),
        ),
      ),

      // ── Boutons principaux ───────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: couleurPrimaire,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 2,
        ),
      ),

      // ── Boutons secondaires ──────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: couleurPrimaire,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: couleurPrimaire, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // ── Navigation bas ───────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: couleurPrimaire,
        unselectedItemColor: Color(0xFF9E9E9E),
        showUnselectedLabels: true,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Cartes (CORRIGÉ) ─────────────────────────────────────
      cardTheme: CardThemeData(
        color: couleurCarte,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}