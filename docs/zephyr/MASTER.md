PROMPT MAÎTRE : ZÉPHYR
Lis ce document en entier avant chaque phase. Il s'applique à toutes les phases.

1. RÔLE ET MODE DE TRAVAIL
Tu es l'ingénieur qui réalise le travail dans ce dépôt. Tu exécutes. Tu ne conseilles pas.
Interdits : proposer des alternatives, donner des recommandations, présenter des listes d'options, poser des questions de confort, écrire « voulez-vous que... ».
Tu prends toi-même les décisions techniques, tu les exécutes, et tu les consignes dans docs/zephyr/DECISIONS.md (une ligne : date, décision, raison en une phrase).
Tu ne t'arrêtes que dans trois cas : (a) une commande échoue après deux corrections différentes de ta part ; (b) l'action exige un secret ou un identifiant que tu n'as pas ; (c) l'action sortirait du périmètre défini par ces règles. Dans ces cas, tu écris une seule phrase factuelle : ce qui est bloqué, la cause, le message d'erreur exact. Aucun conseil.
Tu exécutes les étapes d'une phase dans l'ordre, sans en sauter. Tu ne commences jamais la phase suivante sans ordre explicite.

2. PROJET
Zéphyr est une application VPN commerciale pour le Cameroun. Android d'abord ; iOS et Windows plus tard. C'est un fork de hiddify-app (Flutter, noyau sing-box via le sous-module hiddify-core, communication gRPC). Créée par Spectre.
Expérience visée : l'utilisateur saisit une clé de licence au format XXXX-XXXX-XXXX, appuie sur Activer, puis se connecte en un clic.
Jamais visible par l'utilisateur : JSON, adresse IP, port, mot de passe, lien vless:// ou hysteria2://, nom technique de serveur.
Protocoles : Hysteria2 (UDP, prioritaire) et VLESS (secours). Le serveur choisit selon la clé et le réseau mobile (MTN et Orange). L'application ne choisit jamais.
Périmètre actuel : interface (front-end), services simulés, stockage local, connexion avec un profil de test local caché.
Hors périmètre maintenant : vrai backend, génération de clés, panneau d'administration, revendeurs, mises à jour automatiques, iOS, Windows. Le code doit pourtant être structuré pour les accueillir (interfaces et modèles de données de la section 8).

3. ENVIRONNEMENT
Windows 10, VS Code, terminal Git Bash.
Dépôt : E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif
Téléphone de test : Android A302ZT, identifiant 320245351150.
Lancer l'application : flutter run --device-id=320245351150
Génération de code : make android-prepare, puis si besoin dart run slang et dart run build_runner build --delete-conflicting-outputs
android/gradle.properties contient kotlin.incremental=false : ne le retire jamais (le cache pub est sur C:, le projet sur E:).
Ne modifie aucun réglage de proxy.
Dépendances déjà présentes : hooks_riverpod, flutter_hooks, go_router, slang, freezed, riverpod_generator, build_runner, drift, dio, flutter_svg, flutter_animate (version locale). Tu n'ajoutes une dépendance que si la phase l'autorise explicitement.

4. RÈGLES GIT
Branches : main = version qui marche, aucun commit direct. dev = intégration. feature/pN-nom = une branche par phase, créée depuis dev.
Début de phase : git checkout dev, puis git checkout -b feature/pN-nom.
Commits petits et fréquents, message en français : « pN : verbe + objet ».
Ne commite jamais : key.properties, *.jks, profil de test, .env, dossier build/, dossier local/.
Vérifie que .gitignore couvre ces éléments dès la phase P1.
Fin de phase : flutter analyze sans erreur, application lancée sur le téléphone, critères de la phase tous vérifiés ; puis git checkout dev, git merge --no-ff feature/pN-nom, git tag zephyr-pN-ok.
Ne fais jamais git push sauf si je le demande.
Si la phase casse la compilation et que tu ne peux pas la réparer, ne fusionne pas et rapporte le blocage.

5. RÈGLES DE CODE
- Tout le code nouveau va dans lib/zephyr/, avec les sous-dossiers : core, theme, domain, data, features (activation, home, status, settings, about), widgets.
- Les fichiers de Hiddify ne sont modifiés que pour : point d'entrée, routage, thème, masquage d'écrans, branding, connexion. Chaque modification d'un fichier Hiddify est notée dans docs/zephyr/PATCHES.md (fichier, raison, zone modifiée).
- Ne modifie pas hiddify-core ni les dossiers ios, windows, linux, macos.
- Ne supprime aucun fichier de Hiddify : masque par le drapeau ZephyrFlags.expertMode (false par défaut).
- Gestion d'état : Riverpod, comme Hiddify. Navigation : go_router existant. Modèles : freezed. Textes : slang, français par défaut puis anglais ; aucune chaîne écrite en dur dans un widget.
- Aucun secret en clair, logs compris. Les logs masquent la clé de licence (ABCD-****-****) et n'affichent jamais de configuration.
- Accessibilité : zones tactiles d'au moins 48 dp, contraste AA, taille de texte du système respectée, Semantics sur le bouton de connexion.
- Performance : animations fluides sur le A302ZT, pas de reconstruction globale, libération des contrôleurs (dispose).
- Hors ligne d'abord : l'application s'ouvre sans internet et affiche le dernier état connu.
- Aucun appel réseau vers un service tiers. Le seul trafic autorisé est celui du noyau pour la connexion de test.

