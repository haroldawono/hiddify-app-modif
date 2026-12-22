# Zéphyr Lot 2 — point d’arrêt et prompt de reprise

**Date du point d’arrêt :** 22 décembre 2026  
**Statut :** projet modifié et contrôlé partiellement ; Lot 2 **non terminé**.

## Clarification sur votre panel et les identifiants

Vous aviez raison de signaler une confusion. Le code avait réutilisé `PANEL_ADMIN_USER` et `PANEL_ADMIN_PASSWORD` pour créer automatiquement, dans SQLite, un compte administrateur de l’espace Web Zéphyr. C’était incorrect : ces variables sont les identifiants du panel VPN externe et ne doivent pas créer un deuxième compte Zéphyr. Cette création automatique a été supprimée et un test la vérifie.

Le panneau Zéphyr conserve sa propre authentification locale par comptes `accounts` (administrateur/revendeur). Les comptes qui existent déjà dans la base migrée sont conservés. Les identifiants 3x-ui/X-Net ne sont plus copiés implicitement comme compte Zéphyr. Aucun nouveau compte 3x-ui n’a été demandé ni créé. Pour une base Zéphyr vide, le script `serveur/provision_admin.py` permet de créer explicitement le premier administrateur avec saisie interactive du mot de passe. Il refuse de créer un doublon et n'utilise jamais les identifiants X-Net.

Le relevé fourni (`/home/ubuntu/lot2-work/resources/res-vps-app/releve-20261222-2041.tar.gz`) a permis de confirmer les éléments suivants, sans connexion au VPS :

- le panel fourni est présenté dans le relevé comme X-Net, installé sous `/opt/xnet` ; le serveur `xnet-server` écoute notamment sur `*:8080` et `*:2096` ;
- le bundle JavaScript livré avec ce panel contient les routes `/api/auth/login`, `/api/inbounds`, `/api/inbounds/:id/clients` et des routes de modification/consultation associées ;
- le Caddyfile du relevé ne publie pas l’interface X-Net comme un reverse-proxy sous le domaine VPS : pour `vps.spectrezones.top`, il ne relaie que le WebSocket `/vless` vers `127.0.0.1:10001` et renvoie un texte fixe pour le reste ;
- `http://127.0.0.1:8080/api` est donc une base d’API candidate cohérente avec le relevé et les routes du bundle, **pas une connexion testée**. Les identifiants, réponses JSON, opérations de création/modification, inbound réel et trafic n’ont pas été vérifiés contre l’instance en fonctionnement.

L’adaptateur actuel compose ses chemins à partir de `PANEL_URL` (par exemple `/auth/login` après le préfixe `/api`). L’installeur ne choisit plus de nom de domaine Caddy, ne modifie plus le Caddyfile et exige la configuration du panel et de l’inbound au lieu d’inventer ces valeurs. L’installeur n’a pas été exécuté.

## État du code livré dans le ZIP

Le projet contient les changements déjà effectués dans l’application Flutter, l’API et le panneau. Côté API, `/v1/me`, `/v1/device/status` et `/v1/iphone` sont présents ; le statut actif dépend maintenant d’un ticket valide ; les forfaits historiques sans identifiant X-Net sont conservés comme `legacy_unverified` et refusés à l’activation ; la migration du schéma historique convertit le stock et les quotas, conserve comptes, appareils, forfaits et audit, et reconnaît l’ancien hachage de mot de passe. Le panneau et l’installeur ont également été modifiés.

Ces changements ne valent pas validation complète de l’application. En particulier, la migration ne prétend pas retrouver un client X-Net historique quand aucune correspondance vérifiable n’est fournie.

## Corrections complémentaires de cette reprise

- Le endpoint public de statut appareil ne divulgue plus le nom du client, les forfaits, le statut d'un abonnement ou une clé active sur la seule connaissance d'un code `ZP-XXXXXX`. Le code sert à rapprocher un appareil d'un dossier, pas à authentifier ni à ouvrir le VPN.
- L'écran d'accueil ne traite plus un code associé comme une activation. Le client doit toujours présenter une clé valide ; seul le ticket sécurisé délivré par l'API établit une session.
- La restauration de session fictive basée sur `restored-user` / `restored-session` a été retirée. La restauration utilise le ticket dans `flutter_secure_storage`, puis le rafraîchissement serveur.
- Analytics et le changement de fréquence Android sont différés après le premier `runApp`. Les initialisations de plus de 500 ms et tout dépassement du budget de 3 secondes sont journalisés.
- `flutter_secure_storage: ^11.2.0` est déjà la version déclarée dans `pubspec.yaml`; aucune mise à jour supplémentaire n'est appliquée.

## Validations effectuées dans le sandbox

- `python3 -m py_compile serveur/zephyr_api.py serveur/test_zephyr_api.py` : réussi.
- `python3 -m unittest -v serveur/test_zephyr_api.py` : **16 tests réussis**, dont migration depuis le schéma Lot 1, séparation des identifiants, forfaits multiples, isolation revendeur, statut appareil non divulgateur, endpoint iPhone et chargement de la page par la fonction API.
- `sh -n serveur/installer.sh` : réussi.
- `node --check` sur le JavaScript extrait du panneau : réussi.
- Le fichier `panel.html` ne contient pas le libellé « Simulé ».

