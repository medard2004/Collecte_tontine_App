// ============================================================
//  lib/models/collecte_model.dart
//  Modèle de données pour une collecte de tontine
// ============================================================
//
//  Ce fichier définit la structure d'une "collecte".
//  Une collecte = un paiement enregistré par le collecteur
//  pour un client pendant sa tournée.
//
//  Le modèle contient :
//  - toMap()   → pour sauvegarder dans SQLite
//  - fromMap() → pour lire depuis SQLite
// ============================================================

class Collecte {
  // ─── Identifiant unique (généré automatiquement par SQLite) ───
  final int? id;

  // ─── Section 1 : Informations générales ───────────────────────
  final String date;        // Date de la collecte (format: dd/MM/yyyy)
  final String promoteur;   // Nom du collecteur / promoteur

  // ─── Section 2 : Informations client ──────────────────────────
  final String nomClient;       // Nom complet du client
  final String numeroCarnet;    // Numéro du carnet du client

  // ─── Section 3 : Informations de mise ─────────────────────────
  final int mise;               // Valeur de la mise (500, 1000, 2000, 5000)
  final double montantDonne;    // Montant réellement donné par le client
  final double nombreMises;     // Montant donné / Mise (calculé auto)
  final int positionCarnet;     // Position dans le carnet (ex: 1 à 30)

  // ─── Section 4 : Monnaie restante ─────────────────────────────
  final double? monnaieRestante; // Optionnel : monnaie à rendre au client

  // ─── Section 5 : État de la tontine ───────────────────────────
  // "N" = Nouvelle tontine, "C" = Clôture, "" = non renseigné
  final String etatTontine;

  // ─── Constructeur ─────────────────────────────────────────────
  Collecte({
    this.id,
    required this.date,
    required this.promoteur,
    required this.nomClient,
    required this.numeroCarnet,
    required this.mise,
    required this.montantDonne,
    required this.nombreMises,
    required this.positionCarnet,
    this.monnaieRestante,
    this.etatTontine = '',
  });

  // ─── Convertit l'objet en Map pour SQLite ─────────────────────
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'promoteur': promoteur,
      'nomClient': nomClient,
      'numeroCarnet': numeroCarnet,
      'mise': mise,
      'montantDonne': montantDonne,
      'nombreMises': nombreMises,
      'positionCarnet': positionCarnet,
      'monnaieRestante': monnaieRestante,
      'etatTontine': etatTontine,
    };
  }

  // ─── Crée un objet Collecte depuis une Map SQLite ──────────────
  factory Collecte.fromMap(Map<String, dynamic> map) {
    return Collecte(
      id: map['id'] as int?,
      date: map['date'] as String,
      promoteur: map['promoteur'] as String,
      nomClient: map['nomClient'] as String,
      numeroCarnet: map['numeroCarnet'] as String,
      mise: map['mise'] as int,
      montantDonne: (map['montantDonne'] as num).toDouble(),
      nombreMises: (map['nombreMises'] as num).toDouble(),
      positionCarnet: map['positionCarnet'] as int,
      monnaieRestante: map['monnaieRestante'] != null
          ? (map['monnaieRestante'] as num).toDouble()
          : null,
      etatTontine: map['etatTontine'] as String? ?? '',
    );
  }

  // ─── Crée une copie modifiée de l'objet ───────────────────────
  // Utile pour l'écran de modification
  Collecte copyWith({
    int? id,
    String? date,
    String? promoteur,
    String? nomClient,
    String? numeroCarnet,
    int? mise,
    double? montantDonne,
    double? nombreMises,
    int? positionCarnet,
    double? monnaieRestante,
    String? etatTontine,
  }) {
    return Collecte(
      id: id ?? this.id,
      date: date ?? this.date,
      promoteur: promoteur ?? this.promoteur,
      nomClient: nomClient ?? this.nomClient,
      numeroCarnet: numeroCarnet ?? this.numeroCarnet,
      mise: mise ?? this.mise,
      montantDonne: montantDonne ?? this.montantDonne,
      nombreMises: nombreMises ?? this.nombreMises,
      positionCarnet: positionCarnet ?? this.positionCarnet,
      monnaieRestante: monnaieRestante ?? this.monnaieRestante,
      etatTontine: etatTontine ?? this.etatTontine,
    );
  }
}
