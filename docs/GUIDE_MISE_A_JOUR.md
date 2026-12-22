# Mise à jour Zéphyr — procédure contrôlée

Cette procédure met à jour le code de l'API et du panneau Web sur une installation déjà présente. Elle conserve `/etc/zephyr-api.env`, la base `DB_PATH`, le service systemd existant et les routes Caddy. Elle ne configure pas automatiquement l'inbound : `INBOUND_ID` absent signifie que les ventes VPN restent bloquées jusqu'à vérification du panel réel.

## 1. Poste local Windows / PowerShell

Décompresser le ZIP livré dans un dossier neuf, puis vérifier que le dépôt existant est propre avant d'appliquer le contenu. Ne pas écraser le dépôt actuel à l'aveugle.

```powershell
$Zip = "$HOME\Downloads\zephyr-lot2-complete.zip"
$Work = "$HOME\Documents\zephyr-lot2-complete"
$Repo = 'E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif'
Get-FileHash $Zip -Algorithm SHA256
Expand-Archive -LiteralPath $Zip -DestinationPath $Work
git -C $Repo status --short
```

Si `git status --short` affiche des changements, sauvegarder/committer ces changements avant de continuer. Ensuite :

```powershell
git -C $Repo switch -c feature/zephyr-business-app
robocopy "$Work\project" $Repo /E /XD .git .dart_tool build local /XF .env .env.* key.properties *.jks *.keystore
if ($LASTEXITCODE -ge 8) { throw "Robocopy a échoué : $LASTEXITCODE" }
git -C $Repo status --short
git -C $Repo diff --stat
```

Ne pas lancer `git reset --hard`, `git clean` ou `flutter pub upgrade`. Depuis la racine du dépôt :

```powershell
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Le SDK Flutter doit être installé sur le poste. La compilation iOS nécessite macOS et Xcode ; elle ne peut pas être réalisée depuis Windows ou Linux.

## 2. Déployer API et panneau sur le VPS

Transférer le dossier `project` complet vers le VPS, par exemple dans `/tmp/zephyr-release/project`. Ne pas copier les secrets dans le ZIP. Puis :

```sh
cd /tmp/zephyr-release/project
sudo sh serveur/installer.sh
```

L'installeur refuse de fonctionner si `/etc/zephyr-api.env` ou `zephyr-api.service` n'existe pas. Il exécute les tests isolés avec faux X-Net, sauvegarde le code, la configuration et une copie SQLite cohérente, puis remplace seulement `zephyr_api.py`, `panel.html`, `provision_admin.py`, `check_xnet.py` et le test. Il redémarre le service existant et contrôle `/health`. En cas d'échec de redémarrage ou de santé, il restaure les fichiers applicatifs précédents.

Il ne remplace pas la configuration existante, n'ajoute pas de `INBOUND_ID`, ne change pas Caddy, X-Net, sing-box ni les comptes. La configuration actuelle peut donc rester sans inbound jusqu'à une vérification explicite de l'ID réel.

## 3. Vérifier l'inbound X-Net avant de le configurer

Le relevé Linux contient un inbound `in-eebfdf1a` nommé `Orange-freesurf` (VLESS, port 10001, WebSocket `/vless`). Cette valeur vient du relevé et doit être confirmée sur le VPS en fonctionnement ; ne la copie pas automatiquement.

Après mise à jour du code :

```sh
sudo python3 /opt/zephyr-api/check_xnet.py
```

Le script utilise les identifiants API déjà présents dans `/etc/zephyr-api.env`, ne les affiche pas et ne modifie rien. Il liste les IDs réellement retournés par X-Net. Compare l'ID affiché à celui du relevé. Seulement après confirmation, renseigne `INBOUND_ID` dans `/etc/zephyr-api.env` puis redémarre `zephyr-api.service`. Ne remplace pas les autres variables.

## 4. Premier compte administrateur Zéphyr

Si et seulement si la base ne contient aucun administrateur Zéphyr, exécuter :

```sh
sudo python3 /opt/zephyr-api/provision_admin.py --username VOTRE_IDENTIFIANT
```

Le mot de passe est demandé interactivement, jamais passé en argument ni affiché. Si un administrateur existe déjà, le script refuse de créer un doublon. Les identifiants X-Net ne sont jamais utilisés.

## 5. Contrôles après mise à jour

```sh
systemctl status zephyr-api.service --no-pager
curl --fail --show-error http://127.0.0.1:8190/health
```

Se connecter ensuite à l'espace professionnel dans l'application Zéphyr avec le compte administrateur Zéphyr, puis créer un revendeur de test. Les ventes réelles ne fonctionneront qu'après confirmation de la liaison X-Net, de l'inbound et des réponses du panel.
