# TEST RÉEL ZÉPHYR — Procédure complète de A à Z

## 0. Prérequis
- PC Windows 10 avec Flutter 3.50.3 installé
- Téléphone A302ZT connecté (identifiant `320245351150`)
- Accès SSH au VPS (IP et identifiants fournis par l'hébergeur)
- Le projet est dans `E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif`

---

## PARTIE 1 — TESTS LOCAUX (sans VPS)

### 1.1 Vérifier la branche
```powershell
cd E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif
git branch
```
Résultat attendu : `* feature/zephyr-business-app`

### 1.2 Analyser le code
```powershell
flutter analyze --no-fatal-infos --no-fatal-warnings
```
Résultat attendu : `No issues found!` (ou seulement des infos)

### 1.3 Lancer les tests Flutter
```powershell
flutter test test/zephyr
```
Résultat attendu : `All tests passed!` (70+ tests)

### 1.4 Lancer les tests API locaux
```powershell
cd E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif\serveur
python3 -m unittest test_zephyr_api.py
```
Résultat attendu : `OK` (16 tests)

### 1.5 Lancer l'application sur le téléphone
```powershell
cd E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif
flutter run --device-id=320245351150
```
Résultat attendu : l'application s'ouvre sur le téléphone, l'animation de démarrage s'affiche, puis l'écran d'activation.

---

## PARTIE 2 — CONNEXION AU VPS

### 2.1 Se connecter en SSH
```powershell
ssh root@VPS_IP
```
Remplacez `VPS_IP` par l'IP réelle du VPS. Entrez le mot de passe quand demandé.

### 2.2 Vérifier que l'API tourne
```bash
systemctl status zephyr-api
```
Résultat attendu : `active (running)`

### 2.3 Vérifier /health
```bash
curl -s http://localhost:8190/health
```
Résultat attendu : `{"ok": true, "service": "zephyr-api", "vpnConfigured": true, "time": "..."}`

Si `vpnConfigured` est `false`, `INBOUND_ID` manque dans `/etc/zephyr-api.env`.

---

## PARTIE 3 — SAUVEGARDE

### 3.1 Sauvegarder la base et l'API actuelle
```bash
cp /var/lib/zephyr-api/zephyr.db /var/lib/zephyr-api/zephyr.db.bak-$(date +%Y%m%d-%H%M)
cp /opt/zephyr-api/zephyr_api.py /opt/zephyr-api/zephyr_api.py.bak-$(date +%Y%m%d-%H%M)
ls -la /var/lib/zephyr-api/*.bak-* /opt/zephyr-api/*.bak-*
```
Résultat attendu : deux fichiers de sauvegarde avec la date du jour.

---

## PARTIE 4 — DÉPLOIEMENT DE L'API MISE À JOUR

### 4.1 Transférer le fichier depuis le PC
Dans un **nouveau terminal PowerShell** (pas SSH) :
```powershell
scp E:\Mes_work_archives\01_Projets_Dev\hiddify-app-modif\serveur\zephyr_api.py root@VPS_IP:/opt/zephyr-api/zephyr_api.py
```
Entrez le mot de passe quand demandé.

### 4.2 Vérifier que le fichier a été transféré
Sur le VPS (terminal SSH) :
```bash
ls -la /opt/zephyr-api/zephyr_api.py
md5sum /opt/zephyr-api/zephyr_api.py
```

### 4.3 Redémarrer l'API
```bash
systemctl restart zephyr-api
systemctl status zephyr-api
```
Résultat attendu : `active (running)`

### 4.4 Vérifier /health après déploiement
```bash
curl -s http://localhost:8190/health
```
Résultat attendu : `{"ok": true, "service": "zephyr-api", "vpnConfigured": true, "time": "..."}`

---

## PARTIE 5 — TESTS DE L'API RÉELLE

### 5.1 Test connexion gestion (reseller)
```bash
curl -s -X POST http://localhost:8190/v1/reseller/login -H "Content-Type: application/json" -d '{"username":"VOTRE_USER","password":"VOTRE_PASS"}'
```
Remplacez `VOTRE_USER` et `VOTRE_PASS` par vos identifiants.

Résultat attendu : `{"token": "abc123...", "admin": false, "role": "reseller"}`

Si erreur `table audit has no column named result` : la migration n'a pas été appliquée. Vérifiez que la table `audit` a la colonne `result` :
```bash
sqlite3 /var/lib/zephyr-api/zephyr.db ".schema audit"
```

### 5.2 Test création de clé (via interface web)
Ouvrez `https://zephyr.spectrezones.top` dans un navigateur. Connectez-vous avec un compte revendeur. Créez un forfait (Go, jours). Vérifiez que la création réussit.

Si erreur « Création du forfait impossible » : vérifiez que la table `plans` n'a pas de colonnes obligatoires non remplies :
```bash
sqlite3 /var/lib/zephyr-api/zephyr.db ".schema plans"
```

### 5.3 Test activation client (depuis l'application)
Sur le téléphone (application Flutter lancée) :
1. Ouvrez l'application
2. Touchez le bouton de connexion
3. La fenêtre de clé s'affiche
4. Collez la clé créée à l'étape 5.2
5. Touchez « Activer »

Résultat attendu :
- La clé est acceptée
- La configuration est enregistrée sans affichage
- Le VPN se connecte réellement
- L'accueil s'affiche avec le forfait actif

### 5.4 Test limite d'essais
1. Ouvrez l'application
2. Touchez le bouton de connexion
3. Entrez une clé invalide (ex: `AAAA-AAAA-AAAA`)
4. Touchez « Activer »
5. Répétez 5 fois

Résultat attendu au 6e essai : `{"error": "too_many_attempts", ...}` et l'application affiche « Trop d'essais. Attends 10 minutes. »

### 5.5 Test device/status
```bash
curl -s -X POST http://localhost:8190/v1/device/status -H "Content-Type: application/json" -d '{"deviceCode":"ZP-XXXXXX"}'
```
Remplacez `ZP-XXXXXX` par un code appareil réel.

Résultat attendu : `{"status": "active", "deviceCode": "ZP-XXXXXX", "plans": [...]}`

Si un appareil non connu reçoit des forfaits : la preuve d'identité (secret) manque.

### 5.6 Vérification du lien public
Dans l'application, après activation, vérifiez que la configuration VPN utilise :
- Serveur : `vps.spectrezones.top`
- Port : `443`
- TLS : vérifié
- WebSocket chemin : `/vless`
- SNI : `vps.spectrezones.top`

Pas de `security=none` sur port 10001.

---

## PARTIE 6 — RETOUR EN ARRIÈRE EN CAS D'ÉCHEC

### 6.1 Restaurer l'API et la base
```bash
cp /opt/zephyr-api/zephyr_api.py.bak-YYYYMMDD-HHMM /opt/zephyr-api/zephyr_api.py
cp /var/lib/zephyr-api/zephyr.db.bak-YYYYMMDD-HHMM /var/lib/zephyr-api/zephyr.db
systemctl restart zephyr-api
systemctl status zephyr-api
```

### 6.2 Vérifier que tout est revenu
```bash
curl -s http://localhost:8190/health
```

---

## PARTIE 7 — RAPPORT

Après chaque test, notez :

| Test | Résultat | Commentaire |
|---|---|---|
| 1.1 Branche | OK / ÉCHEC | |
| 1.2 Analyse | OK / ÉCHEC | |
| 1.3 Tests Flutter | OK / ÉCHEC | |
| 1.4 Tests API | OK / ÉCHEC | |
| 2.3 /health | OK / ÉCHEC | |
| 4.4 /health après déploiement | OK / ÉCHEC | |
| 5.1 Connexion gestion | OK / ÉCHEC | |
| 5.2 Création de clé | OK / ÉCHEC | |
| 5.3 Activation client | OK / ÉCHEC | |
| 5.4 Limite d'essais | OK / ÉCHEC | |
| 5.5 device/status | OK / ÉCHEC | |
| 5.6 Lien public | OK / ÉCHEC | |

Envoyez ce rapport pour que je puisse continuer.