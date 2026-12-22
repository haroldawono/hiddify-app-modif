# Zéphyr — projet Flutter et API (mise à jour espace professionnel)

Cette archive part du point d'arrêt Lot 2 et ajoute un premier espace professionnel intégré à l'application : connexion administrateur/revendeur, tableau de bord, gestion des revendeurs et du stock, gestion des clients/forfaits, sessions VPN et journaux.

## Architecture

- `lib/` : application Flutter Android et base partagée pour iOS.
- `lib/zephyr/features/business/` : espace administrateur/revendeur dans l'application.
- `serveur/zephyr_api.py` : API Zéphyr et adaptateur X-Net.
- `serveur/panel.html` : portail Web existant, conservé.
- `serveur/installer.sh` : mise à jour prudente d'une installation VPS existante ; ne remplace ni l'environnement ni la base.
- `serveur/check_xnet.py` : contrôle authentifié X-Net en lecture seule.
- `serveur/provision_admin.py` : création explicite du premier compte administrateur Zéphyr si la base n'en possède aucun.
- `docs/GUIDE_MISE_A_JOUR.md` : procédure locale et VPS.
- `docs/zephyr/` : architecture, références et état réel des validations.

## Comptes distincts

Les comptes administrateur et revendeur de l'application sont des comptes Zéphyr enregistrés dans la base Zéphyr. Les identifiants du panel X-Net servent uniquement à l'API serveur pour parler à X-Net ; ils ne sont jamais utilisés comme compte administrateur de l'application.

## Démarrage local

Depuis la racine du dépôt, avec Flutter installé :

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

## Déploiement VPS

Lire intégralement `docs/GUIDE_MISE_A_JOUR.md` avant toute commande. L'installeur est conçu pour une installation Zéphyr existante. Il refuse de créer une configuration à partir de valeurs supposées. L'ID d'inbound doit être confirmé par `serveur/check_xnet.py` avant d'activer les ventes VPN.

## État

Les tests Python de l'API passent dans l'environnement de livraison avec un faux adaptateur X-Net. La compilation Flutter, les essais sur téléphone, le parcours navigateur complet et la connexion au X-Net réel restent à exécuter. Voir `docs/zephyr/ETAT_TRAVAUX.md` ; cette archive ne doit pas être annoncée comme certifiée production.
