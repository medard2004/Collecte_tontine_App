// ============================================================
//  lib/screens/liste_collectes_screen.dart
//  Écran 2 : Liste de toutes les collectes
// ============================================================
//
//  Cet écran affiche toutes les collectes enregistrées.
//  Fonctionnalités :
//  - Recherche par nom client ou numéro carnet
//  - Filtres par date, mise, promoteur
//  - Export Excel de toutes les collectes visibles
//  - Navigation vers l'écran de modification
//  - Suppression avec confirmation
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tontine_app/app_theme.dart';
import 'package:tontine_app/collecte_model.dart';
import 'package:tontine_app/collecte_provider.dart';
import 'package:tontine_app/nouvelle_collecte_screen.dart';
import 'package:tontine_app/widgets_communs.dart';

class ListeCollectesScreen extends StatefulWidget {
  const ListeCollectesScreen({super.key});

  @override
  State<ListeCollectesScreen> createState() => _ListeCollectesScreenState();
}

class _ListeCollectesScreenState extends State<ListeCollectesScreen> {
  // ─── Contrôleur de la barre de recherche ─────────────────────
  final _rechercheController = TextEditingController();

  // ─── Formateur de monnaie ─────────────────────────────────────
  final _formatMonnaire = NumberFormat('#,###', 'fr_FR');

