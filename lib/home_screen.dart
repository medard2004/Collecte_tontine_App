
import 'package:flutter/material.dart';
import 'package:tontine_app/liste_collectes_screen.dart';
import 'package:tontine_app/nouvelle_collecte_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ─── Index de l'onglet actif (0 = Nouvelle collecte) ─────────
  int _indexActif = 0;

  final List<Widget> _ecrans = const [
    NouvelleCollecteScreen(),   // Onglet 0 : Formulaire
    ListeCollectesScreen(),     // Onglet 1 : Liste
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── L'écran affiché dépend de l'onglet actif ────────────
      // IndexedStack garde tous les écrans en mémoire
      // (meilleur que PageView pour préserver l'état)
      body: IndexedStack(
        index: _indexActif,
        children: _ecrans,
      ),

      // ── Barre de navigation inférieure ──────────────────────
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          // Ombre légère au-dessus de la barre
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _indexActif,
          onTap: (index) => setState(() => _indexActif = index),
          items: [
            // ── Onglet 1 : Nouvelle collecte ──────────────────
            BottomNavigationBarItem(
              icon: const Icon(Icons.add_circle_outline),
              activeIcon: const Icon(Icons.add_circle),
              label: 'Nouvelle collecte',
              tooltip: 'Enregistrer une collecte',
            ),
            // ── Onglet 2 : Liste des collectes ────────────────
            BottomNavigationBarItem(
              icon: const Icon(Icons.list_alt_outlined),
              activeIcon: const Icon(Icons.list_alt),
              label: 'Collectes',
              tooltip: 'Voir les collectes enregistrées',
            ),
          ],
        ),
      ),
    );
  }
}
