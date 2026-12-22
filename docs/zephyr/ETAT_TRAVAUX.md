# État des travaux — intégration de l'espace professionnel

## Ajouts réalisés dans cette livraison

- Écran Flutter `/business` accessible depuis l'accueil et la première ouverture.
- Connexion avec un compte Zéphyr administrateur ou revendeur via `/v1/reseller/login`.
- Jeton conservé dans le stockage sécurisé du système ; déconnexion qui révoque le jeton côté API.
- Vue administrateur : indicateurs, création/suspension/réactivation de revendeurs, attribution de stock, clients, sessions X-Net et journal global.
- Vue revendeur : stock, clients propres, création d'abonnement, suspension/réactivation/révocation protégée et journal limité à ses propres actions.
- La clé d'activation est affichée une seule fois dans la réponse de création ; le serveur ne la stocke pas en clair.
- Endpoint de déconnexion, endpoint de suspension/réactivation revendeur et endpoint de journal revendeur.
- Outil de provisionnement explicite du premier compte administrateur Zéphyr, sans réutiliser les identifiants X-Net.
- Outil de contrôle X-Net en lecture seule qui authentifie avec la configuration existante et liste les inbounds sans afficher les secrets ni modifier les clients.
- Installeur VPS remplacé par une mise à jour conservatrice qui garde l'environnement et la base existants, sauvegarde avant remplacement, teste l'API, puis vérifie `/health` et restaure le code si le service ne revient pas.
- Espace iPhone séparé dans l'application, avec ouverture du portail Web.

## Vérifications exécutées ici

- `python3 -m py_compile serveur/zephyr_api.py serveur/test_zephyr_api.py serveur/provision_admin.py` : réussi.
- `python3 -m unittest -v serveur/test_zephyr_api.py` : 16 tests réussis avec faux adaptateur X-Net.
- `sh -n serveur/installer.sh` : réussi.
- `node --check` sur le JavaScript de `panel.html` : réussi.

## Validations encore nécessaires avant production

- Aucun SDK Flutter/Dart n'est disponible dans cet environnement : `flutter analyze`, `flutter test`, `flutter build apk` n'ont pas été exécutés.
- Aucun parcours complet n'a été joué sur un appareil Android ou iPhone.
- Aucun test navigateur réel du portail n'a été joué ici.
- Le contrat statique X-Net du relevé Linux a été utilisé pour corriger la désactivation à la création et le décodage des appareils/sessions. L'API n'a pas été authentifiée contre le X-Net réel. Les tests utilisent un faux adaptateur ; les payloads et chemins X-Net doivent encore être confirmés en lecture contrôlée.
- Le relevé du VPS montre `INBOUND_ID` absent dans la configuration examinée. Tant que l'identifiant exact n'est pas confirmé, la création de clients VPN doit rester refusée.
- Le prompt directeur A-L prévoit aussi achats, captures de paiement, tarifs, notifications, appareils/clonage, parrainage, sous-revendeurs, contenus Cinéma, support, réglages et parcours iPhone complet. Ces modules ne sont pas tous reliés à une API de production dans cette livraison. Aucun écran de ces fonctions ne doit être présenté comme opérationnel tant que son endpoint et son test réel n'existent pas.
- Le portail iPhone ouvre actuellement le portail Web externe ; l'intégration WebView native iOS/Android et la compilation iOS demandent encore un environnement adapté.

**Statut :** amélioration fonctionnelle du Lot 2, non certifiée pour la production. Ne pas annoncer le Lot 2 terminé avant les validations listées ci-dessus.
