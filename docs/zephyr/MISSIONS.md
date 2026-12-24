# MISSION ZÉPHYR

Livrer une application Android **réellement terminée** : le client colle une clé et navigue, le revendeur distribue des clés, l'administrateur contrôle, et tout est relié à mon panel X-NET.

Tu travailles dans mon espace de travail VS Code. Tu modifies les fichiers et lances les commandes toi-même. Pas de ZIP, pas d'extraits à recopier. Je ne suis pas développeur : parle-moi en français simple.

**Il n'y a AUCUN système d'achat dans Zéphyr** : ni boutique, ni offres, ni prix, ni paiement, ni capture ou preuve de paiement, ni ventes en argent. Le client paie son vendeur en dehors de l'application et reçoit une clé. N'implémente aucune de ces fonctions ; retire les écrans, routes et textes qui en parlent, sans supprimer de données ni de colonnes existantes.

---

## 0. MÉTHODE

1. Branche attendue : `feature/zephyr-business-app`. Sinon, dis-le et arrête-toi. N'écrase aucune modification non enregistrée.
2. Lis, dans cet ordre : ce document, `panel/LISEZ-MOI.md`, `panel/INVENTAIRE.txt`, `panel/schemas/`, `panel/variables.txt`, `panel/vps/opt/zephyr-api/` (en entier), `panel/vps/etc/`, puis tout `lib/zephyr/`, les fichiers Hiddify qu'il touche et `android/`.
3. `panel/` est en **lecture seule** et ne se commite jamais. Copie l'API dans `server/zephyr-api/` et travaille sur cette copie.
4. Écris `docs/zephyr/SUIVI.md` : chaque fonction de ce document avec son état réel (**fait, simulé, cassé, absent**) et le fichier concerné. Mets-le à jour après chaque fonction. Si la conversation est coupée, relis ce document et `SUIVI.md`, puis reprends.
5. Enchaîne les lots de la section 12. Un commit local par fonction. Jamais de `git push` sans ma demande.
6. N'invente aucun fichier, route, champ, prix, numéro ou comportement du panel : vérifie. Une information manquante va dans `docs/zephyr/QUESTIONS.md` ; rends la valeur réglable ou retire l'élément, et continue.
7. Arrête-toi seulement pour : une action sur le VPS ou des données réelles, une action impossible à annuler, un secret manquant, ou une erreur qui résiste à deux corrections (donne le message exact).

---

## 1. CE QUI EXISTE DÉJÀ

| Élément | Détail |
|---|---|
| Panel X-NET | `xnet-server` compilé, port local 8080. **Pas de code source** : on l'appelle en HTTP sous `/api`, on ne le modifie pas. |
| Moteur | sing-box, entrée VLESS WebSocket, port 10001, chemin `/vless`. |
| Accès public VPN | Caddy : `vps.spectrezones.top:443` (TLS) vers le port 10001. |
| API Zéphyr | Python sans dépendance, `/opt/zephyr-api/zephyr_api.py`, port local 8190, service `zephyr-api`, réglages `/etc/zephyr-api.env`, base `/var/lib/zephyr-api/zephyr.db`. |
| Accès public API | `https://zephyr.spectrezones.top` |
| Page web de gestion | `panel.html`, servie par l'API. |
| Autres services du VPS | pulse, iris, bots, SSH, SlowDNS : **n'y touche pas**. |

Routes existantes : `/health`, `/v1/reseller/login`, `/v1/me`, `/v1/logout`, `/v1/device/status`, `/v1/iphone`, `/v1/activate`, `/v1/refresh`, `/v1/usage`, `/v1/events`, `/v1/signout`, `/v1/plans/select`, `/v1/reseller/{dashboard,customers,action,audit}`, `/v1/admin/{overview,resellers,resellers/action,stock,customers,servers,sessions,audit}`.

Garde cette API et fais-la évoluer. Ne la réécris pas dans une autre technologie.

