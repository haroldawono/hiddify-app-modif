# Zéphyr — génération d’un fichier iPhone NPVS v6

## Parcours vendeur

Depuis le tableau de bord vendeur ou la fiche d’un client, ouvrez **Fichier iPhone**. Saisissez le nom du client, le reward, le message du créateur, le quota, la durée et la clé publique fournie par l’application iPhone. Le nom du vendeur connecté est proposé comme message du créateur.

L’application envoie ces valeurs avec le jeton vendeur à `POST /v1/reseller/iphone-file`. Elle ne contacte ni X-Net ni NPV Tunnel Creator. Le serveur crée le forfait et le client X-Net désactivé, récupère la configuration avec l’identifiant X-Net du client, puis demande au Creator API de sceller le fichier pour la clé du destinataire. L’application accepte uniquement un binaire commençant par `NPVS` et portant la version 6.

Le fichier est nommé `zephyr-<client>.npvs`. Le partage contient aussi la clé d’activation Zéphyr et le code appareil requis pour l’activation. La durée reste différée : elle commence à l’activation. Le quota et l’expiration sont appliqués côté X-Net.

## Implémentation versionnée

Le code de `serveur/zephyr_api.py` applique les contrôles suivants : quota entre 0 et 1000 Go, durée entre 1 et 3650 jours, code appareil généré par le serveur, activation différée et clé publique au format base64url attendu. Le texte verrouillé inclut le client, le reward, le créateur, le quota et la durée. Sa taille UTF-8 ne dépasse pas 512 octets.

Le Creator API officiel reçoit la configuration complète en base64url sans remplissage, `audience: "recipients"`, la clé publique destinataire et `lock.displayMessage`. Sa réponse doit contenir exactement un fichier, `wireVersion: 6` et un binaire dont l’en-tête est `NPVS` suivi de l’octet version 6. Le serveur envoie le secret Creator uniquement dans l’en-tête Bearer de l’appel serveur.

La route utilise `xnet_client_id` pour `XNET.config_link`, jamais l’identifiant local du forfait. Si la création échoue après le débit, le serveur tente de retirer le client provisoire, révoque le forfait, restitue le stock vendeur et journalise l’échec dans l’audit Zéphyr. En cas d’échec de suppression X-Net, il tente de laisser le client désactivé.

## Configuration et état du VPS

`NPV_CREATOR_API_KEY` est un secret serveur. Il ne doit figurer ni dans Git, ni dans l’APK, ni dans le code web, ni dans les journaux. La route répond avec une erreur `creator_unavailable` avant toute création de forfait si cette variable n’est pas définie.

Le commit `8908122e` a été poussé sur `dev` et déployé sur le VPS dans `/opt/zephyr-api/zephyr_api.py`; seul `zephyr-api.service` a été redémarré. Une sauvegarde horodatée de la source, de l’environnement, de l’unité systemd et de la base SQLite, avec procédure de rollback, a été créée sous `/opt/zephyr-api/rollback-20261225T140439Z-pre-idempotency`. Le service est actif et la table `iphone_requests` existe. Le test de pré-vérification avec le revendeur dédié a renvoyé `503 creator_unavailable` avant création de forfait, car `NPV_CREATOR_API_KEY` n’est pas configurée. Aucun appel Creator ni appel de vente X-Net n’a été effectué; la génération NPVS v6 reste donc indisponible en production. La clé précédemment envoyée dans un message ordinaire doit être considérée comme exposée et remplacée avant usage en production.

Le déploiement décrit ci-dessus a été réalisé après sauvegarde et préparation du retour arrière. Une clé SSH Ed25519 dédiée a été installée pour `root`; l’ancienne liste `authorized_keys` a été sauvegardée et la reconnexion par clé a été testée. Aucun paramètre SSH, Nexode ou Iris n’a été modifié.

## Tests et limites connues

Les tests serveur emploient un faux X-Net et une réponse Creator simulée. Ils vérifient la clé serveur, la clé destinataire, le message verrouillé, le format v6, l’utilisation de l’identifiant X-Net, l’activation différée, le débit vendeur, le remboursement et l’audit en cas d’échec. Ils n’appellent pas le réseau Creator et ne consomment pas son quota.

Chaque demande de génération inclut une clé d’idempotence aléatoire liée au compte vendeur et à une empreinte des champs de vente. Une répétition identique après succès renvoie le même résultat sans créer un autre forfait; réutiliser cette clé avec des champs différents répond `409 idempotency_conflict`. Une demande déjà marquée `pending` répond `409 request_in_progress` et ne doit pas être relancée avec une nouvelle clé avant vérification de l’audit et des forfaits. Les erreurs définitives sont conservées pour cette clé; une nouvelle tentative volontaire utilise une nouvelle clé. Après un arrêt brutal du processus en plein traitement, le statut `pending` demande une vérification manuelle de l’audit avant toute action.

Aucun appel Creator réel, aucun essai de vente X-Net réel et aucun import de fichier dans l’application NPV Tunnel sur un iPhone réel n’ont été effectués. La validation iOS devra attendre une nouvelle clé Creator fournie par un canal sécurisé, puis un essai contrôlé avec le compte vendeur et le client dédiés.
