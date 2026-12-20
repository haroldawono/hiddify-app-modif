# PATCHES.md — modifications Zéphyr (phase P2)

Ce fichier recense chaque modification apportée aux fichiers de Hiddify pour intégrer Zéphyr.
Règle : aucune chaîne en dur, aucun écran Hiddify atteignable quand `ZephyrFlags.expertMode` est false.

| Fichier | Raison | Zone modifiée |
|---|---|---|
| `lib/main.dart` | Point d'entrée Zéphyr conservé pour le canal dev. | Import/commentaire d'intégration |
| `lib/main_prod.dart` | Point d'entrée Zéphyr conservé pour le canal prod. | Import/commentaire d'intégration |
| `lib/bootstrap.dart` | Initialiser la session en mémoire avant `runApp`. | Appel `setSignedOut()` après création du container |
| `lib/core/router/go_router/routing_config_notifier.dart` | Ne rendre les routes Hiddify disponibles qu'en mode expert et appliquer les redirections de session Zéphyr. | `build()`, `_zephyrRoutingConfig()`, provider de session |
| `lib/core/router/go_router/go_router_notifier.dart` | Démarrer sur le splash Zéphyr. | `initialLocation: '/splash'` confirmé |
| `lib/features/app/widget/app.dart` | Appliquer le thème et le titre Zéphyr ; ne pas écouter les imports entrants hors mode expert. | `ZephyrTheme`, titre et écoute conditionnelle |
| `lib/core/router/deep_linking/my_app_links.dart` | Ignorer silencieusement les liens entrants en P2. | Flux `myAppLinks` vide |
| `lib/features/shortcut/shortcut_wrapper.dart` | Rendre les raccourcis presse-papiers et l'ajout de profil inaccessibles hors mode expert. | Raccourcis et `PasteIntent` conditionnels |
| `android/app/src/main/AndroidManifest.xml` | Branding Zéphyr et suppression des intent-filters d'import/deep-link. | label, filtre VIEW et OpenFileActivity |
| `android/app/src/main/kotlin/com/hiddify/hiddify/bg/ServiceNotification.kt` | Afficher Zéphyr dans la notification VPN quand le profil est vide. | Fallback du titre |

## Fichiers Zephyr créés ou modifiés

- `lib/zephyr/core/zephyr_theme.dart` — fond, couleurs et thème Zéphyr.
- `lib/zephyr/core/zephyr_router.dart` — routes Zéphyr et redirections.
- `lib/zephyr/domain/zephyr_flags.dart` — `expertMode` faux par défaut.
- `lib/zephyr/domain/zephyr_session.dart` — états `unknown`, `signedOut`, `active`, `blocked` et `BlockReason`.
- `lib/zephyr/data/zephyr_session_repository.dart` — état en mémoire et providers Riverpod, dont `zephyrSessionStateProvider`.
- `lib/zephyr/widgets/z_logo_mark.dart` — animation fondu/zoom de 600 ms.
- `lib/zephyr/features/splash/splash_page.dart` — splash puis redirection selon la session.
- `lib/zephyr/features/activation/activation_page.dart` — bouton d'activation de test en debug.
- `lib/zephyr/features/home/home_page.dart` — gabarit et retour qui quitte l'application.
- `lib/zephyr/features/blocked/blocked_page.dart` — gabarit d'état bloqué.
- `lib/zephyr/features/settings/settings_page.dart` — gabarit paramètres.
- `lib/zephyr/features/about/about_page.dart` — gabarit À propos et mention Spectre.
- `lib/zephyr/features/gallery/zephyr_gallery_page.dart` — galerie disponible en debug ou mode expert.

## Traductions

Les textes des gabarits sont dans `assets/translations/fr.i18n.json` et `assets/translations/en.i18n.json`, puis régénérés par `dart run slang`.
