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

Le code versionné a été poussé sur `dev`. Il n’a pas encore été déployé sur le VPS. La clé Creator n’est pas configurée sur le VPS et aucun appel réel au Creator API n’a été effectué. La génération NPVS v6 en production n’est donc pas activée. La clé précédemment envoyée dans un message ordinaire doit être considérée comme exposée et remplacée avant usage en production.

Avant le déploiement, sauvegarder la source active et la configuration avec un nom horodaté, préparer le retour arrière, puis redémarrer uniquement le service Zéphyr. Aucun changement à SSH, Nexode ou Iris n’est inclus.

## Tests et limites connues

Les tests serveur emploient un faux X-Net et une réponse Creator simulée. Ils vérifient la clé serveur, la clé destinataire, le message verrouillé, le format v6, l’utilisation de l’identifiant X-Net, l’activation différée, le débit vendeur, le remboursement et l’audit en cas d’échec. Ils n’appellent pas le réseau Creator et ne consomment pas son quota.

Chaque demande de génération inclut une clé d’idempotence aléatoire liée au compte vendeur et à une empreinte des champs de vente. Une répétition identique après succès renvoie le même résultat sans créer un autre forfait; réutiliser cette clé avec des champs différents répond `409 idempotency_conflict`. Une demande déjà marquée `pending` répond `409 request_in_progress` et ne doit pas être relancée avec une nouvelle clé avant vérification de l’audit et des forfaits. Les erreurs définitives sont conservées pour cette clé; une nouvelle tentative volontaire utilise une nouvelle clé. Après un arrêt brutal du processus en plein traitement, le statut `pending` demande une vérification manuelle de l’audit avant toute action.

Aucun import de fichier dans l’application NPV Tunnel sur un iPhone réel n’a été effectué. La validation iOS ne pourra être annoncée qu’après configuration sécurisée de la clé, sauvegarde et déploiement contrôlé du service, puis import et essai sur iPhone.
