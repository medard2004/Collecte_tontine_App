
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';  // Pour orienter l'écran
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';            // GetX
import 'package:provider/provider.dart';
import 'package:tontine_app/app_theme.dart';
import 'package:tontine_app/collecte_provider.dart';
import 'package:tontine_app/home_screen.dart';  

void main() async {
  // ── Assure que Flutter est initialisé avant tout ────────────
  WidgetsFlutterBinding.ensureInitialized();

  // ── Verrouille l'orientation en portrait (mode mobile terrain)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Lance l'application ─────────────────────────────────────
  runApp(const TontineApp());
}

// ─── Widget racine de l'application ──────────────────────────
class TontineApp extends StatelessWidget {
  const TontineApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ── MultiProvider : enregistre tous les providers de l'app ─
    // Si l'app grandit, on ajoute d'autres providers ici
    return MultiProvider(
      providers: [
        // CollecteProvider gère toutes les données des collectes
        ChangeNotifierProvider(
          create: (_) => CollecteProvider(),
        ),
      ],

      // ── GetMaterialApp remplace MaterialApp pour activer GetX ─
      // GetX permet : Get.to(), Get.back(), Get.snackbar(), etc.
      child: GetMaterialApp(
        // ── Nom affiché dans le gestionnaire de tâches ──────────
        title: 'TontineApp',

        // ── Thème de l'application (défini dans app_theme.dart) ─
        theme: AppTheme.theme,

        // ── Désactive la bannière "DEBUG" en haut à droite ──────
        debugShowCheckedModeBanner: false,

        // ── Paramètres de localisation (français) ───────────────
        locale: const Locale('fr', 'FR'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [
          Locale('fr', 'FR'),
          Locale('en', 'US'),
        ],

        // ── Écran de démarrage ───────────────────────────────────
        home: const HomeScreen(),

        // ── Configuration des toasts GetX (style global) ─────────
        // Les toasts individuels peuvent surcharger ces valeurs
        defaultTransition: Transition.fadeIn,
      ),
    );
  }
}
