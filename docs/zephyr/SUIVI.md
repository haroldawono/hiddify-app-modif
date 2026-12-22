# SUIVI ZÉPHYR — État réel de chaque fonction

Établi le 22/12/2026 après lecture complète du code. États : **fait**, **simulé**, **cassé**, **absent**.

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Branche `feature/zephyr-business-app` | fait | git | Branche correcte, 1 dossier non suivi `android/.kotlin/` |
| Démarrage < 3 s | partiel | lib/bootstrap.dart | runApp avant les opérations lentes, mais hiddify-core attend 2200ms, translations/DB/profils en série. Aucune mesure réelle faite. |
| Aucun appel réseau avant premier écran | fait | lib/bootstrap.dart | Restauration session cache bornée 800ms, rafraîchissement serveur après premier frame (`unawaited`) |
| Écran de démarrage logo rotation | corrigé | lib/zephyr/features/splash/splash_page.dart, lib/zephyr/widgets/z_logo_mark.dart | Logo tourne au démarrage (isSpinning=true), nom en fondu fluide (AnimatedOpacity 400ms). Logo fixe sur l'accueil (isSpinning:false) |
| Activation clé (fenêtre) | fait | lib/zephyr/features/activation/activation_page.dart | Page existe, format clé OK, collage OK |
| Activation clé (messages erreurs) | partiel | activation_page.dart | Messages invalidKey, expiredKey, alreadyBound, suspended, quotaExhausted, network, server. Manquent : "trop d'essais" (rate limiting absent) |
| Activation : bouton tourne sans résultat | simulé | activation_page.dart | Avec mock, succès simulé 1,5s. Avec live : `liveConnectionControllerProvider` lance `UnimplementedError` |
| Connexion VPN réelle | **absent** | lib/zephyr/data/connection_controller_providers.dart | `liveConnectionControllerProvider` = `UnimplementedError('A live ConnectionController is not configured yet.')` — à implémenter (lot 1) |
| Code appareil ZP-XXXXXX | partiel | lib/zephyr/data/device_activation_service.dart | Généré **localement** (aléatoire), pas attribué par le serveur. Format OK. |
| Code appareil : pas d'accès seul | fait | device_activation_service.dart | Commentaire : code confirme l'association, n'authentifie pas |
| Sessions après redémarrage | partiel | lib/bootstrap.dart, zephyr_session_repository.dart | Cache restauré, validation serveur après premier frame. État réel à vérifier |
| flutter_secure_storage ^11.2.0 | fait | pubspec.yaml | Déjà en ^11.2.0, conflit win32 géré par override |
| No MaterialLocalizations | fait | lib/features/app/widget/app.dart | Délegués retirés (décision antérieure) |
| Accueil direct (pas écran clé au lancement) | fait | lib/zephyr/core/zephyr_router.dart | Splash → home si session active, sinon /welcome |
| Bouton connexion taille 148dp | fait | lib/zephyr/features/home/live_home_page.dart | Taille calculée `min(220, width*0.62)` — à vérifier contre 148dp spec |
| États bouton (repos/connexion/connecté/échec) | fait | z_connection_button.dart | 5 états impliqués, connecté affiche durée |
| Réaction au toucher < 0.1 s | **corrigé** | lib/features/connection/notifier/connection_notifier.dart | `state = Connecting()` défini immédiatement avant d'attendre le profil |
| Connexion « Connecté » < 3 s | à mesurer | — | Dépend du core et de la config (pas de téléphone connecté pour mesurer) |
| Timeout 10 s + « Réessayer » | **corrigé** | connection_notifier.dart | `_startConnectTimeout()` avec Timer 10s, message « Le service ne répond pas » |
| Annulation au toucher pendant connexion | fait | connection_notifier.dart | `toggleConnection()` gère déjà `Connecting()` → `_disconnect()` |
| Démarrage application < 3 s | partiel | lib/bootstrap.dart | Opérations lentes déjà après `runApp()`. hiddify-core lancé avec `unawaited` (timeout 2200ms) |
| Cartes Quota/Temps/Réseau/Appareils | fait | live_home_page.dart + widgets | 4 cartes présentes sur l'accueil |
| Vitesse réception/envoi | fait | live_home_page.dart | Stats affichées si connecté |
| Barre du bas Accueil/Journal/Profils | partiel | home_bottom_bar.dart | Existe, mais écran "Profils" absent (liste de forfaits) |
| Écran Profils (liste de forfaits) | **absent** | — | Aucun écran de liste de forfaits dans le router |
| Journal de connexion | fait partiel | lib/zephyr/features/home/connection_journal_page.dart | Existe, contenu à vérifier contre spec |
| Menu (Acheter/Compte/Appareils/Partage/Support/Paramètres) | partiel | account_page, settings_page, sharing_page, support_page | Existent, mais fonctions non toutes câblées |
| Espace revendeur | fait partiel | lib/zephyr/features/business/business_portal_page.dart | Page existe, fonctions à vérifier |
| Administration | **absent** | — | Aucune page admin dans zephyr_router.dart |
| Achats et preuves (capture MoMo) | **absent** | — | Aucune page d'achat/preuve |
| Notifications | **absent** | — | Aucune page de notifications |
| Appareils (Mes appareils) | **absent** | — | Aucune page de gestion d'appareils |
| Clonage (code CL-XXXX-XXXX) | simulé | lib/zephyr/data/mock_account_service.dart | Uniquement en mock, pas relié à l'API |
| Partage de connexion | partiel | lib/zephyr/features/sharing/sharing_page.dart | Page existe, faisabilité hiddify-core non vérifiée |
| Style « Flamme » | **absent** | — | Pas de disque dégradé, pas de textes CONNECTER/ARRÊTER |
| Texte en dur (pas de slang) | à vérifier | plusieurs widgets | Plusieurs `Text(...)` littéraux dans live_home_page, activation_page, welcome_page |
| Couleurs thème spec (#0B1020, etc.) | **absent** | lib/zephyr/core/zephyr_theme.dart | ZColors utilise d'autres valeurs (bg0 #050A18, accent #3E8BFF) |
| Parrainage | retiré | mock_account_service.dart | Code présent mais non exposé (décision antérieure) |
| Sous-revendeur | absent | — | Aucune référence |
| flutter analyze | fait | — | 11 issues info-level, 0 erreurs, 0 warnings (état antérieur à revalider) |
| API Zéphyr routes | fait | serveur/zephyr_api.py | Routes v1 implémentées (activate, refresh, usage, select, plans, admin, reseller) |
| API : contrôle rôle/propriétaire | fait | zephyr_api.py | `_account_from_token` vérifie le rôle, les plans filtrés par owner_account |
| API : idempotence / verrouillage | fait | zephyr_api.py | `LOCK` (RLock), `BEGIN IMMEDIATE` sur création |
| API : détection modification X-NET | absent | zephyr_api.py | Aucune détection automatique (polling 1 min) des changements X-NET |
| Tests API | fait | serveur/test_zephyr_api.py | Tests unitaires avec FakeXnet, passent en local |
| Migration base (conservation données) | fait | zephyr_api.py `migrate()` | Ajouts non destructifs, pas de remise à zéro |
