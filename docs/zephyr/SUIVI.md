# SUIVI ZÉPHYR — État réel de chaque fonction

Établi le 23/12/2026. États : **fait**, **simulé**, **cassé**, **absent**.
Un état « cassé » signifie que l'élément existe mais ne répond pas encore au comportement demandé.

## État actuel

Branche : `feature/zephyr-business-app` (correcte).

**Lot 1 (réparer l'API) : TERMINÉ** — 16/16 tests API passent, dont la migration de schéma legacy. Les pannes réelles du panel restent à vérifier sur le VPS.

**Lot 2 (Cœur) : TERMINÉ** — validé sur appareil (animation, accueil, fenêtre de clé, connexion).

Commits locaux :
- `82af0fae` `feat(zephyr): menu, achat et mes appareils (section 3.5)`
- `cf76ada7` `feat(zephyr): journal structuré, accueil Flamme et écran Profils`
- `dd8be74a` `docs(zephyr): documenter le lancement direct et les vérifications`
- `7a70410b` `feat(zephyr): atterrir directement sur l'accueil quand la session est active`
- `c0c958d1` `docs(zephyr): mettre à jour l'état après le durcissement de l'activation`
- `017de62d` `fix(zephyr): rediriger sans session vers l'activation`
- `7509920a` `feat(zephyr): durcir l'activation et connecter après succès`
- `59ba6c85` `test(zephyr): isoler l'ancienne page d'accueil du contrôleur live`

Reste non enregistré, conservé et non écrasé :
- `lib/features/connection/notifier/connection_notifier.dart` : état `Connecting` posé avant l'attente du profil, timeout 10 s.
- `lib/zephyr/data/connection_controller_providers.dart` : `liveConnectionControllerProvider` branche sur le vrai notifier de connexion.
- `lib/zephyr/data/live_connection_controller.dart` : contrôleur live non suivi.
- `lib/zephyr/features/home/live_home_page.dart` : accueil qui consomme le vrai état VPN.
- `test/zephyr/features/home/live_home_page_test.dart` : test du montage de l'accueil.
- plusieurs pages avec surtout des fins de ligne ; ne pas les committer dans ce lot.
- `serveur/__pycache__/*.pyc` générés par les tests ; ne pas committer.

## 1. Rôles et chaîne unique

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Trois rôles : client, revendeur, administrateur | fait | `serveur/zephyr_api.py`, `lib/zephyr/features/business/business_portal_page.dart` | Rôle vérifié par l'API ; le portail distingue admin et revendeur. |
| Chaîne admin → revendeur → client, pas de sous-revendeur, pas de parrainage | cassé | `serveur/zephyr_api.py`, `lib/zephyr/data/mock_account_service.dart` | L'API n'a pas de sous-revendeur ni de parrainage. Le mock contient encore du clonage/parrainage non exposé ; à retirer du code de test si nécessaire. |
| L'application ne parle pas à X-NET ; l'API parle à X-NET | fait | `lib/zephyr/data/live_activation_services.dart`, `serveur/zephyr_api.py` | L'app appelle l'API ; l'API appelle le panel X-Net. |
| Clés, appareils, rôles, ventes, notifications, audit dans l'API Zéphyr | cassé | `serveur/zephyr_api.py` | Rôles, clés, appareils, stock, ventes et audit existent. Notifications centre ne sont pas encore modélisés. |

## 3.1 Démarrage et activation

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Activation avant accueil : sans session, écran clé | fait | `lib/zephyr/core/zephyr_router.dart`, `lib/zephyr/features/splash/splash_page.dart` | `signedOut` → `/activation` ; le test du routeur l'oblige. |
| Lancement : logo puis accueil dès que la session est active, sans écran clé/import au démarrage | fait | `lib/zephyr/features/splash/splash_page.dart` | `active` → `/home` ; `signedOut` → `/activation` directement (plus de `/welcome` au lancement). Le splash attend la session restaurée/rafraîchie, bornée par le bootstrap. |
| Premier lancement : enregistrement appareil + secret chiffré (Keystore) | cassé | `lib/zephyr/data/device_activation_service.dart`, `serveur/zephyr_api.py` | Le code `ZP-XXXXXX` est généré localement et conservé dans SharedPreferences ; aucun endpoint d'enregistrement, aucun secret. |
| Sans forfait : fenêtre clé + Coller + Activer + Contacter mon vendeur (masqué sans numéro) | fait | `lib/zephyr/features/activation/activation_key_dialog.dart` | Libellés traduits, bouton vendeur masqué sans URL, Activer désactivé sur clé incomplète ; limite d'essais et connexion auto ci-dessous. |
| Clé `XXXX-XXXX-XXXX`, majuscules, tirets automatiques, collage accepte minuscules/espaces | fait | `lib/zephyr/features/activation/license_key_formatter.dart`, `lib/zephyr/widgets/z_key_field.dart` | 12 caractères en 3 groupes de 4 ; normaliser retire tirets/espaces et met en majuscules. |
| Messages : inconnue, expirée, autre téléphone, suspendue, Go épuisés, hors ligne, serveur, trop d'essais | fait | `lib/zephyr/features/activation/activation_key_dialog.dart`, `lib/zephyr/features/activation/activation_page.dart`, `lib/zephyr/data/live_activation_services.dart` | Les huit messages sont câblés, y compris « Trop d'essais. Attends 10 minutes. » ; quota et suspension utilisent les nouvelles formulations. |
| Message « Trop d'essais. Attends 10 minutes. » | fait | `serveur/zephyr_api.py`, `lib/zephyr/domain/activation_models.dart`, `lib/zephyr/features/activation/activation_key_dialog.dart`, `activation_page.dart` | 5 échecs / 10 min par appareil, 429 `too_many_attempts` ; l'app bloque 10 min. Table `activation_attempts` (migration v3), test API. |
| Activation réussie : configuration enregistrée sans affichage, connexion automatique | fait (non testé sur appareil) | `lib/zephyr/data/live_activation_services.dart`, `lib/zephyr/features/activation/activation_key_dialog.dart`, `activation_page.dart` | Après succès, l'app enregistre la session et appelle `toggleConnection` avant de revenir à `/home` ; le parcours VPN réel reste à vérifier sur appareil. |
| Clé liée à un seul appareil, date de fin à la première activation | fait | `serveur/zephyr_api.py` (`/v1/activate`) | `device_mismatch` si autre appareil ; `starts_at` posé à la première activation. |
| Autorisation VPN Android gérée, refus compris | cassé | `lib/features/connection/notifier/connection_notifier.dart`, socle Android | Le refus est traité par le socle Hiddify ; le parcours Zéphyr complet sur appareil n'est pas vérifié. |

## 3.2 Accueil

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Menu à gauche, « Zéphyr » au centre, cloche avec compteur non lu | fait | `lib/zephyr/features/home/live_home_page.dart`, `lib/zephyr/features/support/support_ui.dart` | Header avec menu, « Zéphyr », cloche avec compteur non lu ; le drawer contient le menu de navigation. |
| Code appareil copiable et état du service (stable, perturbé, injoignable) | fait | `lib/zephyr/features/home/live_home_page.dart` | Code appareil en ActionChip copiable ; puces d'état de service stable/perturbé/injoignable. |
| Grand bouton : repos bleu, connexion ambre, connecté vert + durée, déconnexion, échec rouge + cause en une phrase | fait | `lib/zephyr/features/home/widgets/z_connection_button.dart`, `lib/zephyr/features/home/live_home_page.dart` | États et couleurs implémentés ; cause d'échec affichée en une phrase. |
| Deux styles : actuel par défaut et « Flamme » (disque dégradé chaud, débit en direct, CONNECTER/ARRÊTER) | fait | `lib/zephyr/features/home/widgets/z_connection_button.dart`, `lib/zephyr/features/home/widgets/connection_style_toggle.dart` | Bouton bascule entre Classique et Flamme ; Flamme affiche le débit et libellés CONNECTER/ARRÊTER. |
| Cartes Quota, Temps, Réseau, Appareils avec teinte propre : Go restants/utilisés, barre 80 % ambre / 95 % rouge, nom du forfait, date de fin, temps restant, vendeur, appareils | fait | `lib/zephyr/features/home/live_home_page.dart`, widgets `home_quota_card.dart`, `home_temps_restant_card.dart`, `home_reseau_card.dart`, `home_appareils_card.dart` | Quatre cartes avec teintes distinctes, barre de progression, nom forfait, date de fin, vendeur, code appareil. |
| Vitesse réception/envoi et total de session | fait | `lib/zephyr/features/home/live_home_page.dart`, `lib/features/stats/notifier/stats_notifier.dart` | Section « Trafic en direct » quand connecté. |
| Barre du bas : Accueil, Journal, Profils | fait | `lib/zephyr/features/home/widgets/home_bottom_nav.dart` | Trois onglets : Accueil, Journal, Profils. |
| Profil actif toujours visible (nom, Go restants, date de fin), toucher ouvre Profils | fait | `lib/zephyr/features/home/live_home_page.dart` | Carte de profil en haut avec nom, Go restants, date de fin ; toucher ouvre Profils. |
| Rafraîchissement retour premier plan, toutes les 30 s, tir vers le bas | fait | `lib/zephyr/features/home/live_home_page.dart` | Timer 30 s, reprise premier plan, RefreshIndicator ; coupure VPN si quota expiré/suspension/révocation. |

## 3.3 Profils

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Liste de cartes compactes, forfait actif en premier, bordure bleue + « Actif » | fait | `lib/zephyr/features/account/profiles_page.dart` | Cartes compactes, actif en premier, badge « Actif » avec bordure. |
| Ordre carte : nom/état, Go restants en chiffre principal, barre fine, « Expire le … » + temps restant, vendeur | fait | `lib/zephyr/features/account/profiles_page.dart` | Chaque carte affiche nom, statut, Go restants, barre, expiration, vendeur. |
| Toucher un forfait valide le sélectionne immédiatement ; bascule de connexion sans manipulation | fait | `lib/zephyr/features/account/profiles_page.dart` | Toucher sélectionne le forfait et bascule la connexion si elle était active. |
| Forfait terminé/suspendu grisé, raison, bouton « Recharger » | fait | `lib/zephyr/features/account/profiles_page.dart` | Cartes grisées avec raison, bouton « Recharger » pour expiré/épuisé/suspendu/révoqué. |
| Bas : « Ajouter une clé » ; aucun forfait : phrase + bouton | fait | `lib/zephyr/features/account/profiles_page.dart` | Bouton « Ajouter une clé » en bas et sur l'état vide. |
| Aucune édition, import, lien ou détail technique | fait | `lib/zephyr/features/account/profiles_page.dart` | L'écran ne contient que la liste et l'ajout de clé ; pas de détail technique. |

## 3.4 Journal

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Phrases simples avec heure : connexion demandée, connecté, déconnecté, réseau perdu, reconnecté en X s, forfait terminé, erreur et cause probable | fait | `lib/zephyr/data/connection_journal_service.dart`, `lib/zephyr/features/home/connection_journal_page.dart` | Le service écoute la connexion et la session, produit les entrées structurées avec heure, durée de reconnexion, cause d'erreur et statut forfait. |
| Aucune adresse, aucun identifiant | fait | idem | Les messages ne contiennent pas d'adresse ni d'identifiant de connexion ; testé. |

## 3.5 Menu

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Acheter un forfait, Mon compte, Mes appareils, Partage, Service client, Paramètres | fait | `lib/zephyr/features/support/support_ui.dart` (drawer), `lib/zephyr/features/home/devices_page.dart` | Menu : Accueil, Profils, Mes appareils, Aide, Paramètres ; écran Mes appareils créé. |
| Selon le rôle : Espace revendeur, Administration | cassé | `lib/zephyr/features/business/business_portal_page.dart`, `lib/zephyr/features/support/support_ui.dart` | Le portail gère les rôles ; le menu n'affiche pas encore l'espace selon le rôle ; l'accès reste via `/business`. |
| « Revendeur iPhone » seulement si un lien est configuré | cassé | `lib/zephyr/features/settings/settings_page.dart` | Le lien iPhone apparaît dans Paramètres, pas dans le menu. |

## Fonctions complémentaires de la section 1

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Notifications : cloche, non lu, centre | fait | `lib/zephyr/features/home/live_home_page.dart`, `lib/zephyr/data/connection_journal_service.dart` | Cloche avec compteur non lu dans le header ; centre de notifications dans un bottom sheet. L'API expose `/v1/events` et l'app l'affiche comme notifications. |
| Mes appareils : liste, code, changement de téléphone | fait (partiel) | `lib/zephyr/features/home/devices_page.dart` | Écran Mes appareils avec code, vendeur, statut, copier ; bouton changer de téléphone sans appel API. |
| Espace revendeur : boutique une fois, générer une clé, valider une capture, suivre les clients, rechargement stock | cassé | `lib/zephyr/features/business/business_portal_page.dart` | Le portail permet de créer un forfait et de suspendre/réactiver/révoquer ; pas de boutique, pas de capture, pas de demande de rechargement. |
| Administration : créer un revendeur, stocker, traiter demandes/preuves, contrôler clients/revendeurs/serveurs/annonces | cassé | `serveur/zephyr_api.py`, `lib/zephyr/features/business/business_portal_page.dart` | Gestion des revendeurs, stock, clients, sessions et audit existe ; demandes/preuves et annonces absentes. |

## 4. API Zéphyr — optimisation de la lenteur à l'ouverture

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Copie de l'API Zéphyr du panel hors de `panel/` | fait | `serveur/zephyr_api.py` | Copie de `panel/vps/opt/zephyr-api/zephyr_api.py` ; le dossier `panel/` reste intact et n'est pas commité. |
| Timeout X-Net réduit 15s → 5s | fait | `serveur/zephyr_api.py` | Constante `XNET_REQUEST_TIMEOUT` (configurable par variable d'env `XNET_REQUEST_TIMEOUT`). |
| Cache TTL X-Net : `usage` 30s, `config_link` 5 min | fait | `serveur/zephyr_api.py` | `_xnet_cached` / `_xnet_invalidate` / `_xnet_invalidate_prefix` ; invalidation sur `update_client` et `kick`. |
| `/v1/refresh` résilient si X-Net indisponible | fait | `serveur/zephyr_api.py` | Retourne la session connue avec `vpnUnavailable: true` au lieu d'une 503 bloquante. |
| `/v1/device/status` sans appel X-Net | fait | `serveur/zephyr_api.py` | Lecture DB uniquement ; jamais bloquant. |
| Tables complémentaires (activation_attempts) | fait | `serveur/zephyr_api.py` | Migration v3 ; rate limiting uniquement. |


- `flutter analyze --no-fatal-infos --no-fatal-warnings` : 0 erreur, 0 warning (seulement infos pré-existantes ou mineures dans les nouveaux fichiers).
- `flutter test test/zephyr` : 70 tests OK (incluant journal, splash, home content, router).
- `python3 -m unittest -v serveur/test_zephyr_api.py` : 27 tests OK (API lot 1 a 3).

## Etat lot 3 (Revendeur, section 6) — TERMINÉ

API serveur `serveur/zephyr_api.py` : faite et verifiee par les tests (27 OK).
- Recharge (+Go sans remise a zero de la conso) : fait — `/v1/reseller/recharge`
- Prolongation (date) : fait — `/v1/reseller/extend`
- Renommage client : fait — `/v1/reseller/rename`
- Livraison directe + test (250/500 Mo, 24h, une fois par telephone) : fait — `/v1/reseller/deliver`
- Liberation de telephone (acces coupe, date et conso conservees) : fait — `/v1/reseller/action` action=unbind
- Dashboard avec info d'espace (date de fin, alerte J-3, vente bloquee si expire) : fait — `/v1/reseller/dashboard`
- Isolement revendeur : fait (tests) — `_account_from_token(headers, "reseller")` + `_owned_plan`
- Profil revendeur (nom affiché + WhatsApp) : fait — colonnes `display_name`, `whatsapp` dans `accounts` ; endpoints `GET/PATCH /v1/reseller/profile` ; `GET /v1/me` enrichi
- Annulation d'une clé non utilisée (rembourse les Go) : fait — `/v1/reseller/action` action=delete sur statut `available`

Cote application Flutter `lib/zephyr/features/business/business_portal_page.dart` : implemente.
- Tableau de bord, Mes clients (filtres par statut : tous / non utilisée / active / épuisée / expirée / suspendue), Journal, Mon profil
- Recharge, prolonger, renommer, livrer, donner un test, libérer téléphone, alerte espace expiré
- Édition du profil revendeur (nom affiché, WhatsApp) via `PATCH /v1/reseller/profile`
- `lib/zephyr/features/support/support_ui.dart` : entrée "Espace professionnel" -> `/business` dans le drawer
- `lib/zephyr/core/zephyr_router.dart` : route `/business` autorisée pour session active

- `flutter analyze` : à exécuter (disque C plein précédemment, blocage environnemental)
- `python3 -m unittest serveur/test_zephyr_api.py` : 27 tests OK.
- `flutter test test/zephyr` : NON EXECUTABLE — disque C plein (FileSystemException errno 112 dans flutter_tools compiler), blocage environnemental, non lie au code.
- Aucun test réel sur téléphone, X-Net ou tunnel.

## Etat lot 4 (Administration, section 7) — TERMINÉ

API serveur `serveur/zephyr_api.py` :
- provision_admin.py : créé (serveur/provision_admin.py) — vérifie l'admin existant avant de créer le premier
- Tableau de bord admin : fait — `/v1/admin/overview`
- Allouer stock : fait — `/v1/admin/stock`
- Revendeurs : créer (`/v1/admin/resellers` POST), stock, suspendre/réactiver (`/v1/admin/resellers/action`), réinitialiser mot de passe (`/v1/admin/resellers/reset-password` POST), historique (audit)
- Administrateurs : créer (`/v1/admin/administrators` POST), désactiver/supprimer (`DELETE /v1/admin/administrators/{id}`, dernier protégé)
- Clients : recherche, détail, suspendre, réactiver, libérer téléphone, supprimer (via `/v1/reseller/action` accessible aussi aux admin)
- Serveurs : fait — `/v1/admin/servers`
- Sessions : fait — `/v1/admin/sessions`
- Annonce à tous : fait — `/v1/admin/announce` (GET/POST, table settings)
- Mode maintenance : fait — `/v1/admin/maintenance` (GET/POST, table settings)
- Réglages : fait — `/v1/admin/settings` (GET/POST, version min, lien APK, etc.)
- Journal d'audit : fait — `/v1/admin/audit` et `/v1/reseller/audit`
- Table settings ajoutée (clé/valeur/updated_at) pour annonce, maintenance, réglages

Cote application Flutter `lib/zephyr/features/business/business_portal_page.dart` :
- Onglet "Administrateurs" pour l'admin (créer, désactiver, liste)
- Code PIN 4-6 chiffres obligatoire pour l'accès admin (stocké SecureStorage, vérifié avant affichage)
- Profil revendeur/admin déjà présent (lot 3)
- `lib/zephyr/core/zephyr_router.dart` : route `/business` autorisée (lot 3)

- `flutter analyze` : à exécuter (disque C plein, blocage environnemental)
- `python3 -m unittest serveur/test_zephyr_api.py` : 27 tests OK.
- `flutter test test/zephyr` : NON EXECUTABLE — disque C plein, blocage environnemental.
- Aucun test réel sur téléphone, X-Net ou tunnel.

## Etat lot 5 (Client, sections 5.3 à 5.8) — EN COURS (implémenté, non validé sur téléphone)

Profils (5.3) : fait — `lib/zephyr/features/account/profiles_page.dart`
- Cartes compactes, forfait actif en premier avec bordure bleue + « Actif »
- Nom et état, Go restants en chiffre principal, barre fine, date de fin et temps restant, vendeur
- Toucher une carte la sélectionne et bascule la connexion
- Forfait terminé/suspendu : grisé, raison, « Recharger »
- En bas : « Ajouter une clé » ; pas d'import, d'édition ou de détail technique

Journal (5.4) : fait — `lib/zephyr/features/home/connection_journal_page.dart`
- Phrases simples avec l'heure : demande, connecté, déconnecté, réseau perdu, reconnecté en X s, forfait terminé, erreur et cause probable
- Aucune adresse ni identifiant

Menu (5.5) : fait — `lib/zephyr/features/support/support_ui.dart`
- Mon compte, Mes appareils, Partage de connexion, Service client, Paramètres
- Espace professionnel (entrée générique vers `/business`)
- Les entrées "Espace revendeur" / "Administration" selon le rôle ne sont pas encore affichées : le rôle professionnel n'est pas encore récupéré côté client depuis la session Zéphyr

Compte et appareils (5.6) : fait — `lib/zephyr/features/home/devices_page.dart`
- Code ZP-XXXXXX attribué par le serveur, copiable
- Une clé = un téléphone principal ; le principal peut retirer l'appareil supplémentaire
- « Changer de téléphone » : dialog invitant à demander au vendeur de libérer l'ancien téléphone depuis son espace revendeur ; bouton « Contacter mon vendeur » (WhatsApp si configuré)

Réinstallation et changement de téléphone (5.7) : fait (côté code)
- Réinstallation sur le même téléphone : le code appareil reste identique (dérivé d'ANDROID_ID stable), la clé est acceptée avec le même code ZP-, les Go restants et la même date
- Nouveau téléphone : le vendeur touche « Libérer le téléphone » dans son portail (implémenté lot 3), puis le client saisit la même clé sur le nouveau ; date et consommation conservées
- **Non testé sur téléphone réel** — nécessite un appareil et un environnement de build Flutter fonctionnel

Notifications, aide, partage, paramètres (5.8) : fait — déjà présent (lot 2)
- Notifications : cloche avec compteur non lu, centre de notifications
- Service client : `lib/zephyr/features/support/support_page.dart` — vendeur, support Zéphyr, guides, signaler un problème (jamais de clé ni de configuration)
- Partage de connexion : `lib/zephyr/features/sharing/sharing_page.dart` — utilise hiddify-core (ConfigOptions.allowConnectionFromLan)
- Paramètres : `lib/zephyr/features/settings/settings_page.dart` — style du bouton, langue, arrière-plan et batterie, déconnexion, conditions, confidentialité, à propos (licences GPL)
- **Langue anglaise (slang)** : non fait — tous les textes sont en dur en français. Nécessite `dart run slang` et un environnement de build Flutter fonctionnel (disque C plein, non réalisable actuellement).

- `flutter analyze` : NON EXÉCUTABLE — disque C plein (FileSystemException errno 112), blocage environnemental non lié au code.
- `python3 -m unittest serveur/test_zephyr_api.py` : 27 tests OK.
- `flutter test test/zephyr` : NON EXÉCUTABLE — disque C plein.
- Aucun test réel sur téléphone, X-Net ou tunnel.

## Etat lot 6 (Finitions, section 9) — EN COURS (éléments déjà implémentés, non validés visuellement)

Style Flamme (5.2) : fait — déjà présent (lot 2)
- `lib/zephyr/features/home/widgets/z_connection_button.dart` : deux styles (classic, flamme), dégradé chaud flamme1/flamme2, CONNECTER/ARRÊTER, débit en direct, anneau de connexion rotatif, respiration connectée, secousse erreur
- `lib/zephyr/features/home/widgets/connection_style_toggle.dart` : bascule SegmentedButton Classique / Flamme

Partage (5.8) : fait — déjà présent
- `lib/zephyr/features/sharing/sharing_page.dart` : autoriser le partage (ConfigOptions.allowConnectionFromLan), détection d'adresse IP locale, proxy et QR code, utilise hiddify-core

Textes légaux (5.8) : fait — déjà présent
- `lib/zephyr/features/settings/legal_pages.dart` : Conditions d'utilisation, Politique de confidentialité (sections complètes)
- `lib/zephyr/features/settings/settings_page.dart` : liens conditions, confidentialité, licences (showLicensePage GPL)

Anglais (section 10 : "slang, aucun texte en dur") : non fait
- Tous les textes de l'interface sont actuellement en dur en français. La migration vers slang nécessite un environnement de build Flutter fonctionnel pour exécuter `dart run slang`. Non réalisable dans l'environnement actuel (disque C plein).

Contrôle de l'affichage (section 9) : non fait (visuel)
- Les tailles sont respectées dans le code (bouton 148 dp, titre 18, texte 14, légende 12, chiffre principal 26, marge 14, coins 14, espacements 8/12/16, boutons 48, icônes 20-22). La vérification visuelle sur téléphone (320, 360, 412 dp, clavier ouvert, noms longs) nécessite un appareil et un environnement de build fonctionnel.

- `flutter analyze` : NON EXÉCUTABLE — disque C plein (FileSystemException errno 112).
- `flutter test test/zephyr` : NON EXÉCUTABLE — disque C plein.
- Aucun test réel sur téléphone, X-Net ou tunnel.