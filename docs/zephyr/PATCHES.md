# PATCHES.md — modifications Zéphyr (phase P2)

Ce fichier recense chaque modification apportée aux fichiers de Hiddify pour intégrer Zéphyr.
Règle : aucune chaîne en dur, aucun écran Hiddify atteignable quand `ZephyrFlags.expertMode` est false.

| Fichier | Raison | Zone modifiée |
|---|---|---|
| `lib/main.dart` | Point d'entrée Zéphyr conservé pour le canal dev. | Import/commentaire d'intégration |
| `lib/main_prod.dart` | Point d'entrée Zéphyr conservé pour le canal prod. | Import/commentaire d'intégration |
| `lib/bootstrap.dart` | Initialiser la session en mémoire avant `runApp`. | Appel `setSignedOut()` après création du container |
| `lib/core/router/go_router/routing_config_notifier.dart` | Ne rendre les routes Hiddify disponibles qu'en mode expert et appliquer les redirections de session Zéphyr sans attendre le breakpoint Hiddify. | `build()`, `_zephyrRoutingConfig()`, provider de session |
| `lib/core/router/go_router/go_router_notifier.dart` | Démarrer sur le splash Zéphyr. | `initialLocation: '/splash'` confirmé |
| `lib/features/app/widget/app.dart` | Appliquer le thème et le titre Zéphyr ; ne pas écouter les imports entrants hors mode expert. | `ZephyrTheme`, titre et écoute conditionnelle |
| `lib/core/router/deep_linking/my_app_links.dart` | Ignorer silencieusement les liens entrants en P2. | Flux `myAppLinks` vide |
| `lib/features/shortcut/shortcut_wrapper.dart` | Rendre les raccourcis presse-papiers et l'ajout de profil inaccessibles hors mode expert. | Raccourcis et `PasteIntent` conditionnels |
| `android/app/src/main/AndroidManifest.xml` | Branding Zéphyr et suppression des intent-filters d'import/deep-link ; activité de fichier non exportée et auto-deep-link Flutter désactivé. | label, filtre VIEW et OpenFileActivity |
| `android/app/src/main/kotlin/com/hiddify/hiddify/bg/ServiceNotification.kt` | Afficher Zéphyr comme titre permanent de la notification VPN et son icône dédiée. | Titre, corps et icône |
| `android/app/src/main/res/drawable/ic_zephyr_notification.xml` | Fournir l'icône monochrome Zéphyr de la notification Android. | Ressource vectorielle ajoutée |
| `android/app/src/main/res/values/strings.xml` | Fournir le nom d'application Zéphyr réutilisé par Android et la notification. | `zephyr_app_name` |
| `lib/zephyr/core/zephyr_router.dart` | Laisser les routes secondaires Zéphyr actives accessibles après activation et rediriger les autres états. | `ZephyrRedirect.redirect()` |
| `lib/zephyr/features/activation/activation_page.dart` | Réserver l'activation simulée au mode debug. | Bouton conditionnel `kDebugMode` |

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

## Vérifications

- Session initialisée en mémoire à `unknown`, puis `signedOut` dans `lib/bootstrap.dart` avant `runApp` ; aucune persistance avant P7.
- Les imports profonds n'ont pas de filtres Android, le flux `myAppLinks` est vide et le wrapper presse-papiers/QR est inactif hors mode expert.
- Tests P2 : transitions de session mémoire et inventaire des routes Zéphyr dans `test/zephyr/`.
- `flutter test test/zephyr` : réussi, 3 tests.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` : code 0, 0 erreur, 0 avertissement et 84 infos non bloquantes sur le dépôt.
- `dart format` : 6 fichiers Dart modifiés examinés, aucun changement de format requis ; `git diff --check` réussi.
- Manifeste Android et ressource vectorielle : XML vérifié.
- Test ADB réel non exécuté : aucun Android SDK ni appareil ADB disponible. Le manifeste n’expose pas de filtre `VIEW`, `OpenFileActivity` est non exportée et l’auto-deep-link Flutter est désactivé.

## Traductions

Les textes des gabarits sont dans `assets/translations/fr.i18n.json` et `assets/translations/en.i18n.json`, puis régénérés par `dart run slang`.