---

## 2. PANNES CONSTATÉES DANS L'API : À CORRIGER EN PREMIER

Les points 1 à 3 ont été observés sur des copies (API avec la structure réelle de la base, et panel d'essai de même version). Confirme-les toi-même.

1. **Connexion à l'espace de gestion impossible.** La table `audit` réelle n'a pas de colonne `result`, que le code écrit : `table audit has no column named result`.
2. **Création de clé impossible (base).** La table `plans` réelle garde d'anciennes colonnes obligatoires (`quota_gb`, `starts_at`, `expires_at`) que la création ne remplit pas. L'API répond « Création du forfait impossible ».
3. **Le lien fourni par le panel ne correspond pas à l'accès public** : `vless://…@vps.spectrezones.top:10001?…security=none`. L'accès public est le port **443 avec TLS**. L'API doit construire elle-même la configuration à partir de l'UUID du client : serveur et SNI `vps.spectrezones.top`, port 443, TLS vérifié, WebSocket chemin `/vless`, en-tête Host identique.
4. **`INBOUND_ID` n'apparaît pas dans `/etc/zephyr-api.env`** (voir `panel/variables.txt`). Sans lui, l'API se considère non reliée au panel et refuse toute vente. Le script d'installation doit le renseigner à partir des entrées lues dans le panel, et `/health` doit dire ce qui manque.

Autres défauts à corriger :
5. Une clé est liée dès la vente à un code appareil choisi par le revendeur. Le client doit pouvoir coller une clé sans que son code soit connu à l'avance.
6. `/v1/device/status` donne les forfaits à quiconque connaît un code `ZP-`. L'appareil doit prouver son identité par un secret.
7. `/v1/iphone` renvoie la configuration : supprime cette route.
8. Aucune limite d'essais sur la connexion et l'activation.
9. Le service tourne en `root` : utilisateur dédié.
10. Recharge, renommage, changement de téléphone : absents.
11. `deviceLimit` et `maxConnections` à 1 : un changement de réseau mobile peut bloquer le client. Vérifie et ajuste.

**Migration** : sauvegarde la base, puis reconstruis les tables `plans` et `audit` avec la bonne structure en recopiant les lignes. Ne perds aucun compte. Ajoute un test qui part exactement de `panel/schemas/var_lib_zephyr-api_zephyr.db.sql` : les tests actuels doivent aussi couvrir cette structure.

---

## 3. PRODUIT ET PARCOURS

Zéphyr est un VPN commercial pour le Cameroun (fork de hiddify-app, Flutter + sing-box). Trois rôles : **client, revendeur, administrateur**. Une seule chaîne : l'administrateur donne du stock au revendeur, le revendeur vend au client. **Pas de sous-revendeur, pas de parrainage** : retire-les de l'interface s'ils existent.

**Source de vérité** : X-NET pour l'accès VPN, le quota, la consommation, la date de fin et la coupure ; l'API Zéphyr pour les clés, appareils, rôles, notifications et audit ; l'application n'est qu'un affichage et ne contacte jamais X-NET.

**Client**
1. Il ouvre l'application : animation, puis accueil.
2. Il touche le bouton de connexion.
3. Sans forfait, une fenêtre demande sa clé.
4. Clé acceptée : la fenêtre se ferme et la connexion démarre seule.
5. Ensuite, un toucher connecte, un toucher déconnecte.
6. Forfait terminé : l'application l'explique et propose « Saisir une clé » ou « Contacter mon vendeur ».

**Revendeur** : il se connecte, génère une clé, l'envoie au client, suit ses clients.

**Administrateur** : il crée les revendeurs, donne le stock, contrôle tout.

N'ajoute aucun écran ou bouton qui ne sert pas un de ces parcours ou une fonction décrite ci-dessous.

---

## 4. ANIMATION D'OUVERTURE

Dès que je touche l'icône de Zéphyr, sans écran blanc ni noir vide :

1. Le logo apparaît au centre sur le fond de l'application et **pivote légèrement** (un balancement doux, pas une toupie).
2. Autour de lui, **une auréole tourne** comme un chargement : un arc fin, dégradé du bleu vers le transparent.
3. Le **nom « Zéphyr » apparaît avec élégance** sous le logo : fondu et léger mouvement vers le haut.
4. L'application prête, l'auréole se referme, puis **le logo et le nom disparaissent** (léger rétrécissement et fondu).
5. **L'interface apparaît** en fondu.

Règles : environ 1,6 s au minimum ; au-delà, l'auréole continue seulement tant que le chargement n'est pas fini. L'écran de lancement Android (avant Flutter) montre le même logo, à la même taille et sur le même fond, pour éviter un saut ou un double écran. Supprime le rectangle visible aujourd'hui autour du logo. Respecte le réglage Android de réduction des animations.

---

## 5. APPLICATION CLIENT

### 5.1 Clé et connexion
- Aucun écran de clé au lancement, aucune configuration à importer.
- Fenêtre de clé : champ `XXXX-XXXX-XXXX` (majuscules et tirets automatiques), « Coller », « Activer », « Contacter mon vendeur » (WhatsApp, masqué sans numéro).
- Messages : clé inconnue ; expirée ; déjà utilisée sur un autre téléphone ; suspendue ; Go épuisés ; pas d'internet ; service indisponible ; trop d'essais. Chaque issue arrête le chargement et s'affiche, avec un délai maximal de 20 s.
- La configuration reçue est enregistrée sans être montrée, puis donnée à `hiddify-core` (dépôt de profils existant). Le VPN se connecte **réellement**, autorisation Android gérée.
- La date de fin commence à la première activation.

### 5.2 Accueil
Menu, « Zéphyr », cloche avec le nombre de non lues ; code appareil et état du service ; bouton de connexion (repos bleu, connexion ambre, connecté vert avec durée, échec rouge avec la cause) ; forfait actif ; cartes Quota, Temps, Réseau, Appareils ; vitesses et total de la session ; barre du bas Accueil, Journal, Profils. Deux styles de bouton : normal, et « Flamme » (disque dégradé chaud affichant le débit, « CONNECTER » / « ARRÊTER »).

Rafraîchissement au retour sur l'application, toutes les 30 s à l'écran et en tirant vers le bas. Quota épuisé, expiration, suspension ou suppression : le VPN se coupe et l'écran dit pourquoi.

### 5.3 Profils (à soigner)
Cartes compactes, forfait actif en premier avec bordure bleue et « Actif ». Sur chaque carte : nom et état, Go restants en chiffre principal, barre fine, date de fin et temps restant, vendeur. Toucher une carte valide la sélectionne et bascule la connexion. Forfait terminé : grisé, raison, « Recharger ». En bas : « Ajouter une clé ». Jamais d'import, d'édition ou de détail technique.

### 5.4 Journal
Phrases simples avec l'heure : demande, connecté, déconnecté, réseau perdu, reconnecté en X s, forfait terminé, erreur et cause probable. Aucune adresse ni identifiant.

### 5.5 Menu
Mon compte, Mes appareils, Partage de connexion, Service client, Paramètres ; selon le rôle : Espace revendeur, Administration.

### 5.6 Compte et appareils
- Code `ZP-XXXXXX` attribué par le serveur, copiable ; il identifie le client auprès du vendeur et ne donne aucun accès à lui seul.
- Une clé = un téléphone principal, plus 1 appareil supplémentaire par code de clonage `CL-XXXX-XXXX` (15 minutes, une seule fois, même forfait et même quota). Le principal peut retirer cet appareil.

### 5.7 Réinstallation et changement de téléphone
- **Réinstallation sur le même téléphone** : l'identifiant de l'appareil doit rester le même (dérivé d'`ANDROID_ID`, stable tant que l'APK garde la même signature et que le téléphone n'est pas réinitialisé). Le client recolle sa clé : elle est acceptée, avec le même code `ZP-`, les Go restants et la même date. Le serveur délivre un nouveau secret. Teste ce cas.
- **Nouveau téléphone, téléphone perdu ou réinitialisé** : la clé est refusée (« déjà utilisée sur un autre téléphone »). Le vendeur touche « Libérer le téléphone » : l'ancien accès est coupé, et le client saisit la même clé sur le nouveau. Date et consommation sont conservées.
- Aucun autre écran de transfert.

### 5.8 Notifications, aide, partage, paramètres
- Notifications : forfait ajouté, Go ou jours ajoutés, presque épuisé, bientôt expiré, suspendu, réactivé, annonce. Si le push demande un service non configuré, vérifie à l'ouverture et périodiquement, et note la limite.
- Service client : vendeur, support Zéphyr, guides (pas de connexion, débit faible, coupures, Go disparus, partage), signaler un problème sans joindre clé ni configuration.
- Partage de connexion : vérifie d'abord ce que `hiddify-core` permet ; si ce n'est pas fiable, retire l'entrée et explique.
- Paramètres : style du bouton, langue (français, anglais), arrière-plan et batterie, déconnexion de l'appareil, conditions, confidentialité, conditions revendeur, à propos (« Créé par Spectre », licences dont la GPL).

Hors périmètre : Cinéma, bulle flottante, widget, application iOS.

---

## 6. ESPACE REVENDEUR

Connexion avec un compte revendeur Zéphyr (existant). Les comptes revendeurs créés sur le panel doivent aussi pouvoir se connecter : l'API vérifie leurs identifiants auprès du panel, n'accepte que le rôle `Reseller / Agent`, et crée leurs clients avec **leur** jeton pour que le panel contrôle leur stock. Un compte Super Admin du panel ne donne jamais d'accès.

- **Tableau de bord** : stock restant, clients, alertes, fin de son espace.
- **Clés** : générer (Go, jours, nom) ; stock réservé aussitôt ; Copier et WhatsApp ; recherche et filtres (non utilisée, active, épuisée, expirée, suspendue) ; annuler une clé non utilisée rend les Go.
- **Livraison directe** : avec le code `ZP-` du client, le forfait apparaît chez lui sans clé.
- **Fiche client** : consommation, date, appareils ; ajouter Go ou jours, fixer une date, renommer, suspendre, réactiver, libérer le téléphone, supprimer, donner un test (250 ou 500 Mo, 24 h, pris sur son stock, une fois par téléphone).
- Un forfait activé et en cours peut être augmenté, jamais réduit ni supprimé par le revendeur.
- Une recharge ajoute des Go à la limite **sans** remettre la consommation à zéro.
- **Mon profil** : nom affiché et numéro WhatsApp, utilisé par « Contacter mon vendeur ». Message à ses clients (5 par jour).
- **Durée de l'espace** : 30 jours, alerte à 3 jours ; l'administrateur la prolonge. Expiré : génération de clés bloquée, son VPN et ses clients continuent.
- **Isolation** : il n'accède qu'à ses données, même en appelant l'API directement. Jamais d'information sur le VPS ou les serveurs.

**iPhone** : les revendeurs utilisent `https://zephyr.spectrezones.top` (la page `panel.html`, à refaire proprement), avec les mêmes fonctions et règles, lisible sur petit écran, sans jamais afficher de configuration.

---

## 7. ADMINISTRATION

Compte administrateur Zéphyr créé explicitement avec `provision_admin.py` (vérifie d'abord le rôle du compte déjà présent dans la base). Les identifiants X-NET ne créent jamais de compte. Dans l'application, code PIN de 4 à 6 chiffres en plus du contrôle serveur.

- Tableau de bord : clients et revendeurs actifs, clés générées, forfaits bientôt finis.
- Allouer : à un client ou à un revendeur.
- Revendeurs : créer, stock, prolonger, suspendre, réactiver, réinitialiser le mot de passe, historique.
- Clients : recherche, détail, suspendre, réactiver, libérer le téléphone, supprimer.
- Administrateurs : créer, désactiver ; le dernier ne peut pas être supprimé.
- Serveurs : entrées lues dans X-NET, choix par défaut.
- Annonce à tous et mode maintenance.
- Réglages : version minimale, lien du dernier APK, sauvegarde et restauration.
- Journal d'audit tenu par le serveur. Confirmation avant chaque action sensible.

---

## 8. API ET SYNCHRONISATION

- Sépare le fichier unique en quelques modules clairs si cela aide, sans dépendance inutile.
- Rôle et propriétaire contrôlés sur chaque objet. Débits et activations idempotents et protégés contre les requêtes simultanées.
- Appareil : enregistrement avec identifiant et secret conservé de façon chiffrée dans l'application.
- Clés stockées hachées ; jamais de clé, mot de passe ou configuration dans les journaux.
- Suppression, suspension ou modification faite dans X-NET : détectée en moins d'une minute, accès et tickets révoqués, application informée. X-NET injoignable : ne supprime rien, ne déclare rien expiré, réessaie.
- Compare l'adaptateur `XnetAdapter` avec le comportement réel du panel avant de t'y fier.

Faits observés sur un banc d'essai avec le même panel :
- Un client est créé **actif** avec les deux coupures automatiques désactivées : le désactiver et les activer, puis relire.
- Un compte désactivé réserve quand même son quota dans le stock d'un revendeur du panel.
- `POST …/clients/{id}/renew` avec `{expireDate, status:"active", resetTraffic:false}` active sans double débit.
- Une modification met quelques secondes à s'appliquer au moteur : attends `GET /api/core/apply-status`.
- La consommation est relevée par intervalles : un essai très court peut afficher 0.
- Les comptes `_xnet_guard_*` sont techniques : jamais affichés.
- `GET /api/admins` utilise le champ `user`, pas `username`.
- Le VPS a un moteur sing-box corrigé et des déclencheurs de base `sz_*` : ne les écrase pas.

---

## 9. DESIGN

Sobre et soigné, sans l'air d'une maquette générée par IA.
- **À éviter** : blocs et boutons géants, néons, lueurs partout, verre flou, cartes dans des cartes, emojis, slogans.
- **Tailles (dp)** : bouton de connexion 148 ; titre 18, texte 14, légende 12, chiffre principal 26 ; marge de carte 14, coins 14, espacements 8, 12, 16 ; boutons 48 ; icônes 20 à 22. L'accueil tient sans défiler sur 360 × 760.
- **Couleurs**, dans un seul fichier : fond `#0B1020`, cartes `#141B2D`, bordure `#232C42`, texte `#EDF1F8`, secondaire `#93A0B8`, bleu `#4C8DFF`, connexion `#E9A23B`, connecté `#3DBE8B`, échec `#E5645F`. Teintes par carte, sur l'icône et la barre seulement : Quota `#5B9BFF`, Temps `#9C8CFF`, Réseau `#3FB8B0`, Appareils `#D9A66B`.
- **Animations** : repos immobile ; connexion, anneau ambre qui tourne ; connecté, anneau vert qui se ferme puis respiration discrète ; échec, une légère secousse ; transitions de 200 à 250 ms ; rien ne tourne en arrière-plan.
- **Affichage** : à 320, 360 et 412 dp, texte à 1,3, clavier ouvert et noms longs, aucun débordement ni bouton caché. Supprime le bouton noir sous « Activer » et tous les textes de test ou « à venir ». Chaque liste a ses états chargement, vide, erreur, hors ligne. Zones tactiles d'au moins 48 dp.
- Après chaque écran, capture-le sur le téléphone, regarde l'image et corrige avant de dire que c'est fait.

---

## 10. SÉCURITÉ ET CODE

- L'utilisateur ne voit jamais JSON, IP, port, UUID, lien `vless://` ni nom de serveur.
- Aucun secret du panel dans l'APK ou Git ; ne commite jamais `.env`, `key.properties`, `*.jks`, `panel/`.
- HTTPS vérifié. Aucun contournement de facturation d'opérateur.
- Code dans `lib/zephyr/` ; fichiers Hiddify modifiés seulement pour démarrage, routage, thème, connexion, branding, notés dans `docs/zephyr/PATCHES.md`.
- Ne modifie pas `hiddify-core`, `ios/`, `windows/`, `linux/`, `macos/`. Garde `kotlin.incremental=false`.
- Riverpod, go_router, slang (aucun texte en dur), freezed.
- Aucun mock actif, `TODO`, `UnimplementedError`, donnée inventée ou bouton sans action. Une fonction impossible est retirée et expliquée, jamais simulée.

## 11. BUGS DE L'APPLICATION À VÉRIFIER

- `No MaterialLocalizations found.` dans Administration et Revendeur : corriger à la racine.
- Activation : le bouton tourne sans que l'écran change.
- Sessions fausses après redémarrage ou mise à jour.
- Conflit `flutter_secure_storage` / `win32` : vérifier, puis `^11.2.0` si c'est la bonne correction.

---

## 12. LOTS ET CRITÈRES

| Lot | Contenu | Terminé quand |
|---|---|---|
| 1. API réparée | Section 2 (pannes et migration) | Sur une copie de la structure réelle : connexion, création de clé et activation réussissent ; tests passants |
| 2. Cœur | Sections 4, 5.1 et 5.2 : animation, accueil, fenêtre de clé, connexion | Sur le téléphone : je colle une clé et je navigue ; la suspension coupe l'accès |
| 3. Revendeur | Section 6 : application et web | Deux revendeurs isolés, stock exact |
| 4. Administration | Section 7 | Toutes les actions réelles et auditées |
| 5. Client | Sections 5.3 à 5.8 : profils, journal, menu, appareils, réinstallation, notifications, aide | Réinstallation puis même clé : forfait retrouvé ; nouveau téléphone après libération |
| 6. Finitions | Style Flamme (5.2), partage et textes légaux (5.8), anglais, contrôle de l'affichage (9) | Tous les écrans vérifiés |

Les sections 0, 3, 8, 9, 10, 11 et 13 s'appliquent à **tous** les lots.

Après chaque lot, donne-moi les tests à faire, puis continue sans attendre, sauf si un test ou un accord est indispensable.

Scénario final : revendeur créé, clé générée, activation, navigation réelle, consommation visible, suspension, réactivation, recharge, réinstallation, changement de téléphone, suppression dans X-NET, accès coupé ; un second revendeur ne voit rien.

## 13. COMMANDES ET VPS

- PC Windows 10 : `E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif`. Téléphone A302ZT, identifiant `320245351150`.
- Après chaque lot : `dart run slang`, `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze` sans erreur, `flutter test`, tests de l'API, `flutter run --device-id=320245351150`.
- VPS : **rien sans mon accord**. Script de mise à jour qui sauvegarde la base et les fichiers, vérifie, installe, teste `/health` et revient en arrière en cas d'échec. Commandes données une par une avec le résultat attendu.

## 14. COMPTE RENDU

Pour chaque fonction : **testé** (commande et résultat), **non testé** (pourquoi) ou **non fait** (pourquoi). N'écris jamais « corrigé » sans vérification.

Applique la section 0, puis fais le lot que je t'indique dans mon message. Si je n'en indique aucun, commence au premier lot non terminé dans `SUIVI.md` (le lot 1 la première fois).