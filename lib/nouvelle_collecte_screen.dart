// ============================================================
//  lib/screens/nouvelle_collecte_screen.dart
//  Écran 1 : Formulaire de nouvelle collecte
// ============================================================
//
//  Cet écran contient le formulaire de saisie d'une collecte.
//  Il gère :
//  - La date préremplie (modifiable)
//  - Le calcul automatique du nombre de mises
//  - La validation des champs
//  - L'enregistrement via le Provider
//  - Les toasts de succès/erreur via GetX
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tontine_app/app_theme.dart';
import 'package:tontine_app/collecte_model.dart';
import 'package:tontine_app/collecte_provider.dart';
import 'package:tontine_app/widgets_communs.dart';

class NouvelleCollecteScreen extends StatefulWidget {
  // collecteAModifier est null si c'est une nouvelle collecte
  // Il est renseigné si on vient de l'écran de modification
  final Collecte? collecteAModifier;

  const NouvelleCollecteScreen({
    super.key,
    this.collecteAModifier,
  });

  @override
  State<NouvelleCollecteScreen> createState() => _NouvelleCollecteScreenState();
}

class _NouvelleCollecteScreenState extends State<NouvelleCollecteScreen> {
  // ─── Clé du formulaire (pour valider tous les champs) ────────
  final _formKey = GlobalKey<FormState>();

  // ─── Contrôleurs de champs ────────────────────────────────────
  // Chaque contrôleur gère la valeur d'un champ de texte
  final _dateController = TextEditingController();
  final _promoteurController = TextEditingController();
  final _nomClientController = TextEditingController();
  final _numeroCarnetController = TextEditingController();
  final _montantController = TextEditingController();
  final _nombreMisesController = TextEditingController();
  final _positionCarnetController = TextEditingController();
  final _monnaieRestanteController = TextEditingController();

  // ─── Variables d'état ─────────────────────────────────────────
  int _miseSelectionnee = 1000;    // Mise par défaut : 1000 FCFA
  String _etatTontine = '';        // État tontine : '' | 'N' | 'C'
  bool _isSaving = false;          // Indicateur de sauvegarde en cours

  // ─── Valeurs possibles pour la mise ──────────────────────────
  final List<int> _valeursMises = [500, 1000, 2000, 5000];

  // ─── Indique si on est en mode modification ───────────────────
  bool get _estEnModification => widget.collecteAModifier != null;

