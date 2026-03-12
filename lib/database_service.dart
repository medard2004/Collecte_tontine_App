// ============================================================
//  lib/services/database_service.dart
//  Service de base de données SQLite
// ============================================================
//
//  Ce fichier gère TOUTE la communication avec SQLite.
//  C'est ici qu'on :
//  - crée la base de données
//  - crée les tables
//  - insère, lit, modifie, supprime les collectes
//
//  Pattern utilisé : Singleton
//  → Une seule instance de la base de données dans toute l'app
// ============================================================

import 'package:sqflite/sqflite.dart';  // Package SQLite
import 'package:path/path.dart';
import 'package:tontine_app/collecte_model.dart';         

class DatabaseService {
  // ─── Singleton : instance unique ──────────────────────────────
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // ─── La base de données (null au départ, initialisée au 1er accès) ────
  static Database? _database;

  // ─── Getter : retourne la DB, l'initialise si nécessaire ──────
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // ─── Initialisation de la base de données ─────────────────────
  Future<Database> _initDatabase() async {
    // Récupère le chemin du dossier de données de l'application
    final dbPath = await getDatabasesPath();

    // Construit le chemin complet du fichier SQLite
    final path = join(dbPath, 'tontine.db');

    // Ouvre (ou crée si inexistant) le fichier SQLite
    return await openDatabase(
      path,
      version: 1,                    // Version de la structure (utile pour migrations)
      onCreate: _createTables,       // Appelé uniquement à la création
    );
  }

  // ─── Création des tables ───────────────────────────────────────
  // Cette méthode est appelée UNE SEULE FOIS lors de la première ouverture
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE collectes (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        date            TEXT    NOT NULL,
        promoteur       TEXT    NOT NULL,
        nomClient       TEXT    NOT NULL,
        numeroCarnet    TEXT    NOT NULL,
        mise            INTEGER NOT NULL,
        montantDonne    REAL    NOT NULL,
        nombreMises     REAL    NOT NULL,
        positionCarnet  INTEGER NOT NULL,
        monnaieRestante REAL,
        etatTontine     TEXT    DEFAULT ''
      )
    ''');
  }

  // ─── INSÉRER une nouvelle collecte ────────────────────────────
  // Retourne l'ID généré par SQLite
  Future<int> insertCollecte(Collecte collecte) async {
    final db = await database;
    return await db.insert(
      'collectes',
      collecte.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // Si conflit, remplace
    );
  }

  // ─── LIRE toutes les collectes ────────────────────────────────
  // Retourne la liste complète, triée par date décroissante
  Future<List<Collecte>> getAllCollectes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collectes',
      orderBy: 'id DESC', // Les plus récentes en premier
    );
    // Convertit chaque Map en objet Collecte
    return maps.map((map) => Collecte.fromMap(map)).toList();
  }

  // ─── LIRE les collectes d'une date précise ────────────────────
  Future<List<Collecte>> getCollectesByDate(String date) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collectes',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Collecte.fromMap(map)).toList();
  }

  // ─── METTRE À JOUR une collecte existante ─────────────────────
  Future<int> updateCollecte(Collecte collecte) async {
    final db = await database;
    return await db.update(
      'collectes',
      collecte.toMap(),
      where: 'id = ?',
      whereArgs: [collecte.id],
    );
  }

  // ─── SUPPRIMER une collecte ───────────────────────────────────
  Future<int> deleteCollecte(int id) async {
    final db = await database;
    return await db.delete(
      'collectes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─── RECHERCHE par nom client ou numéro carnet ────────────────
  Future<List<Collecte>> searchCollectes(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collectes',
      where: 'nomClient LIKE ? OR numeroCarnet LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Collecte.fromMap(map)).toList();
  }

  // ─── FILTRAGE avancé (date + mise + promoteur) ────────────────
  Future<List<Collecte>> filterCollectes({
    String? date,
    int? mise,
    String? promoteur,
  }) async {
    final db = await database;

    // Construction dynamique de la clause WHERE
    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (date != null && date.isNotEmpty) {
      conditions.add('date = ?');
      args.add(date);
    }
    if (mise != null) {
      conditions.add('mise = ?');
      args.add(mise);
    }
    if (promoteur != null && promoteur.isNotEmpty) {
      conditions.add('promoteur = ?');
      args.add(promoteur);
    }

    final whereClause = conditions.isNotEmpty ? conditions.join(' AND ') : null;

    final List<Map<String, dynamic>> maps = await db.query(
      'collectes',
      where: whereClause,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'id DESC',
    );
    return maps.map((map) => Collecte.fromMap(map)).toList();
  }

  // ─── RÉCUPÉRER tous les promoteurs distincts ──────────────────
  // Utile pour remplir le filtre par promoteur
  Future<List<String>> getAllPromoters() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT promoteur FROM collectes ORDER BY promoteur ASC',
    );
    return maps.map((map) => map['promoteur'] as String).toList();
  }

  // ─── RÉCUPÉRER toutes les mises distinctes ────────────────────
  // Retourne les mises prédéfinies + personnalisées triées
  Future<List<int>> getAllMises() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT mise FROM collectes ORDER BY mise ASC',
    );
    return maps.map((map) => map['mise'] as int).toList();
  }
}
