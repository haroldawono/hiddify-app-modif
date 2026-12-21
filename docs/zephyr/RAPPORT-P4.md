# Rapport de fin de phase P4 — Écran /home (connexion simulée)

**Branche de travail :** `feature/p4-accueil`
**Branche d’intégration :** `dev`
**Commit P4 :** `ffa8a4b5` (`feat(home): écran /home P4 …`)
**Fusion non fast-forward :** merge commit sur `dev` (`git merge --no-ff feature/p4-accueil`)
**Tag créé :** `zephyr-p4-ok`, pointant sur le merge commit de `dev`.

## Fichiers créés

- `lib/zephyr/core/connection_controller.dart` — interface `ConnectionController` (5 états, `connect`/`disconnect`, compteur de coupures, usage simulé).
- `lib/zephyr/core/format.dart` — `formatBytes`, `formatRemaining`, `formatExpiry` (en français).
- `lib/zephyr/data/connection_controller_providers.dart` — providers Riverpod des flux de connexion, usages et coupures.
- `lib/zephyr/data/mock_connection_controller.dart` — `MockConnectionController` : connect 1,5 s / disconnect 0,6 s / +1 Mo toutes les 10 s connecté / compteur de coupures involontaires remis à 0 sur Connect.
- `lib/zephyr/features/home/widgets/home_bottom_bar.dart` — barre bas fixe : compteur de coupures + icône info.
- `lib/zephyr/features/home/widgets/home_donnees_card.dart` — carte Données : anneau, restant, total.
- `lib/zephyr/features/home/widgets/home_formule_card.dart` — carte Formule : nom du forfait, réseau, statut.
- `lib/zephyr/features/home/widgets/home_reseau_card.dart` — carte Réseau : nom et sous-titre stable.
- `lib/zephyr/features/home/widgets/home_temps_restant_card.dart` — carte Temps restant : reste + date d’expiration.
- `lib/zephyr/features/home/widgets/z_connection_button.dart` — bouton circulaire 220 dp (176 dp étroit), 5 états (disconnected/connecting/connected/disconnecting/error), logo au centre, durée de connexion, haptique au tap.
- `lib/zephyr/features/home/widgets/z_ring_progress.dart` — anneau de progression pour la carte Données.
- `lib/zephyr/features/home/widgets/z_status_chip.dart` — puce Tunnel actif / inactif.
- `test/zephyr/core/format_test.dart` — 8 tests (formatBytes, formatRemaining, formatExpiry fr).
- `test/zephyr/data/mock_connection_controller_test.dart` — 8 tests (états, compteur, usage, coupure non-utilisateur).
- `test/zephyr/features/home/home_connection_button_test.dart` — 6 tests (un par état + tap appelle onPressed).
- `test/zephyr/features/home/home_page_test.dart` — 1 test (plan ACTV-TEST-0001 : Pack 30 jours, MTN, 7,7 Go, texte bouton, compteur 0).
- `docs/zephyr/RAPPORT-P4.md`.

## Fichiers modifiés

- `assets/translations/en.i18n.json` et `assets/translations/fr.i18n.json` — clés `pages.home.*` (title, connected, tapToConnect, tunnelActive/Inactive, connecting, disconnecting, données, info coupures, debug).
- `lib/bootstrap.dart` — `initializeDateFormatting('fr')` après l’initialisation de la session Zéphyr (nécessaire à `formatExpiry` en production).
- `lib/zephyr/features/home/home_page.dart` — page /home : SafeArea défilante, bouton 5 états, ZStatusChip, 4 cartes ZGlassCard 2x2 (≥360 dp), barre bas coupures, reprise au `resumed` + `Timer.periodic(30s)` annulé à la dispose, pull-to-refresh, menu debug (long-press logo, `kDebugMode`), traductions.
- `lib/gen/translations.g.dart` — régénéré par `dart run slang` (fichier généré, ignoré par Git selon `.gitignore`, non commité).
- `test/zephyr/features/home/home_page_test.dart` — réécrit pour la nouvelle page P4 (locale anglais synchrone, 3 pompes pour résoudre les providers async).
- `test/zephyr/features/home/home_connection_button_test.dart` — `pump()` + `pump(const Duration(milliseconds: 2500))` pour l’animation one-shot flutter_animate ; `findsAtLeast(1)` sur la durée ; `textContaining` pour l’erreur ; test tap ajouté.
- `test/zephyr/core/format_test.dart` — `date_symbol_data_local.dart` + `initializeDateFormatting('fr')` (intl 0.20.3).