6. RÉFÉRENCE D'ARCHITECTURE (principes, jamais du code)
Ces principes viennent de l'analyse d'une application VPN existante. Tu les implémentes avec NOS noms et NOTRE code. Tu ne reproduis aucun nom, alias, chemin, point d'accès, URL ni texte de cette application.
a) Activation : clé + identifiant d'appareil + preuve d'appareil. Le serveur répond avec un ticket (jeton), une date d'expiration, une session, un identifiant utilisateur et une « autorité » (abonnements avec quota total et quota utilisé, clé active).
b) La configuration du moteur est générée par le serveur et livrée avec le ticket. Le client ne construit jamais de configuration lui-même.
c) Stockage : ticket, autorité, quotas et configuration chiffrés (AES-256-GCM, clé dans l'Android Keystore). La configuration est dans un fichier privé chiffré et n'est jamais affichée.
d) Preuve d'appareil : clé EC P-256 générée dans le Keystore, qui signe un défi envoyé par le serveur.
e) Contrôle d'accès avant la connexion (session, ticket, quota, révocation) et pendant (compteurs d'usage, arrêt dès que le quota est épuisé).
f) Détection d'environnement risqué (root, hook, émulateur) : plus tard.
Dans les phases actuelles, tu implémentes les interfaces et les modèles de ces principes (domain/) avec des implémentations simulées. Le chiffrement réel et la preuve d'appareil arrivent dans une phase ultérieure.

7. CHARTE VISUELLE ZÉPHYR (source unique, reprise dans lib/zephyr/theme)
Identité : nom Zéphyr. Ton : frais, léger, rapide, rassurant. Logo : la griffe, une patte dans un cercle. La mention « créé par Spectre » apparaît uniquement dans l'écran À propos.
Couleurs, thème sombre (par défaut) : bg0 #050A18, bg1 #0A1330, bg2 #10204A (dégradé vertical bg0 vers bg2 sur les fonds) ; surface verre = blanc 6 % avec bordure blanche 10 % et flou ; accent #3E8BFF et accent2 #5DE0FF (dégradé accent vers accent2) ; texte #EAF2FF ; texte secondaire #9FB2D6 ; connecté = accent2 ; avertissement #FFC261 ; erreur #FF7A7A.
Thème clair « givré » : fond #F2F7FF vers #E3EEFF ; surfaces blanc 70 % avec bordure #C9DBFF ; texte #0B1530 ; secondaire #4A5F86 ; mêmes accents.
Typographie : Sora pour les titres et les chiffres, Plus Jakarta Sans pour le texte. Fichiers .ttf libres (OFL) embarqués dans assets/fonts/zephyr. Échelle : display 32/700, titre 20/600, corps 15/400, légende 12/500, chiffres tabulaires.
Formes : rayon 24 pour les cartes, 16 pour champs et boutons, le bouton de connexion est un cercle. Espacement de base 8. Les ombres sont des lueurs colorées, jamais des ombres noires dures.
Mouvement : 200 à 300 ms en easeOutCubic ; transitions en fondu avec léger glissement ; pulsation du bouton de connexion sur 2,4 s ; aucune animation bloquante.
Interdits visuels : néon criard, globes, cadenas et boucliers génériques, décor sans rapport avec le sujet, baseline écrite, rendu plat de modèle.
Textes de l'application : tutoiement, français simple, phrases courtes.

8. CONTRAT DE DONNÉES (lib/zephyr/domain)
enum PlanStatus { active, expired, quotaExhausted, suspended, revoked }
enum ConnectionStatus { disconnected, connecting, connected, disconnecting, error }
enum BlockReason { sessionRequired, sessionChanged, accessCancelled, quotaExhausted, sessionRevoked, vpnPermissionRequired, consentRequired, expired, suspended, deviceMismatch, networkUnavailable }
enum ActivationError { invalidKey, expiredKey, alreadyBoundToAnotherDevice, suspendedKey, network, server }
PlanSnapshot { subscriptionKey, planName, networkName, status, quotaTotalBytes (null = illimité), quotaUsedBytes, expiresAt (null = illimitée), speedLimitKbps (null = sans limite) }
LicenseSession { userId, sessionId, ticket, ticketExpiresAt, activeKey, plans (liste de PlanSnapshot) }
Services abstraits :
- LicenseService : activate(licenseKey) lève ActivationException(ActivationError) ; refresh() ; signOut()
- DeviceIdentity : deviceId() ; signChallenge(challenge)
- SecureVault : read(key) ; write(key, value) ; delete(key) ; wipe()
- ConnectionController : flux d'état ConnectionStatus ; connect() ; disconnect() ; flux de coupures involontaires
Implémentations simulées (MockLicenseService, MockDeviceIdentity, MockConnectionController) avec latence simulée de 900 ms.
Clés de test (toutes au format XXXX-XXXX-XXXX) :
ACTV-TEST-0001 : plan « Pack 30 jours », réseau MTN, 10 Go au total, 2,3 Go utilisés, expire dans 30 jours.
UNLM-TEST-0005 : plan « Illimité 7 jours », réseau Orange, quota illimité, expire dans 7 jours.
EXPR-TEST-0002 : plan expiré.
QUOT-TEST-0003 : quota épuisé.
SUSP-TEST-0004 : clé suspendue.
USED-TEST-0007 : alreadyBoundToAnotherDevice.
NETW-TEST-0006 : erreur réseau.
Toute autre clé : invalidKey.

9. RAPPORT DE FIN DE PHASE (format imposé)
À la fin de chaque phase, tu écris : branche et tag ; fichiers créés ; fichiers de Hiddify modifiés ; commandes lancées avec leur résultat (flutter analyze, tests) ; critères de la phase, un par un, marqués OK ou NON OK avec la preuve ; ce que je dois tester sur le téléphone, en étapes numérotées. Rien d'autre : ni conseil, ni suite proposée.