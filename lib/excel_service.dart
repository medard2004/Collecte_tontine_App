// ============================================================
//  lib/services/excel_service.dart
//  Service d'export Excel (.xlsx)
// ============================================================
//
//  Ce fichier génère un fichier Excel à partir des collectes.
//  Il utilise le package "excel" pour créer le fichier,
//  et "path_provider" pour le sauvegarder sur le téléphone.
//  Ensuite "share_plus" ouvre le menu de partage.
// ============================================================

import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:tontine_app/collecte_model.dart';

class ExcelService {
  // ─── Génère et partage le fichier Excel ───────────────────────
  //
  // collectes : liste des collectes à exporter
  // Retourne true si succès, false si erreur
  Future<bool> exporterCollectes(List<Collecte> collectes) async {
    try {
      // ── 1. Créer un nouveau classeur Excel ────────────────────
      final excel = Excel.createExcel();

      // ── 2. Sélectionner (ou créer) la feuille "Collectes" ─────
      final Sheet feuille = excel['Collectes'];

      // ── 3. Supprimer la feuille vide créée par défaut ─────────
      // Excel crée toujours une feuille "Sheet1" par défaut
      excel.delete('Sheet1');

      // ── 4. Style pour les en-têtes (fond bleu, texte blanc) ───
      final CellStyle stylEnTete = CellStyle(
        bold: true,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'), // Texte blanc
        backgroundColorHex: ExcelColor.fromHexString('#1565C0'), // Fond bleu
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      // ── 5. Style pour les lignes paires (fond gris clair) ─────
      final CellStyle stylLignePaire = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#F5F5F5'),
      );

      // ── 6. Écrire la ligne d'en-têtes (ligne 0) ───────────────
      final List<String> entetes = [
        'Date',
        'Promoteur',
        'Nom Client',
        'N° Carnet',
        'Mise (FCFA)',
        'Montant Donné (FCFA)',
        'Nombre de Mises',
        'Position Carnet',
        'Monnaie Restante (FCFA)',
        'État Tontine',
      ];

      for (int col = 0; col < entetes.length; col++) {
        final cell = feuille.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0),
        );
        cell.value = TextCellValue(entetes[col]);
        cell.cellStyle = stylEnTete;
      }

      // ── 7. Écrire les données de chaque collecte ──────────────
      for (int i = 0; i < collectes.length; i++) {
        final collecte = collectes[i];
        final rowIndex = i + 1; // Ligne 0 = en-têtes, données à partir de 1
        final bool estLignePaire = i % 2 == 1;

        // Liste des valeurs dans l'ordre des colonnes
        final List<CellValue> valeurs = [
          TextCellValue(collecte.date),
          TextCellValue(collecte.promoteur),
          TextCellValue(collecte.nomClient),
          TextCellValue(collecte.numeroCarnet),
          IntCellValue(collecte.mise),
          DoubleCellValue(collecte.montantDonne),
          DoubleCellValue(collecte.nombreMises),
          IntCellValue(collecte.positionCarnet),
          DoubleCellValue(collecte.monnaieRestante ?? 0),
          TextCellValue(_libeleEtat(collecte.etatTontine)),
        ];

        for (int col = 0; col < valeurs.length; col++) {
          final cell = feuille.cell(
            CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
          );
          cell.value = valeurs[col];
          if (estLignePaire) {
            cell.cellStyle = stylLignePaire;
          }
        }
      }

      // ── 8. Ajuster la largeur des colonnes ────────────────────
      // (valeurs approximatives en caractères)
      final List<int> largeurs = [12, 18, 20, 12, 14, 20, 16, 16, 22, 15];
      for (int col = 0; col < largeurs.length; col++) {
        feuille.setColumnWidth(col, largeurs[col].toDouble());
      }

      // ── 9. Sauvegarder le fichier sur le téléphone ────────────
      final Directory dossierTemp = await getTemporaryDirectory();
      final String dateNow = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
      final String cheminFichier = '${dossierTemp.path}/collectes_$dateNow.xlsx';

      // Encode le classeur en bytes et écrit dans le fichier
      final List<int>? bytes = excel.encode();
      if (bytes == null) return false;

      final File fichier = File(cheminFichier);
      await fichier.writeAsBytes(bytes);

      // ── 10. Ouvrir le menu de partage du téléphone ────────────
      // L'utilisateur pourra envoyer par WhatsApp, email, Drive, etc.
      await Share.shareXFiles(
        [XFile(cheminFichier, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
        subject: 'Collectes Tontine - $dateNow',
        text: 'Fichier Excel des collectes du ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
      );

      return true;
    } catch (e) {
      // En cas d'erreur, affiche dans la console et retourne false
      print('Erreur export Excel: $e');
      return false;
    }
  }

  // ─── Convertit le code état en libellé complet ────────────────
  String _libeleEtat(String code) {
    switch (code) {
      case 'N':
        return 'Nouvelle tontine';
      case 'C':
        return 'Clôture de tontine';
      default:
        return '-';
    }
  }
}