**Fichiers Hiddify historiques modifiés :** aucun.

## Vérifications et commandes

- `flutter pub get` : réussi.
- `dart run slang` : génération des traductions terminée.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` : code de sortie 0, **zéro erreur** (seules des informations/warnings préexistantes non bloquantes, ~152).
- `flutter test test/zephyr/core/format_test.dart test/zephyr/data/mock_connection_controller_test.dart test/zephyr/features/home/home_page_test.dart test/zephyr/features/home/home_connection_button_test.dart` : **23 tests, tous verts**.
- `flutter test test/zephyr` : non exécuté en totalité (ciblé sur les 4 fichiers P4).
- `git checkout -B feature/p4-accueil` depuis `dev`, `git add -A`, commit `ffa8a4b5` ; `git checkout dev` ; `git merge --no-ff feature/p4-accueil` réussi ; `git tag -a zephyr-p4-ok` créé.
- Validation sur appareil : non exécutée (pas de téléphone ADB / SDK Android dans cet environnement).

## Critères de la phase

- **OK — Formatters :** `formatBytes` (<1 Go en Mo sans décimale, ≥1 Go une décimale virgule), `formatRemaining` (Illimité / Expiré / « X j Y h » / HH:MM:SS), `formatExpiry` (« Expire le dd MMM yyyy » fr via intl).
- **OK — MockConnectionController :** connect 1,5 s puis connected ; disconnect 0,6 s puis disconnected ; +1 Mo toutes les 10 s connecté ; compteur de coupures involontaires (connected→disconnected sans disconnect utilisateur), remis à 0 sur Connect, non incrémenté sur disconnect utilisateur, rien quand non connecté.
- **OK — Layout /home :** SafeArea défilante ; bouton 220 dp / 176 dp étroit, 5 états ; ZStatusChip ; 4 cartes ZGlassCard en grille 2x2 (≥360 dp) ou colonne étroite ; barre bas avec compteur de coupures.
- **OK — Données :** reprise au `resumed` + `Timer.periodic(30s)` (visible uniquement, annulé à la dispose) ; pull-to-refresh (`RefreshIndicator`).
- **OK — Menu debug :** long-press sur le logo, uniquement `kDebugMode`, 4 tuiles (coupure involontaire, quota épuisé, expiration, changer de clé).
- **OK — Traductions :** clés `pages.home.*` en FR et EN, régénération slang.
- **OK — Tests :** formatters (8), compteur/états mock (8), widget bouton par état (6), page home (1) = 23 tests verts.
- **OK — Git :** commit sur `feature/p4-accueil`, fusion `--no-ff` dans `dev`, tag `zephyr-p4-ok` créé.
- **NON OK — Validation sur appareil :** pas de téléphone accessible via ADB dans cet environnement.

## Étapes de test sur le téléphone

1. Installer l’APK de debug sur un appareil Android et lancer l’application.
2. Vérifier l’arrivée sur `/home` après activation (clé `ACTV-TEST-0001`).
3. Vérifier le bouton 5 états : « Touche pour te connecter » (disconnected), « Connexion en cours » (connecting), « Connecté » + durée (connected), « Déconnexion en cours » (disconnecting), « Échec de la connexion. Touche pour réessayer. » (error).
4. Taper sur le bouton déconnecté → passer en connecting puis connected ; mesurer ~1,5 s.
5. Taper sur le bouton connecté → passer en disconnecting puis disconnected ; mesurer ~0,6 s.
6. Vérifier le compteur « Coupures involontaires : 0 » et son incrémentation uniquement en cas de coupure non-utilisateur.
7. Vérifier les 4 cartes (Formule, Réseau, Données, Temps restant) en grille 2x2 sur grand écran, en colonne sur étroit (<360 dp).
8. Tirer pour rafraîchir (pull-to-refresh) et laisser l’écran ouvert 30 s pour vérifier le rafraîchissement automatique sans erreur.
9. Long-press sur le logo (mode debug uniquement) pour ouvrir le menu des 4 tuiles de simulation.
