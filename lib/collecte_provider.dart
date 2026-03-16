// ============================================================
//  lib/providers/collecte_provider.dart
//  Provider : gestion d'état des collectes
// ============================================================
//
//  Le Provider est le "cerveau" de l'application.
//  Il contient :
//  - la liste des collectes en mémoire
//  - les méthodes pour ajouter, modifier, supprimer
//  - la logique de recherche et filtrage
//  - l'appel à l'export Excel
//
//  Chaque fois que les données changent, notifyListeners()
//  est appelé → l'UI se reconstruit automatiquement.
// ============================================================

import 'package:flutter/material.dart';
import 'package:tontine_app/collecte_model.dart';
import 'package:tontine_app/database_service.dart';
import 'package:tontine_app/excel_service.dart';

class CollecteProvider extends ChangeNotifier {
  // ─── Services ─────────────────────────────────────────────────
  final DatabaseService _dbService = DatabaseService();
  final ExcelService _excelService = ExcelService();

  // ─── État interne ─────────────────────────────────────────────
  List<Collecte> _collectes = [];       // Toutes les collectes chargées
  bool _isLoading = false;              // Indicateur de chargement
  String _searchQuery = '';             // Texte de recherche actuel
  String? _filterDate;                  // Filtre par date
  int? _filterMise;                     // Filtre par mise
  String? _filterPromoter;             // Filtre par promoteur
  List<String> _promoters = [];         // Liste des promoteurs (pour filtres)
  List<int> _misesDisponibles = [];    // Toutes les mises (prédéfinies + personnalisées)

  // ─── Getters publics (l'UI lit ces valeurs) ───────────────────
  List<Collecte> get collectes => _collectes;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get filterDate => _filterDate;
  int? get filterMise => _filterMise;
  String? get filterPromoter => _filterPromoter;
  List<String> get promoters => _promoters;
  List<int> get misesDisponibles => _misesDisponibles;

  // ─── Total des montants visibles (après filtres/recherche)
  double get totalMontantDonne =>
      _collectes.fold(0.0, (sum, c) => sum + c.montantDonne);

  // ─── Indique si des filtres sont actifs ───────────────────────
  bool get hasActiveFilters =>
      _filterDate != null || _filterMise != null || _filterPromoter != null;

  // ─── CHARGER toutes les collectes depuis la DB ────────────────
  Future<void> chargerCollectes() async {
    _setLoading(true);
    try {
      _collectes = await _dbService.getAllCollectes();
      await _chargerPromoters();
      await _chargerMisesDisponibles();
    } finally {
      _setLoading(false);
    }
  }

  // ─── AJOUTER une nouvelle collecte ───────────────────────────
  // Retourne true si succès
  Future<bool> ajouterCollecte(Collecte collecte) async {
    try {
      await _dbService.insertCollecte(collecte);
      await chargerCollectes(); // Recharge la liste à jour
      return true;
    } catch (e) {
      print('Erreur ajout collecte: $e');
      return false;
    }
  }

  // ─── MODIFIER une collecte existante ─────────────────────────
  Future<bool> modifierCollecte(Collecte collecte) async {
    try {
      await _dbService.updateCollecte(collecte);
      await chargerCollectes();
      return true;
    } catch (e) {
      print('Erreur modification collecte: $e');
      return false;
    }
  }

  // ─── SUPPRIMER une collecte ───────────────────────────────────
  Future<bool> supprimerCollecte(int id) async {
    try {
      await _dbService.deleteCollecte(id);
      await chargerCollectes();
      return true;
    } catch (e) {
      print('Erreur suppression collecte: $e');
      return false;
    }
  }

  // ─── RECHERCHER par nom ou numéro carnet ──────────────────────
  Future<void> rechercherCollectes(String query) async {
    _searchQuery = query;
    _setLoading(true);
    try {
      if (query.isEmpty) {
        await _appliquerFiltres(); // Si vide, réapplique les filtres
      } else {
        _collectes = await _dbService.searchCollectes(query);
      }
    } finally {
      _setLoading(false);
    }
  }

  // ─── APPLIQUER les filtres ─────────────────────────────────────
  Future<void> _appliquerFiltres() async {
    _collectes = await _dbService.filterCollectes(
      date: _filterDate,
      mise: _filterMise,
      promoteur: _filterPromoter,
    );
    notifyListeners();
  }

  // ─── DÉFINIR le filtre par date ───────────────────────────────
  Future<void> setFilterDate(String? date) async {
    _filterDate = date;
    await _appliquerFiltres();
  }

  // ─── DÉFINIR le filtre par mise ───────────────────────────────
  Future<void> setFilterMise(int? mise) async {
    _filterMise = mise;
    await _appliquerFiltres();
  }

  // ─── DÉFINIR le filtre par promoteur ──────────────────────────
  Future<void> setFilterPromoter(String? promoteur) async {
    _filterPromoter = promoteur;
    await _appliquerFiltres();
  }

  // ─── RÉINITIALISER tous les filtres ──────────────────────────
  Future<void> reinitialiserFiltres() async {
    _filterDate = null;
    _filterMise = null;
    _filterPromoter = null;
    _searchQuery = '';
    await chargerCollectes();
  }

  // ─── EXPORTER en Excel ────────────────────────────────────────
  // Retourne true si succès
  Future<bool> exporterExcel() async {
    // On exporte les collectes actuellement visibles (filtrées ou toutes)
    return await _excelService.exporterCollectes(_collectes);
  }

  // ─── Charger la liste des promoteurs distincts ────────────────
  Future<void> _chargerPromoters() async {
    _promoters = await _dbService.getAllPromoters();
  }

  // ─── Charger toutes les mises disponibles (prédéfinies + personnalisées)
  Future<void> _chargerMisesDisponibles() async {
    _misesDisponibles = await _dbService.getAllMises();
    notifyListeners();
  }

  // ─── Helper : mettre à jour l'indicateur de chargement ────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // Notifie l'UI
  }
}
