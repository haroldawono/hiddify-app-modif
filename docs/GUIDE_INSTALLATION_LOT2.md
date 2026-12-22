# Guide opérationnel — livraison Zéphyr Lot 2

## 1. Préparer le poste local

Extraire l’archive dans un nouveau dossier. Ne pas écraser le dépôt de développement ni inclure de fichier `.env`, de clé de signature ou de secret dans le ZIP.

Depuis la racine `project` :

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

La version Flutter requise est celle déclarée dans `pubspec.yaml`. `flutter_secure_storage: ^11.2.0` est déjà fixé dans cette branche ; ne lance pas `flutter pub upgrade` pour résoudre un conflit sans examiner le graphe de dépendances et `pubspec.lock`.

## 2. Préparer une mise à jour du VPS

Cette archive ne doit pas remplacer X-Net, sing-box, Caddy, les comptes ou la base existante. Le script `serveur/installer.sh` est une procédure de **mise à jour d'une installation Zéphyr déjà présente** : il refuse de fonctionner si `/etc/zephyr-api.env` ou `zephyr-api.service` est absent.

Transférer l’archive vers `/tmp`, vérifier son SHA-256 sur les deux machines, puis tester son contenu avant toute installation :

```sh
unzip -t /tmp/zephyr-release.zip
mkdir -m 700 /tmp/zephyr-release
unzip -q /tmp/zephyr-release.zip -d /tmp/zephyr-release
cd /tmp/zephyr-release/project
python3 -m py_compile serveur/zephyr_api.py serveur/test_zephyr_api.py
python3 -m unittest -v serveur/test_zephyr_api.py
sh -n serveur/installer.sh
```

Les tests utilisent un adaptateur X-Net simulé. Ils ne prouvent pas que l'instance X-Net en production accepte les mêmes réponses ou opérations.

## 3. Contrôles en lecture seule sur le VPS

Avant de lancer le script, vérifier le service, son unité, la configuration et l'espace disque :

```sh
sudo systemctl status zephyr-api.service --no-pager
sudo systemctl cat zephyr-api.service
sudo systemctl show -p ExecStart --value zephyr-api.service
sudo awk -F= '$1=="DB_PATH" {sub(/^[^=]*=/, ""); print}' /etc/zephyr-api.env
sudo df -hT
sudo free -h
```

Ne pas afficher ni copier le contenu complet de `/etc/zephyr-api.env` : il contient des secrets. Ne pas modifier `INBOUND_ID`, `PANEL_URL`, Caddy ou les identifiants X-Net à partir d'une supposition.

## 4. Mise à jour de l'API et du panneau

Uniquement après sauvegarde vérifiée et autorisation explicite de déploiement :

```sh
cd /tmp/zephyr-release/project
sudo sh serveur/installer.sh
```

Le script sauvegarde la configuration, le code courant et une copie SQLite cohérente, lance les tests isolés, met à jour les fichiers API/panneau et contrôle `/health`. Il ne configure pas un nouveau domaine, ne remplace pas les secrets, ne crée pas de compte Zéphyr et ne touche pas à X-Net, Caddy ou sing-box.

Vérifier ensuite :

```sh
sudo systemctl status zephyr-api.service --no-pager
sudo journalctl -u zephyr-api.service -n 100 --no-pager
curl --fail --show-error http://127.0.0.1:8190/health
```

`vpnConfigured: true` confirme uniquement la présence de paramètres requis ; ce n'est pas une preuve d'authentification X-Net, d'activation de client ou de trafic VPN.

## 5. Compte administrateur Zéphyr

Les identifiants X-Net ne sont jamais réutilisés comme compte du portail Zéphyr. Si la base n'a encore aucun administrateur Zéphyr, la création est une action distincte et explicite :

```sh
sudo python3 /opt/zephyr-api/provision_admin.py --username VOTRE_IDENTIFIANT
```

Le mot de passe est saisi interactivement et doit comporter au moins 12 caractères. Le script refuse de créer un deuxième administrateur si un administrateur existe déjà.

## 6. Vérifier l'intégration X-Net

Après mise à jour, et sans modifier les clients :

```sh
sudo python3 /opt/zephyr-api/check_xnet.py
```

Ce contrôle est en lecture seule. Il authentifie l'API X-Net avec les identifiants existants et liste les inbounds retournés. Ne renseigne `INBOUND_ID` qu'après confirmation de l'identifiant réel sur le panel en fonctionnement.

## 7. Limites de validation

Ne pas annoncer la livraison comme certifiée avant `flutter analyze`, les tests Flutter, la compilation Android, un parcours navigateur complet admin/revendeur et une validation réelle X-Net/VPN sur un appareil de test. Ne pas installer cette version sur le VPS de production tant que ces contrôles ne sont pas passés.
