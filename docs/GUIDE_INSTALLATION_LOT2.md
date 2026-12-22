# Guide opérationnel — Zéphyr Lot 2

## 1. Télécharger le Lot 2

Télécharger l’archive `zephyr-lot2-final.zip`, puis la décompresser dans un répertoire de travail. Le dossier `project/` contient l’application Flutter, l’API Python, le panneau web, l’installeur et la documentation.

Ne pas lancer l’installeur depuis l’ordinateur de développement avec des identifiants de production. Le VPS fourni reste inchangé tant que la commande d’installation n’est pas exécutée explicitement.

## 2. Transférer le projet vers le VPS

Depuis un poste Linux/macOS ou Windows avec OpenSSH :

```bash
scp zephyr-lot2-final.zip root@VPS:/tmp/
ssh root@VPS
mkdir -p /tmp/zephyr-lot2
unzip -q /tmp/zephyr-lot2-final.zip -d /tmp/zephyr-lot2
cd /tmp/zephyr-lot2/project
```

Remplacer `VPS` par l’adresse réelle du serveur. Vérifier que le fichier `serveur/zephyr_api.py` et `serveur/installer.sh` sont présents avant toute installation.

## 3. Installer l’API et le panneau

L’installeur crée le service systemd `zephyr-api.service`, conserve la base SQLite dans `/var/lib/zephyr-api/`, sauvegarde le Caddyfile et ajoute le domaine `zephyr.spectrezones.top` en reverse-proxy vers le port local de l’API.

```bash
export PANEL_ADMIN_USER='admin'
export PANEL_ADMIN_PASSWORD='MOT_DE_PASSE_ADMIN_FORT'
export PUBLIC_HOST='zephyr.spectrezones.top'
sh serveur/installer.sh
```

Contrôles immédiats :

```bash
systemctl status zephyr-api.service --no-pager
curl -fsS https://zephyr.spectrezones.top/health
journalctl -u zephyr-api.service -n 100 --no-pager
```

L’installeur ne doit pas être utilisé pour remplacer X-Net ou sing-box. La partie VPS existante doit être sauvegardée avant déploiement et le Caddyfile doit être vérifié avec :

```bash
caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
```

## 4. Créer le premier revendeur

Se connecter à :

```text
https://zephyr.spectrezones.top/
```

Utiliser le compte administrateur défini par `PANEL_ADMIN_USER` et `PANEL_ADMIN_PASSWORD`. Dans **Revendeurs**, créer un compte avec un mot de passe d’au moins huit caractères et un stock initial en Go.

Le revendeur crée ensuite un forfait avec :

- le code appareil `ZP-XXXXXX` ;
- le nom du client ;
- le nom du forfait ;
- les Go ;
- la durée en jours ;
- le réseau concerné.

La réponse fournit la clé d’activation. La clé est le moyen principal d’activation. Le code appareil sert à préparer ou retrouver l’association automatique.

## 5. Mettre à jour l’application sur l’ordinateur de développement

```bash
unzip -q zephyr-lot2-final.zip -d ~/zephyr-lot2
cd ~/zephyr-lot2/project
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

Pour Android :

```bash
flutter build apk --release
# ou, pour une installation directe sur un appareil connecté
flutter run --release
```

Le endpoint de production est défini dans `lib/zephyr/core/zephyr_config.dart`. Vérifier qu’il correspond à :

```text
https://zephyr.spectrezones.top
```

## 6. Tester le parcours complet

### API

```bash
curl -fsS https://zephyr.spectrezones.top/health
```

Depuis le panneau :

1. se connecter en administrateur ;
2. créer un revendeur ;
3. se connecter en revendeur ;
4. créer un forfait pour un code `ZP-XXXXXX` ;
5. noter la clé retournée ;
6. vérifier le forfait dans la liste clients ;
7. essayer une route administrateur avec le compte revendeur et vérifier qu’elle est refusée.

### Android

1. installer l’APK ;
2. vérifier l’écran d’accueil Zéphyr bleu nuit, sans demande répétée ;
3. appuyer sur **Saisir ma clé d’activation** ;
4. saisir la clé remise par le revendeur ;
5. vérifier le nom, les Go restants, le forfait et l’expiration ;
6. fermer puis rouvrir l’application : la clé ne doit pas être redemandée ;
7. vérifier le drawer personnalisé et la barre basse ;
8. vérifier les liens Accueil, Appareils, Aide, Profil et Paramètres ;
9. tester les états suspendu, expiré et quota épuisé.

### iPhone

1. ouvrir l’espace web Zéphyr ;
2. saisir la clé ;
3. vérifier le statut, les Go restants et l’expiration ;
4. copier la configuration ;
5. vérifier qu’une clé invalide affiche une erreur lisible et non une page blanche.

## 7. Contrôles visuels

L’identité visuelle livrée reste Zéphyr : bleu profond, cyan doux, ardoise, lavande et champagne discret. L’orange de l’application décompilée n’est pas utilisé. Les points à contrôler sur un appareil réel sont : contrastes, zones tactiles, retour Android, animation de rotation du logo, arrondis des cartes, drawer latéral, barre basse, états de chargement, messages d’erreur et adaptation aux petits écrans.

## 8. Dépannage

```bash
journalctl -u zephyr-api.service -f
curl -i http://127.0.0.1:8190/health
ss -ltnp | grep 8190
```

En cas de problème Caddy :

```bash
caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
systemctl reload caddy
```

En cas d’erreur Flutter, conserver la sortie complète de `flutter analyze` et de `flutter build apk --release`. Dans l’environnement de livraison initial, Flutter n’était pas installé : l’APK n’est donc pas déclaré compilé tant que ces commandes n’ont pas été exécutées sur une machine Flutter.
