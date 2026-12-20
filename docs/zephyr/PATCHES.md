# PATCHES.md — modifications Zéphyr (phase P2)

Ce fichier recense chaque modification apportée aux fichiers de Hiddify pour intégrer Zéphyr.
Règle : aucune chaîne en dur, aucun écran Hiddify atteignable quand `ZephyrFlags.expertMode` est false.

| Fichier | Raison | Zone modifiée |
|---|---|---|
| `lib/main.dart` | Point d'entrée : commentaire Zéphyr, le routeur et le splash Zéphyr prennent le relais. | Commentaires + import `ZephyrFlags` |
| `lib/main_prod.dart` | Idem pour le canal prod. | Commentaires + import `ZephyrFlags` |
| `lib/bootstrap.dart` | Initialisation de la session Zéphyr : démarre à `signedOut` au démarrage (persistance en P7). | `_init("zephyr session", ...)` avant `runApp` |
| `lib/core/router/go_router/routing_config_notifier.dart` | Quand `expertMode` est false, seules les routes Zéphyr sont actives ; les routes Hiddify restent enregistrées uniquement en expertMode. | `RoutingConfigNotifier.build()` → `_zephyrRoutingConfig()` |
| `lib/core/router/go_router/go_router_notifier.dart` | `initialLocation: '/splash'` (déjà présent, confirmé). | Aucune modification de code (déjà en place) |
| `lib/features/app/widget/app.dart` | Thème Zéphyr (`ZephyrTheme`), titre « Zéphyr », suppression de la logique Hiddify résiduelle. | `build()` : `ZephyrTheme`, `title: 'Zéphyr'` |
| `android/app/src/main/AndroidManifest.xml` | Branding : `android:label="Zéphyr"` ; commentaire liants profonds désactivés ; icône de notification déjà présente. | `android:label`, commentaire liens profonds |
| `android/app/src/main/kotlin/com/hiddify/hiddify/bg/ServiceNotification.kt` | Notification service VPN : titre par défaut « Zéphyr » au lieu de « Hiddify ». | `render()` : `profile.ifBlank { "Zéphyr" }` |
| `assets/translations/en.i18n.json` | Traduction Zéphyr : `appTitle`, pages `home`, `blocked`, `activation`. | Clés `common.appTitle`, `pages.*` |
| `assets/translations/fr.i18n.json` | Idem en français. | Clés `common.appTitle`, `pages.*` |
| `lib/gen/translations_en.g.dart` | Ajout des classes `pages.blocked` et `pages.activation` (généré slang, édité à la main en attendant `dart run slang`). | Classes `Translations\$pages\$en` + nouvelles sous-classes |
| `lib/gen/translations_fr.g.dart` | Idem en français. | Classe `Translations\$pages\$fr` + nouvelles sous-classes |

Fichiers créés (tout le code nouveau est dans `lib/zephyr/`) :
- `lib/zephyr/core/zephyr_theme.dart` — couleurs, dégradés, thème, extension `ZephyrTranslationsX.requireTextTheme`
- `lib/zephyr/core/zephyr_router.dart` — routes Zéphyr + `ZephyrRedirect`
- `lib/zephyr/core/zephyr_flags.dart` — `ZephyrFlags.expertMode` (false par défaut)
- `lib/zephyr/domain/zephyr_session.dart` — `ZephyrSessionStatus`, `ZephyrBlockReason`, `ZephyrSession`
- `lib/zephyr/data/zephyr_session_repository.dart` — repository + providers de session
- `lib/zephyr/widgets/z_logo_mark.dart` — logo animé (fondu + zoom 600 ms)
- `lib/zephyr/features/splash/splash_page.dart` — splash puis redirection selon session
- `lib/zephyr/features/activation/activation_page.dart` — gabarit activation (debug)
- `lib/zephyr/features/home/home_page.dart` — gabarit home + retour quitte l'app
- `lib/zephyr/features/blocked/blocked_page.dart` — gabarit bloqué
- `lib/zephyr/features/settings/settings_page.dart` — gabarit paramètres
- `lib/zephyr/features/about/about_page.dart` — gabarit à propos (« créé par Spectre »)
- `lib/zephyr/features/gallery/zephyr_gallery_page.dart` — galerie de debug
