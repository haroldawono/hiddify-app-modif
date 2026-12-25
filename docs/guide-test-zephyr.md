# Guide de récupération et de test — Zéphyr

## Récupérer la branche `dev`

Sur une machine avec Git :

```bash
git clone --branch dev https://github.com/haroldawono/hiddify-app-modif.git
cd hiddify-app-modif
```

Pour actualiser une copie déjà clonée :

```bash
git fetch origin
git switch dev
git pull --ff-only origin dev
```

La branche à utiliser est `dev`. Ne récupérez pas `main` pour ce test.

## Préparer et lancer l’application Android

Installez Flutter, le SDK Android et les outils de plateforme requis par le dépôt. Depuis la racine du projet :

```bash
flutter pub get
flutter test test/zephyr/data/iphone_file_service_test.dart
flutter run --dart-define=ZEPHYR_API_BASE_URL=https://zephyr.spectrezones.top
```

La valeur `ZEPHYR_API_BASE_URL` indique à l’application l’URL HTTPS de l’API Zéphyr. Le compte de test doit être un compte dédié. Ne testez pas une vente avec un compte ou un client réel.

Pour compiler un APK de debug :

```bash
flutter build apk --debug --dart-define=ZEPHYR_API_BASE_URL=https://zephyr.spectrezones.top
```

Le fichier généré se trouve dans `build/app/outputs/flutter-apk/app-debug.apk`. Un APK debug sert aux essais; il n’est pas signé pour la distribution de production.

## Exécuter les tests sans appel réel

Les tests mobiles du parcours iPhone utilisent un faux serveur HTTP :

```bash
flutter test test/zephyr/data/iphone_file_service_test.dart
```

Les tests Python utilisent un faux X-Net et une réponse Creator simulée :

```bash
cd serveur
python3 -m py_compile zephyr_api.py test_zephyr_api.py
python3 -m unittest -v test_zephyr_api
```

Ces commandes n’appellent pas le Creator API et ne consomment pas son quota. Elles vérifient notamment le verrouillage destiné au destinataire, la version NPVS 6, le débit du stock vendeur et sa restitution en cas d’échec. Elles couvrent aussi l’idempotence : une répétition avec la même clé et les mêmes champs retourne le résultat initial sans nouvelle vente; la même clé avec un payload différent est refusée (`409 idempotency_conflict`). Une requête encore en attente répond `409 request_in_progress`; vérifiez alors l’audit et les forfaits avant de tenter une nouvelle vente.

## État de la génération réelle

Le code du parcours NPVS v6 est sur GitHub, branche `dev`. Il n’est pas encore déployé sur le VPS. `NPV_CREATOR_API_KEY` n’est pas configurée sur le service Zéphyr. La route de génération réelle ne peut donc pas encore produire un fichier sur le VPS. Tant que le service n’est pas déployé et configuré, ne lancez pas une vente iPhone de production.

Avant le déploiement, sauvegarder la source active et sa configuration avec un horodatage, documenter le retour arrière, puis mettre à jour et redémarrer uniquement le service Zéphyr. La clé Creator doit être remplacée avant usage en production, car la valeur précédente a été transmise dans un message ordinaire. Ne mettez jamais cette clé dans Git, l’APK ou le navigateur.

## Tester le parcours officiel sur iPhone après déploiement

1. Installez et ouvrez l’application officielle **NPV Tunnel** sur un iPhone de test.
2. Dans cette application, créez ou affichez la clé publique destinée au fichier. Copiez uniquement la clé publique. La clé privée doit rester sur l’iPhone.
3. Connectez-vous à Zéphyr sur l’application Android avec le compte dédié de test. Ouvrez **Fichier iPhone** et saisissez le client, le reward, le message du créateur, le quota, la durée et la clé publique. Pour le premier essai, choisissez un quota faible et la durée minimale autorisée.
4. Générez le fichier, puis partagez le `.npvs` et les informations d’activation vers l’iPhone avec le partage natif, WhatsApp ou AirDrop.
5. Ouvrez le fichier dans NPV Tunnel. Vérifiez que le message affiche le client, le reward, le créateur, le quota et la durée après activation. Vérifiez aussi que le fichier est lié à la clé publique utilisée.
6. Activez le forfait de test avec la clé d’activation et le code appareil fournis par Zéphyr. Vérifiez la connexion et le début de la durée à l’activation. Nettoyez ensuite le forfait et le client X-Net de test selon la procédure administrateur.

N’utilisez pas de clé privée dans le formulaire vendeur et ne transmettez pas la clé Creator au client. Un délai réseau après génération peut laisser une vente finalisée côté serveur; vérifiez les forfaits et l’audit avant de relancer une demande qui semble avoir expiré.

## Résultat de validation connu

Les tests simulés du client Flutter avaient réussi. Le banc serveur a été complété pour couvrir Creator, X-Net, le v6 et la compensation. Aucun fichier généré par un appel réel au Creator API ni aucun import iPhone réel n’a été validé à ce stade.
