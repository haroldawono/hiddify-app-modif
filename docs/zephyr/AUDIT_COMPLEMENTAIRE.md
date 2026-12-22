# Audit complémentaire Zéphyr — état du dépôt intégré

Date de l'audit : 22 décembre 2026. Base examinée : `zephyr-lot2-application-integree.zip`, comparée à `zephyr-lot2-point-arret(3).zip`, au paquet des vues Zéphyr et aux archives statiques APKTool/JADX de l'application de référence.

Cet audit distingue le code présent, le raccordement API et la validation sur appareil. Une classe ou un écran présent ne prouve pas que le parcours est opérationnel.

## Correctifs appliqués dans cette reprise

- La restauration de session n'attend plus la réponse réseau avant `runApp`. Le client tente d'abord de restaurer le dernier snapshot dont le ticket n'est pas expiré, puis vérifie la session côté serveur en tâche de fond : `lib/bootstrap.dart`, `lib/zephyr/data/live_activation_services.dart`.
- L'accueil utilisé par le routeur est maintenant la vue qui consomme le vrai état VPN Hiddify, mais avec le bouton Zéphyr, le logo, les cartes forfait/quota/expiration, les compteurs de trafic et l'accès au journal : `lib/zephyr/features/home/live_home_page.dart`.
- Six couleurs d'accent sont persistées dans les préférences et injectées dans le ThemeData : `lib/zephyr/core/zephyr_accent_provider.dart`, `lib/zephyr/core/zephyr_theme.dart`, `lib/features/app/widget/app.dart`.
- Un journal utilisateur expose uniquement les transitions de connexion issues du buffer de logs en mémoire, sans afficher le contenu technique : `lib/zephyr/features/home/connection_journal_page.dart`, route `/journal`.
- Les paramètres affichent la sélection d'accent et les liens publics effectivement configurés : `lib/zephyr/features/settings/settings_page.dart`.
- Le support n'affiche plus de faux vendeur « Boutique Test » et prépare un message WhatsApp au lieu d'affirmer qu'un signalement a été livré : `lib/zephyr/features/support/support_page.dart`.
- Le diagnostic teste réellement `/health` et les statistiques affichent le trafic de la session, sans valeurs de démonstration : `lib/zephyr/features/support/tools_pages.dart`.
- Le nom du canal de notification VPN Android est « Zéphyr — Connexion VPN » : `android/app/src/main/kotlin/com/hiddify/hiddify/bg/ServiceNotification.kt`.
- Les paramètres publics à renseigner au moment de compiler sont documentés dans `CONFIGURATION.md`.

## État des phases A à L

| Domaine | État observé dans le dépôt | Reste à faire avant de le déclarer opérationnel |
|---|---|---|
| A — thème et composants | Logo, cartes, bouton, champs et composants Zéphyr présents. Accents six couleurs ajoutés dans cette reprise. | Vérifier rendu réel sur A302ZT et largeurs 320/360/412 dp ; toutes les vues ne consomment pas encore la couleur d'accent dynamique. |
| B — première ouverture | `welcome_page.dart` génère et affiche le code appareil et permet d'aller vers activation, portail iPhone et espace professionnel. | Parrainage, transfert d'ancien appareil/revendeur, achat direct et attribution de test ne sont pas implémentés dans ce parcours. |
| C — accueil et connexion | L'accueil réel lit `connectionNotifierProvider`, `activeProfileProvider` et `statsNotifierProvider`. Le moteur VPN existant est utilisé. | Un seul style visuel est livré ; pas de style Flamme ; compteur de coupures et durée doivent être validés en situation réelle ; le journal ajouté reste en mémoire pendant l'exécution. |
| D — notifications | Notification persistante Android du service VPN et widget Android issus du socle natif. | Centre de notifications Zéphyr, annonces, badge non lu et notifications locales de forfait/paiement ne sont pas livrés. |
| E — achats et preuves | Aucun dossier `purchase/` ni route d'achat/preuves dans l'application. | Boutique client, Mobile Money, capture de paiement, validation/refus et historique des preuves. |
| F — compte/appareils | `account_page.dart` montre le code, les forfaits et les événements serveur ; sélection de forfait et déconnexion sont raccordées. | Renommage, liste multi-appareils, clonage, transfert, retrait d'appareil et parrainage. |
| G — support/diagnostic/usage | Guides présents ; diagnostic API réel et trafic de session affichés après cette reprise. | Les signalements/avis ouvrent WhatsApp avec un message prérempli, mais ne sont pas enregistrés en base ; historique par jour et par application absent ; économie de données non appliquée au moteur. |
| H — partage/cinéma/bulle/widget | Écran de partage utilise les réglages LAN du socle Hiddify ; widget Android natif déjà déclaré. | Vérifier partage avec second appareil ; Cinéma absent ; service de bulle flottante et bulle de demandes absents. |
| I — revendeur | `business_portal_page.dart` authentifie les comptes Zéphyr et gère tableau de bord, clients, création de forfait, suspension/réactivation et audit. | Boutique, numéro WhatsApp vendeur, numéros Mobile Money, grille de prix, captures reçues, demandes, ventes, messages groupés et sous-revendeurs ne sont pas présents. |
| J — administration | API et portail contiennent overview, gestion des revendeurs, stock, clients, sessions, serveurs en lecture et audit. | Écran PIN local, annonces/maintenance, catégories Cinéma, paramètres globaux, sauvegarde/restauration et journal complet d'actions ne sont pas complets. |
| K — paramètres/légal | Paramètres et page À propos existent ; sélection d'accent et liens de contact ajoutés. | Conditions d’utilisation et politique de confidentialité de base ajoutées dans cette reprise ; elles nécessitent une validation juridique et la politique détaillée de remboursement reste à définir. Conditions revendeur, langue/thème clair et autres préférences ne sont pas terminés. |
| L — raccordement réel | API d'activation, refresh, usage, signout, compte appareil, iPhone et espaces professionnels présents. Tests API avec faux adaptateur X-Net. | L'instance X-Net réelle, les réponses live, l'inbound, le trafic sur téléphone et les scénarios de révocation/quota doivent encore être vérifiés. Aucun test live n'est prouvé par les tests locaux. |

