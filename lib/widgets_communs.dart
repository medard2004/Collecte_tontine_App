

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tontine_app/app_theme.dart';

// ─────────────────────────────────────────────────────────────
//  SectionTitre : Titre de section avec ligne décorative
//  Exemple : "── Informations client ──"
// ─────────────────────────────────────────────────────────────
class SectionTitre extends StatelessWidget {
  final String titre;
  final IconData? icone;

  const SectionTitre({
    super.key,
    required this.titre,
    this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          // Ligne décorative à gauche
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppTheme.couleurPrimaire,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          // Icône optionnelle
          if (icone != null) ...[
            Icon(icone, size: 18, color: AppTheme.couleurPrimaire),
            const SizedBox(width: 6),
          ],
          // Texte du titre
          Text(
            titre,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.couleurPrimaire,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  ChampTexte : Champ de saisie stylisé et réutilisable
// ─────────────────────────────────────────────────────────────
class ChampTexte extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final TextInputType? clavier;
  final bool obligatoire;
  final bool readOnly;
  final int maxLines;
  final IconData? icone;
  final String? Function(String?)? validateur;
  final void Function(String)? onChanged;

  const ChampTexte({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.clavier,
    this.obligatoire = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.icone,
    this.validateur,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: clavier,
        readOnly: readOnly,
        maxLines: maxLines,
        onChanged: onChanged,
        style: GoogleFonts.poppins(fontSize: 15),
        decoration: InputDecoration(
          // Label avec étoile rouge si obligatoire
          label: RichText(
            text: TextSpan(
              text: label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppTheme.couleurTextSecondaire,
              ),
              children: obligatoire
                  ? [
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: AppTheme.couleurErreur,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ]
                  : [],
            ),
          ),
          hintText: hint,
          prefixIcon: icone != null
              ? Icon(icone, size: 20, color: AppTheme.couleurTextSecondaire)
              : null,
          // Fond gris si lecture seule
          fillColor: readOnly ? const Color(0xFFF5F5F5) : Colors.white,
        ),
        validator: validateur ??
            (obligatoire
                ? (val) => (val == null || val.isEmpty) ? 'Champ requis' : null
                : null),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  BoutonPrincipal : Grand bouton d'action
// ─────────────────────────────────────────────────────────────
class BoutonPrincipal extends StatelessWidget {
  final String texte;
  final IconData icone;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? couleur;

  const BoutonPrincipal({
    super.key,
    required this.texte,
    required this.icone,
    this.onPressed,
    this.isLoading = false,
    this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: couleur ?? AppTheme.couleurPrimaire,
      ),
      child: isLoading
          // Spinner pendant le chargement
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icone, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    texte,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  BadgeEtat : Badge coloré pour l'état de la tontine
// ─────────────────────────────────────────────────────────────
class BadgeEtat extends StatelessWidget {
  final String etat; // 'N', 'C', ou ''

  const BadgeEtat({super.key, required this.etat});

  @override
  Widget build(BuildContext context) {
    if (etat.isEmpty) return const SizedBox.shrink();

    final bool isNouvelle = etat == 'N';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isNouvelle
            ? AppTheme.couleurAccent.withOpacity(0.15)
            : Colors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNouvelle ? AppTheme.couleurAccent : Colors.orange,
          width: 1,
        ),
      ),
      child: Text(
        isNouvelle ? '● Nouvelle' : '● Clôture',
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isNouvelle ? AppTheme.couleurAccent : Colors.orange,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  EcranVide : Affichage quand la liste est vide
// ─────────────────────────────────────────────────────────────
class EcranVide extends StatelessWidget {
  final String message;
  final IconData icone;

  const EcranVide({
    super.key,
    required this.message,
    this.icone = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icone,
            size: 72,
            color: AppTheme.couleurTextSecondaire.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: AppTheme.couleurTextSecondaire,
            ),
          ),
        ],
      ),
    );
  }
}