  @override
  void initState() {
    super.initState();
    // Charge les collectes au démarrage de l'écran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollecteProvider>().chargerCollectes();
    });
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  // ─── Ouvrir l'écran de modification ──────────────────────────
  void _ouvrirModification(Collecte collecte) {
    Get.to(
      () => NouvelleCollecteScreen(collecteAModifier: collecte),
      transition: Transition.rightToLeft,
    );
  }

  // ─── Confirmer et supprimer une collecte ──────────────────────
  Future<void> _confirmerSuppression(BuildContext context, Collecte collecte) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Supprimer la collecte ?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'La collecte de ${collecte.nomClient} (carnet ${collecte.numeroCarnet}) '
          'sera définitivement supprimée.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: AppTheme.couleurTextSecondaire),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.couleurErreur,
              minimumSize: const Size(80, 40),
            ),
            child: Text(
              'Supprimer',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirme == true && context.mounted) {
      final succes = await context.read<CollecteProvider>().supprimerCollecte(collecte.id!);
      if (succes) {
        Get.snackbar(
          'Supprimé',
          'La collecte a été supprimée.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.grey[700],
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  // ─── Ouvrir le panneau de filtres ────────────────────────────
  void _ouvrirFiltres() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _PanneauFiltres(),
    );
  }

  // ─── Exporter en Excel ────────────────────────────────────────
  Future<void> _exporter() async {
    final provider = context.read<CollecteProvider>();

    if (provider.collectes.isEmpty) {
      Get.snackbar(
        'Aucune donnée',
        'Il n\'y a pas de collectes à exporter.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
      return;
    }

    // Toast de chargement
    Get.snackbar(
      'Export en cours...',
      'Génération du fichier Excel.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.couleurPrimaire,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      duration: const Duration(seconds: 2),
      showProgressIndicator: true,
      progressIndicatorBackgroundColor: Colors.white24,
      progressIndicatorValueColor:
          const AlwaysStoppedAnimation<Color>(Colors.white),
    );

    final succes = await provider.exporterExcel();

    if (!succes) {
      Get.snackbar(
        'Erreur export',
        'Impossible de générer le fichier Excel.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppTheme.couleurErreur,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Collectes'),
        actions: [
          // Bouton filtre (badge rouge si filtre actif)
          Consumer<CollecteProvider>(
            builder: (_, provider, __) => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filtrer',
                  onPressed: _ouvrirFiltres,
                ),
                if (provider.hasActiveFilters)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bouton export Excel
          // Ajouter un bouton d'export dans la barre d'applications pour un accès rapide
          GestureDetector(
            onTap: _exporter,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: const [
                  Icon(Icons.file_download_outlined, size: 18, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Exporter',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // child: IconButton(
              //   icon: const Icon(Icons.download_outlined),
              //   tooltip: 'Exporter (Excel)',
              //   onPressed: _exporter,
              // ),
            ),
          ),
          
          const SizedBox(width: 12),
        ],
      ),

      body: Column(
        children: [
          // ─── Barre de recherche ─────────────────────────────
          Container(
            height: 55,
            color: AppTheme.couleurPrimaire,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextField(
              controller: _rechercheController,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
              onChanged: (val) =>
                  context.read<CollecteProvider>().rechercherCollectes(val),
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou n° carnet...',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.white60,
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _rechercheController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          _rechercheController.clear();
                          context.read<CollecteProvider>().rechercherCollectes('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // ─── Compteur + bouton reset filtres ─────────────────
          Consumer<CollecteProvider>(
            builder: (_, provider, __) {
              return Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            '${provider.collectes.length} collecte${provider.collectes.length > 1 ? 's' : ''}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppTheme.couleurTextSecondaire,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Total : ${_formatMonnaire.format(provider.totalMontantDonne)} F',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.couleurTextSecondaire,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (provider.hasActiveFilters)
                      GestureDetector(
                        onTap: () {
                          provider.reinitialiserFiltres();
                          _rechercheController.clear();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.close, size: 14, color: Colors.orange),
                              const SizedBox(width: 4),
                              Text(
                                'Effacer les filtres',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          const Divider(height: 1),

          // ─── Liste des collectes ──────────────────────────────
          Expanded(
            child: Consumer<CollecteProvider>(
              builder: (_, provider, __) {
                // Chargement
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.couleurPrimaire,
                    ),
                  );
                }

                // Liste vide
                if (provider.collectes.isEmpty) {
                  return EcranVide(
                    message: provider.hasActiveFilters || provider.searchQuery.isNotEmpty
                        ? 'Aucune collecte ne correspond\nà votre recherche.'
                        : 'Aucune collecte enregistrée.\nTapez sur "+" pour commencer.',
                    icone: provider.hasActiveFilters
                        ? Icons.search_off
                        : Icons.inbox_outlined,
                  );
                }

                // Liste des cartes de collecte
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: provider.collectes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final collecte = provider.collectes[index];
                    return _CarteCollecte(
                      collecte: collecte,
                      formatMonnaie: _formatMonnaire,
                      onModifier: () => _ouvrirModification(collecte),
                      onSupprimer: () => _confirmerSuppression(context, collecte),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ─── Bouton d'export en bas de l'écran ───────────────────
      // bottomNavigationBar: Container(
      //   padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      //   color: Colors.white,
      //   child: BoutonPrincipal(
      //     texte: 'Exporter les collectes (Excel)',
      //     icone: Icons.table_chart_outlined,
      //     onPressed: _exporter,
      //     couleur: const Color(0xFF2E7D32), // Vert Excel
      //   ),
      // ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Widget : Carte d'une collecte dans la liste
// ─────────────────────────────────────────────────────────────
class _CarteCollecte extends StatelessWidget {
  final Collecte collecte;
  final NumberFormat formatMonnaie;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  const _CarteCollecte({
    required this.collecte,
    required this.formatMonnaie,
    required this.onModifier,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onModifier,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Ligne 1 : Nom + état tontine + actions ────────
              Row(
                children: [
                  // Avatar avec initiales
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.couleurPrimaire.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        _initiales(collecte.nomClient),
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.couleurPrimaire,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Nom + numéro carnet
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          collecte.nomClient,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.couleurTexte,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Carnet N° ${collecte.numeroCarnet}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppTheme.couleurTextSecondaire,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Badge état tontine
                  BadgeEtat(etat: collecte.etatTontine),

                  // Menu d'actions (3 points)
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppTheme.couleurTextSecondaire,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (val) {
                      if (val == 'modifier') onModifier();
                      if (val == 'supprimer') onSupprimer();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'modifier',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 18, color: AppTheme.couleurPrimaire),
                            const SizedBox(width: 10),
                            Text('Modifier', style: GoogleFonts.poppins(fontSize: 14)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'supprimer',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline, size: 18, color: AppTheme.couleurErreur),
                            const SizedBox(width: 10),
                            Text(
                              'Supprimer',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppTheme.couleurErreur,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              const SizedBox(height: 10),

              // ── Ligne 2 : Informations financières ────────────
              Row(
                children: [
                  _InfoChip(
                    label: 'Mise',
                    valeur: '${formatMonnaie.format(collecte.mise)} F',
                    couleur: AppTheme.couleurPrimaire,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    label: 'Montant',
                    valeur: '${formatMonnaie.format(collecte.montantDonne)} F',
                    couleur: AppTheme.couleurAccent,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    label: 'Mises',
                    valeur: collecte.nombreMises % 1 == 0
                        ? collecte.nombreMises.toInt().toString()
                        : collecte.nombreMises.toStringAsFixed(1),
                    couleur: const Color(0xFF7B1FA2),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // ── Ligne 3 : Date + promoteur + position ─────────
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 13, color: AppTheme.couleurTextSecondaire),
                  const SizedBox(width: 4),
                  Text(
                    collecte.date,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.couleurTextSecondaire,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.person_outline, size: 13, color: AppTheme.couleurTextSecondaire),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      collecte.promoteur,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.couleurTextSecondaire,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.book_outlined, size: 13, color: AppTheme.couleurTextSecondaire),
                  const SizedBox(width: 4),
                  Text(
                    'Pos. ${collecte.positionCarnet}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.couleurTextSecondaire,
                    ),
                  ),
                ],
              ),

              // ── Monnaie restante (si renseignée) ──────────────
              if (collecte.monnaieRestante != null && collecte.monnaieRestante! > 0) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.currency_exchange, size: 13, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      'Monnaie à rendre : ${formatMonnaie.format(collecte.monnaieRestante!)} F',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.orange[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Extrait les initiales du nom (ex: "Jean Dupont" → "JD")
  String _initiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

// ─────────────────────────────────────────────────────────────
//  Widget : Petit badge d'info (Mise, Montant, Nbre mises)
// ─────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String label;
  final String valeur;
  final Color couleur;

  const _InfoChip({
    required this.label,
    required this.valeur,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: couleur.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: couleur.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: couleur,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              valeur,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: couleur,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Widget : Panneau de filtres (Bottom Sheet)
// ─────────────────────────────────────────────────────────────
class _PanneauFiltres extends StatefulWidget {
  const _PanneauFiltres();

  @override
  State<_PanneauFiltres> createState() => _PanneauFiltresState();
}

class _PanneauFiltresState extends State<_PanneauFiltres> {
  // Copie locale des filtres pour modification avant validation
  String? _dateTemp;
  int? _miseTemp;
  String? _promoteurTemp;

  final DateFormat _formatDate = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    // Récupère les filtres actuels du provider
    final provider = context.read<CollecteProvider>();
    _dateTemp = provider.filterDate;
    _miseTemp = provider.filterMise;
    _promoteurTemp = provider.filterPromoter;
  }

  // ─── Choisir une date filtre ──────────────────────────────────
  Future<void> _choisirDateFiltre() async {
    DateTime dateInitiale = DateTime.now();
    if (_dateTemp != null) {
      try {
        dateInitiale = _formatDate.parse(_dateTemp!);
      } catch (_) {}
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: dateInitiale,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.couleurPrimaire),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => _dateTemp = _formatDate.format(picked));
    }
  }

  // ─── Appliquer les filtres ────────────────────────────────────
  Future<void> _appliquer() async {
    final provider = context.read<CollecteProvider>();
    await provider.setFilterDate(_dateTemp);
    await provider.setFilterMise(_miseTemp);
    await provider.setFilterPromoter(_promoteurTemp);
    if (mounted) Navigator.pop(context);
  }

  // ─── Réinitialiser les filtres ────────────────────────────────
  void _reinitialiser() {
    setState(() {
      _dateTemp = null;
      _miseTemp = null;
      _promoteurTemp = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<CollecteProvider>();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── En-tête du panneau ──────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filtres',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _reinitialiser,
                child: Text(
                  'Tout effacer',
                  style: GoogleFonts.poppins(
                    color: AppTheme.couleurErreur,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Filtre : Date ───────────────────────────────────
          Text(
            'Date',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.couleurTexte,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _choisirDateFiltre,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _dateTemp != null
                      ? AppTheme.couleurPrimaire
                      : const Color(0xFFE0E0E0),
                  width: _dateTemp != null ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: _dateTemp != null
                        ? AppTheme.couleurPrimaire
                        : AppTheme.couleurTextSecondaire,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _dateTemp ?? 'Sélectionner une date',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: _dateTemp != null
                          ? AppTheme.couleurTexte
                          : AppTheme.couleurTextSecondaire,
                    ),
                  ),
                  const Spacer(),
                  if (_dateTemp != null)
                    GestureDetector(
                      onTap: () => setState(() => _dateTemp = null),
                      child: const Icon(Icons.close, size: 18, color: AppTheme.couleurTextSecondaire),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Filtre : Mise ───────────────────────────────────
          Text(
            'Mise',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.couleurTexte,
            ),
          ),
          const SizedBox(height: 8),
          
          // Mises disponibles (scrollable sur la même ligne)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // "Toutes" - option par défaut
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _miseTemp = null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: _miseTemp == null ? AppTheme.couleurPrimaire : Colors.white,
                        border: Border.all(
                          color: _miseTemp == null ? AppTheme.couleurPrimaire : const Color(0xFFE0E0E0),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Toutes',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: _miseTemp == null ? Colors.white : AppTheme.couleurTexte,
                          fontWeight: _miseTemp == null ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
                // Mises disponibles depuis la DB (prédéfinies + personnalisées)
                ...provider.misesDisponibles.map((mise) {
                  final bool selectionne = _miseTemp == mise;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _miseTemp = mise),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: selectionne ? AppTheme.couleurPrimaire : Colors.white,
                          border: Border.all(
                            color: selectionne ? AppTheme.couleurPrimaire : const Color(0xFFE0E0E0),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${mise} F',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: selectionne ? Colors.white : AppTheme.couleurTexte,
                            fontWeight: selectionne ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Filtre : Promoteur ──────────────────────────────
          if (provider.promoters.isNotEmpty) ...[
            Text(
              'Promoteur',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.couleurTexte,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              initialValue: _promoteurTemp,
              style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.couleurTexte),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Tous les promoteurs', style: GoogleFonts.poppins(fontSize: 14)),
                ),
                ...provider.promoters.map(
                  (p) => DropdownMenuItem<String?>(
                    value: p,
                    child: Text(p, style: GoogleFonts.poppins(fontSize: 14)),
                  ),
                ),
              ],
              onChanged: (val) => setState(() => _promoteurTemp = val),
            ),
            const SizedBox(height: 16),
          ],

          // ── Bouton Appliquer ────────────────────────────────
          BoutonPrincipal(
            texte: 'Appliquer les filtres',
            icone: Icons.check,
            onPressed: _appliquer,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