  // ─── Formateur de date (format affiché : 12/03/2026) ─────────
  final DateFormat _formatDate = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    // Si modification, on préremplit avec les données existantes
    if (_estEnModification) {
      _preremplirFormulaire(widget.collecteAModifier!);
    } else {
      // Sinon, on met la date d'aujourd'hui
      _dateController.text = _formatDate.format(DateTime.now());
    }
  }

  // ─── Préremplit le formulaire avec une collecte existante ────
  void _preremplirFormulaire(Collecte c) {
    _dateController.text = c.date;
    _promoteurController.text = c.promoteur;
    _nomClientController.text = c.nomClient;
    _numeroCarnetController.text = c.numeroCarnet;
    _miseSelectionnee = c.mise;
    _montantController.text = c.montantDonne.toStringAsFixed(
      c.montantDonne % 1 == 0 ? 0 : 1,
    );
    _nombreMisesController.text = c.nombreMises.toStringAsFixed(
      c.nombreMises % 1 == 0 ? 0 : 1,
    );
    _positionCarnetController.text = c.positionCarnet.toString();
    _monnaieRestanteController.text =
        c.monnaieRestante != null ? c.monnaieRestante.toString() : '';
    _etatTontine = c.etatTontine;
  }

  // ─── Indicateur pour éviter les boucles de recalcule lors de modifications croisées ──
  bool _estEnMiseMontantUpdate = false;

  // ─── Calcul automatique du nombre de mises ───────────────────
  // Appelé chaque fois que le montant change
  void _calculerNombreMises({bool force = false}) {
    if (_estEnMiseMontantUpdate) return;
    final montantText = _montantController.text.trim();
    if (montantText.isEmpty) {
      if (force) {
        _nombreMisesController.text = '';
      }
      return;
    }
    final montant = double.tryParse(montantText);
    if (montant != null && _miseSelectionnee > 0) {
      final nombre = montant / _miseSelectionnee;
      // Affiche en entier si possible, sinon 1 décimale
      _estEnMiseMontantUpdate = true;
      _nombreMisesController.text = nombre % 1 == 0
          ? nombre.toInt().toString()
          : nombre.toStringAsFixed(1);
      _estEnMiseMontantUpdate = false;
    }
  }

  // ─── Calcul automatique du montant donné ─────────────────────
  // Appelé chaque fois que le nombre de mises change
  void _calculerMontantDonne({bool force = false}) {
    if (_estEnMiseMontantUpdate) return;
    final nombreText = _nombreMisesController.text.trim();
    if (nombreText.isEmpty) {
      if (force) {
        _montantController.text = '';
      }
      return;
    }

    final nombre = double.tryParse(nombreText);
    if (nombre != null && _miseSelectionnee > 0) {
      final montant = nombre * _miseSelectionnee;
      _estEnMiseMontantUpdate = true;
      _montantController.text = montant % 1 == 0
          ? montant.toInt().toString()
          : montant.toStringAsFixed(1);
      _estEnMiseMontantUpdate = false;
    }
  }

  // ─── Ouvre un dialogue pour saisir une mise personnalisée ────
  Future<void> _saisirMisePersonnalisee() async {
    final miseController = TextEditingController();
    final newMise = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Mise personnalisée',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: TextFormField(
          controller: miseController,
          keyboardType: TextInputType.number,
          style: GoogleFonts.poppins(fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Entrez la mise (ex: 3000)',
            labelText: 'Montant',
            prefixIcon: const Icon(Icons.monetization_on_outlined),
            suffixText: 'FCFA',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: AppTheme.couleurTextSecondaire),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final valeur = int.tryParse(miseController.text);
              if (valeur != null && valeur > 0) {
                Navigator.pop(ctx, valeur);
              }
            },
            child: Text(
              'Valider',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (newMise != null) {
      setState(() => _miseSelectionnee = newMise);
      // Met à jour les deux champs liés : montant <-> nombre de mises
      _calculerNombreMises();
      _calculerMontantDonne();
    }
  }

  // ─── Ouvre le sélecteur de date ───────────────────────────────
  Future<void> _choisirDate() async {
    // Parse la date actuelle du champ
    DateTime dateInitiale;
    try {
      dateInitiale = _formatDate.parse(_dateController.text);
    } catch (_) {
      dateInitiale = DateTime.now();
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dateInitiale,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        // Applique les couleurs de l'app au sélecteur de date
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.couleurPrimaire,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateController.text = _formatDate.format(picked);
      });
    }
  }

  // ─── Enregistrer ou modifier la collecte ─────────────────────
  Future<void> _enregistrer() async {
    // 1. Valider tous les champs
    if (!_formKey.currentState!.validate()) {
      Get.snackbar(
        'Formulaire incomplet',
        'Veuillez remplir tous les champs obligatoires.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppTheme.couleurErreur,
        colorText: Colors.white,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
      return;
    }

    setState(() => _isSaving = true);

    // 2. Construire l'objet Collecte
    final collecte = Collecte(
      id: _estEnModification ? widget.collecteAModifier!.id : null,
      date: _dateController.text.trim(),
      promoteur: _promoteurController.text.trim(),
      nomClient: _nomClientController.text.trim(),
      numeroCarnet: _numeroCarnetController.text.trim(),
      mise: _miseSelectionnee,
      montantDonne: double.tryParse(_montantController.text) ?? 0,
      nombreMises: double.tryParse(_nombreMisesController.text) ?? 0,
      positionCarnet: int.tryParse(_positionCarnetController.text) ?? 0,
      monnaieRestante: _monnaieRestanteController.text.isNotEmpty
          ? double.tryParse(_monnaieRestanteController.text)
          : null,
      etatTontine: _etatTontine,
    );

    // 3. Appeler le provider pour sauvegarder
    final provider = context.read<CollecteProvider>();
    bool succes;
    if (_estEnModification) {
      succes = await provider.modifierCollecte(collecte);
    } else {
      succes = await provider.ajouterCollecte(collecte);
    }

    setState(() => _isSaving = false);

    if (succes) {
      // ✅ Toast de succès avec GetX
      Get.snackbar(
        _estEnModification ? 'Collecte modifiée !' : 'Collecte enregistrée !',
        _estEnModification
            ? 'Les modifications ont été sauvegardées.'
            : 'La collecte de ${collecte.nomClient} a été enregistrée.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppTheme.couleurAccent,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        duration: const Duration(seconds: 3),
      );

      if (_estEnModification) {
        // Si modification : retourner à l'écran précédent
        Get.back();
      } else {
        // Si nouvelle collecte : vider le formulaire
        _viderFormulaire();
      }
    } else {
      // ❌ Toast d'erreur avec GetX
      Get.snackbar(
        'Erreur',
        'Impossible d\'enregistrer la collecte. Veuillez réessayer.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppTheme.couleurErreur,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
    }
  }

  // ─── Vider le formulaire après enregistrement ─────────────────
  void _viderFormulaire() {
    _formKey.currentState?.reset();
    _nomClientController.clear();
    _numeroCarnetController.clear();
    _montantController.clear();
    _nombreMisesController.clear();
    _positionCarnetController.clear();
    _monnaieRestanteController.clear();
    setState(() {
      _miseSelectionnee = 1000;
      _etatTontine = '';
      // Ne réinitialise pas la date : conserver la date choisie par l'utilisateur
      // jusqu'à ce qu'il décide de la modifier.
    });
  }

  @override
  void dispose() {
    // Important : libérer les contrôleurs de la mémoire
    _dateController.dispose();
    _promoteurController.dispose();
    _nomClientController.dispose();
    _numeroCarnetController.dispose();
    _montantController.dispose();
    _nombreMisesController.dispose();
    _positionCarnetController.dispose();
    _monnaieRestanteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_estEnModification ? 'Modifier la collecte' : 'Nouvelle collecte'),
        // Le bouton retour est automatique si on vient d'un autre écran
        automaticallyImplyLeading: _estEnModification,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ═══════════════════════════════════════════
            //  SECTION 1 : Informations générales
            // ═══════════════════════════════════════════
            const SectionTitre(
              titre: 'Informations générales',
              icone: Icons.info_outline,
            ),

            // Champ Date (prérempli, avec bouton calendrier)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _dateController,
                readOnly: true, // On ouvre le calendrier au lieu de taper
                style: GoogleFonts.poppins(fontSize: 15),
                onTap: _choisirDate,
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Date',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.couleurTextSecondaire,
                      ),
                      children: const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppTheme.couleurErreur),
                        ),
                      ],
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.calendar_today,
                    size: 20,
                    color: AppTheme.couleurTextSecondaire,
                  ),
                  suffixIcon: const Icon(
                    Icons.edit_calendar,
                    color: AppTheme.couleurPrimaire,
                  ),
                ),
                validator: (val) =>
                    (val == null || val.isEmpty) ? 'Champ requis' : null,
              ),
            ),

            // Champ Promoteur
            ChampTexte(
              label: 'Nom du promoteur',
              controller: _promoteurController,
              icone: Icons.person_outline,
              obligatoire: true,
              hint: 'Ex: Jean Dupont',
            ),

            const SizedBox(height: 4),

            // ═══════════════════════════════════════════
            //  SECTION 2 : Informations client
            // ═══════════════════════════════════════════
            const SectionTitre(
              titre: 'Informations client',
              icone: Icons.account_circle_outlined,
            ),

            // Champ Nom du client
            ChampTexte(
              label: 'Nom du client',
              controller: _nomClientController,
              icone: Icons.badge_outlined,
              obligatoire: true,
              hint: 'Prénom et Nom',
            ),

            // Champ Numéro de carnet
            ChampTexte(
              label: 'Numéro du carnet',
              controller: _numeroCarnetController,
              icone: Icons.book_outlined,
              obligatoire: true,
              clavier: TextInputType.text,
              hint: 'Ex: 00123',
            ),

            const SizedBox(height: 4),

            // ═══════════════════════════════════════════
            //  SECTION 3 : Informations de mise
            // ═══════════════════════════════════════════
            const SectionTitre(
              titre: 'Mise et montant',
              icone: Icons.payments_outlined,
            ),

            // Menu déroulant : Valeur de la mise
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DropdownButtonFormField<int>(
                initialValue: _miseSelectionnee,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: AppTheme.couleurTexte,
                ),
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Mise',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.couleurTextSecondaire,
                      ),
                      children: const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppTheme.couleurErreur),
                        ),
                      ],
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.monetization_on_outlined,
                    size: 20,
                    color: AppTheme.couleurTextSecondaire,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: [
                  // Valeurs prédéfinies
                  ..._valeursMises.map((valeur) {
                    return DropdownMenuItem<int>(
                      value: valeur,
                      child: Text(
                        '${valeur.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ')} FCFA',
                        style: GoogleFonts.poppins(fontSize: 15),
                      ),
                    );
                  }).toList(),
                  // Si mise personnalisée existe et n'est pas dans la liste, l'ajouter
                  if (!_valeursMises.contains(_miseSelectionnee))
                    DropdownMenuItem<int>(
                      value: _miseSelectionnee,
                      child: Text(
                        '${_miseSelectionnee.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ')} FCFA (personnalisé)',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: AppTheme.couleurPrimaire,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  // Option personnalisée (valeur spéciale : -1)
                  DropdownMenuItem<int>(
                    value: -1,
                    child: Row(
                      children: [
                        const Icon(Icons.edit, size: 16, color: AppTheme.couleurPrimaire),
                        const SizedBox(width: 8),
                        Text(
                          'Personnalisé',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: AppTheme.couleurPrimaire,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    if (val == -1) {
                      // Ouvre le dialogue de saisie personnalisée
                      _saisirMisePersonnalisee();
                    } else {
                      setState(() => _miseSelectionnee = val);
                      // Met à jour les deux champs liés : montant <-> nombre de mises
                      _calculerNombreMises();
                      _calculerMontantDonne();
                    }
                  }
                },
              ),
            ),

            // Champ Nombre de mises (calculé auto, mais modifiable)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _nombreMisesController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: GoogleFonts.poppins(fontSize: 15),
                // Recalcule le montant donné à chaque frappe
                onChanged: (_) => _calculerMontantDonne(),
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Nombre de mises',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.couleurTextSecondaire,
                      ),
                      children: const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppTheme.couleurErreur),
                        ),
                      ],
                    ),
                  ),
                  hintText: 'Calculé automatiquement',
                  prefixIcon: const Icon(
                    Icons.calculate_outlined,
                    size: 20,
                    color: AppTheme.couleurTextSecondaire,
                  ),
                  // Indication visuelle que c'est auto-calculé
                  helperText: 'Calculé auto : nombre × mise  (modifiable)',
                  helperStyle: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppTheme.couleurPrimaire,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF0F4FF), // Bleu très clair
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Champ requis';
                  if (double.tryParse(val) == null) return 'Entrez un nombre valide';
                  return null;
                },
              ),
            ),

            // Champ Montant donné
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _montantController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 15),
                // Recalcule le nombre de mises à chaque frappe
                onChanged: (_) => _calculerNombreMises(),
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Montant donné',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.couleurTextSecondaire,
                      ),
                      children: const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppTheme.couleurErreur),
                        ),
                      ],
                    ),
                  ),
                  hintText: 'Ex: 3000',
                  prefixIcon: const Icon(
                    Icons.attach_money,
                    size: 20,
                    color: AppTheme.couleurTextSecondaire,
                  ),
                  suffixText: 'FCFA',
                  suffixStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppTheme.couleurTextSecondaire,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Champ requis';
                  if (double.tryParse(val) == null) return 'Entrez un nombre valide';
                  return null;
                },
              ),
            ),

            // Champ Position dans le carnet
            ChampTexte(
              label: 'Position dans le carnet',
              controller: _positionCarnetController,
              icone: Icons.pin_outlined,
              obligatoire: true,
              clavier: TextInputType.number,
              hint: 'Ex: 1 à 30',
              validateur: (val) {
                if (val == null || val.isEmpty) return 'Champ requis';
                final n = int.tryParse(val);
                if (n == null) return 'Entrez un nombre entier';
                return null;
              },
            ),

            const SizedBox(height: 4),

            // ═══════════════════════════════════════════
            //  SECTION 4 : Monnaie restante (optionnel)
            // ═══════════════════════════════════════════
            const SectionTitre(
              titre: 'Monnaie restante (optionnel)',
              icone: Icons.change_circle_outlined,
            ),

            ChampTexte(
              label: 'Monnaie restante',
              controller: _monnaieRestanteController,
              icone: Icons.currency_exchange,
              clavier: TextInputType.number,
              hint: 'Monnaie à rendre au client',
            ),

            const SizedBox(height: 4),

            // ═══════════════════════════════════════════
            //  SECTION 5 : État de la tontine (optionnel)
            // ═══════════════════════════════════════════
            const SectionTitre(
              titre: 'État de la tontine (optionnel)',
              icone: Icons.flag_outlined,
            ),

            // Sélecteur d'état : boutons radio style "chips"
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Option : Aucun état
                  _buildChipEtat('', 'Aucun', Icons.remove),
                  const SizedBox(width: 10),
                  // Option : Nouvelle tontine
                  _buildChipEtat('N', 'Nouvelle', Icons.fiber_new),
                  const SizedBox(width: 10),
                  // Option : Clôture
                  _buildChipEtat('C', 'Clôture', Icons.check_circle_outline),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ═══════════════════════════════════════════
            //  BOUTON D'ENREGISTREMENT
            // ═══════════════════════════════════════════
            BoutonPrincipal(
              texte: _estEnModification
                  ? 'Enregistrer les modifications'
                  : 'Enregistrer la collecte',
              icone: _estEnModification ? Icons.save : Icons.add_circle_outline,
              onPressed: _enregistrer,
              isLoading: _isSaving,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─── Widget pour un chip d'état (N, C, ou vide) ──────────────
  Widget _buildChipEtat(String valeur, String label, IconData icone) {
    final bool estSelectionne = _etatTontine == valeur;

    return GestureDetector(
      onTap: () => setState(() => _etatTontine = valeur),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: estSelectionne ? AppTheme.couleurPrimaire : Colors.white,
          border: Border.all(
            color: estSelectionne ? AppTheme.couleurPrimaire : const Color(0xFFE0E0E0),
            width: estSelectionne ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icone,
              size: 16,
              color: estSelectionne ? Colors.white : AppTheme.couleurTextSecondaire,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: estSelectionne ? FontWeight.w600 : FontWeight.normal,
                color: estSelectionne ? Colors.white : AppTheme.couleurTexte,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