## Paramètres à remplir

Les numéros de support et liens globaux sont injectés à la compilation avec `--dart-define`. Le portail iPhone dédié `/iphone` a été ajouté : il prend la clé, retrouve le code appareil déjà préparé et retourne le lien à coller dans une application VPN iOS compatible, sans créer de nouvel identifiant. Les numéros Orange Money/MTN MoMo et le WhatsApp d'un vendeur doivent être des champs de boutique stockés par le backend et retournés au client. Le backend actuel ne fournit pas encore l'API de boutique/grille de prix ; il ne faut donc pas inventer ces champs côté Flutter ou coder un numéro personnel en dur. Voir `CONFIGURATION.md`.

## Comparaison statique avec l'APK de référence

L'archive APKTool contient un service VPN au premier plan, la permission de notification, un widget Android, un service de bulle flottante et un service de surveillance des demandes administrateur ; le manifeste référence aussi l'accès aux statistiques d'utilisation et l'affichage par-dessus les autres applications. Dans le dépôt Zéphyr, le service VPN et la permission de notification existent, ainsi qu'un widget Android, mais aucun service de bulle flottante, de surveillance des demandes ou d'écran Cinéma n'a été trouvé. Cette comparaison porte sur les composants déclarés dans les ressources décompilées, pas sur un test dynamique de l'application de référence.

## Vérifications de cette reprise

- API : `python3 -m py_compile serveur/zephyr_api.py serveur/test_zephyr_api.py serveur/provision_admin.py` — OK.
- API : `python3 -m unittest -v serveur.test_zephyr_api` — 16 tests réussis.
- Installeur : `sh -n serveur/installer.sh` — OK ; aucun installeur exécuté.
- JavaScript de `serveur/panel.html` : `node --check` après extraction du script — OK.
- Flutter/Dart : SDK absent de cet environnement ; `dart format`, `flutter analyze`, `flutter test`, `flutter build apk` et installation A302ZT non exécutés.
- VPS : aucun changement réalisé dans cette reprise.

**Conclusion :** les correctifs UI et de démarrage décrits plus haut sont intégrés au code source, mais cette archive n'est pas certifiée Android tant que les commandes Flutter et le parcours sur le téléphone n'ont pas été exécutés. Les domaines marqués manquants dans le tableau ne doivent pas être présentés comme disponibles.

## Identité Android à finaliser

Le libellé affiché par Android est bien `Zéphyr` et l'icône de notification Zéphyr est utilisée. En revanche, `android/app/build.gradle` conserve `applicationId "app.hiddify.com"` et `namespace 'com.hiddify.hiddify'`; `android/app/src/main/res/xml/shortcuts.xml` cible encore `app.hiddify.com`. Ce sont des identifiants techniques, pas le nom affiché. Les remplacer par `top.spectrezones.zephyr` nécessite aussi de migrer les raccourcis et implique que le nouvel APK soit une application Android distincte de l'installation actuelle : Android ne fera pas une mise à jour par-dessus l'ancien identifiant. Cette bascule n'a donc pas été faite dans cette reprise.
