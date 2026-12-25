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

Le commit `8908122e` du parcours NPVS v6 est sur GitHub, branche `dev`, et le backend a été déployé sous `/opt/zephyr-api/zephyr_api.py`. Le service `zephyr-api.service` est actif et sa table d’idempotence a été créée. Le test de pré-vérification sur le VPS, avec le revendeur dédié, a confirmé la réponse `503 creator_unavailable` avant création d’un forfait, car `NPV_CREATOR_API_KEY` n’est pas configurée. La génération réelle ne peut donc pas encore produire un fichier.

La sauvegarde source/configuration/base SQLite et la procédure de rollback sont dans `/opt/zephyr-api/rollback-20261225T140439Z-pre-idempotency`. Seul le service Zéphyr a été redémarré. La clé Creator doit être remplacée avant usage en production, car l’ancienne valeur a été exposée dans un message ordinaire. Ne mettez jamais cette clé dans Git, l’APK ou le navigateur.

## Tester le parcours officiel sur iPhone après déploiement

1. Installez et ouvrez l’application officielle **NPV Tunnel** sur un iPhone de test.
2. Dans cette application, créez ou affichez la clé publique destinée au fichier. Copiez uniquement la clé publique. La clé privée doit rester sur l’iPhone.
3. Connectez-vous à Zéphyr sur l’application Android avec le compte dédié de test. Ouvrez **Fichier iPhone** et saisissez le client, le reward, le message du créateur, le quota, la durée et la clé publique. Pour le premier essai, choisissez un quota faible et la durée minimale autorisée.
4. Générez le fichier, puis partagez le `.npvs` et les informations d’activation vers l’iPhone avec le partage natif, WhatsApp ou AirDrop.
5. Ouvrez le fichier dans NPV Tunnel. Vérifiez que le message affiche le client, le reward, le créateur, le quota et la durée après activation. Vérifiez aussi que le fichier est lié à la clé publique utilisée.
6. Activez le forfait de test avec la clé d’activation et le code appareil fournis par Zéphyr. Vérifiez la connexion et le début de la durée à l’activation. Nettoyez ensuite le forfait et le client X-Net de test selon la procédure administrateur.

N’utilisez pas de clé privée dans le formulaire vendeur et ne transmettez pas la clé Creator au client. Un délai réseau après génération peut laisser une vente finalisée côté serveur; vérifiez les forfaits et l’audit avant de relancer une demande qui semble avoir expiré.

## Résultat de validation connu

Validation réalisée : 21 tests serveur simulés et 4 tests Flutter ciblés réussis; test VPS de pré-vérification réussi en échec fermé (`creator_unavailable`) sans création de client ou forfait. Aucun appel réel Creator, aucune vente ou configuration X-Net réelle, aucun fichier NPVS réel et aucun import iPhone réel n’ont été réalisés.