Les tests API emploient un faux adaptateur X-Net local. Le test de chargement HTML ne constitue pas un parcours navigateur du revendeur ou de l’administrateur.

## Ce qui n’est pas validé et empêche de déclarer le lot terminé

1. **Flutter :** aucun SDK Flutter/Dart n’est installé dans cet environnement ; `flutter analyze`, les tests Flutter et la compilation Android n’ont donc pas été exécutés. Les modifications Dart ne sont pas compilées.
2. **Parcours du panneau :** aucun test interactif navigateur complet n’a été réalisé (connexion, rôles, ventes, stock, actions et audit).
3. **X-Net réel :** aucune requête authentifiée n’a été faite contre le serveur fourni. Le contrat des payloads, les statuts/réponses et l’inbound réellement utilisé restent à vérifier en lecture contrôlée, sans modifier le panel.
4. **VPN réel :** aucune clé n’a été activée sur l’instance, aucun appareil n’a établi de tunnel, aucune session sing-box n’a été observée et aucun trafic réel n’a été mesuré. Le test local du faux adaptateur ne prouve pas ces points.
5. **Déploiement :** aucun fichier VPS, Caddy, X-Net, sing-box, compte ou service distant n’a été modifié. L’installeur demeure non exécuté ; son exécution demande une autorisation de déploiement distincte.
6. **Authentification Zéphyr vide :** le premier compte admin doit être créé explicitement avec `serveur/provision_admin.py`; le script est livré mais son exécution sur le VPS n'a pas été effectuée.

**Conclusion obligatoire :** ce ZIP est un point d’arrêt corrigé à examiner, pas une version certifiée ni une livraison de lot terminée. Ne pas annoncer la fin du Lot 2 avant les validations Flutter, panneau navigateur et tunnel/compteurs VPN réels.

---

# Prompt à utiliser pour reprendre le travail

Reprends le projet Zéphyr Lot 2 depuis le ZIP associé à ce document et la copie de travail existante. Lis intégralement le brief directeur `/home/ubuntu/upload/pasted_content.txt`, ce document, le contrat du projet et les ressources réellement présentes avant de modifier davantage. Travaille étape par étape, sur le code réel, sans inventer de contrat et sans maquettage présenté comme fonctionnel.

**Clarification impérative du panel :** le relevé VPS fournit `/opt/xnet`, un serveur X-Net sur le port 8080/2096 et un bundle contenant notamment `/api/auth/login` et `/api/inbounds/...`. Le Caddyfile de ce relevé ne proxyfie pas le panel sur le domaine VPS ; il proxyfie seulement `/vless` vers `127.0.0.1:10001`. Utilise les identifiants existants uniquement pour l’authentification de l’API X-Net. Ne les copie jamais pour créer un compte Web Zéphyr et ne demande pas de créer un deuxième compte 3x-ui. Ne suppose pas qu’une route, un format JSON ou un inbound est confirmé par la seule présence d’une chaîne dans le JavaScript : il faut confronter l’implémentation au bundle et aux informations de l’instance, puis distinguer les preuves statiques d’un test live.

Ne déploie rien et ne modifie pas le VPS, X-Net, sing-box, Caddy ou des comptes distants sans autorisation explicite de déploiement. Ne lance pas `serveur/installer.sh` pour valider du code. N’affiche ni ne consigne de mot de passe, jeton, lien de configuration ou secret.

Poursuis les validations manquantes dans cet ordre :

1. Corriger toute erreur trouvée dans la migration ou les contrats API en conservant les données historiques ; ne jamais présenter les forfaits `legacy_unverified` comme raccordés à X-Net.
2. Obtenir/installer un SDK compatible ou utiliser un environnement Android explicitement autorisé, puis lancer `flutter analyze`, les tests Flutter et une compilation Android. Rapporter les erreurs et les résultats exacts.
3. Démarrer l’API et la base dans un environnement temporaire ; tester le panneau dans un navigateur avec rôles admin et revendeur, ventes multiples, stock insuffisant, isolation, suspension/réactivation, journal et erreurs. Vérifier chaque action de bouton contre son endpoint serveur.
4. Après autorisation distincte seulement, vérifier les appels X-Net et le tunnel réel selon une procédure sauvegardée et contrôlée : activation d’un compte de test, session sing-box, trafic comptabilisé, expiration/révocation et arrêt d’accès. Aucune configuration textuelle seule ne vaut preuve de connexion.
5. Ne produire un rapport « terminé » que lorsque tous les critères obligatoires du brief directeur sont vérifiés. Sinon, livrer les résultats partiels et nommer explicitement les critères encore bloquants.

Maintiens l’exigence : « Aucune interface ne doit être simulée, aucun élément ne doit avoir le bouton Simulé. » N’invente pas de preuve, ne marque pas le Lot 2 terminé tant que les validations réelles ne sont pas passées.
