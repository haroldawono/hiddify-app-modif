# Zéphyr — génération d’un fichier iPhone NPVS v6

## Parcours vendeur

Depuis le tableau de bord vendeur ou la fiche d’un client, ouvrez **Fichier iPhone**. Saisissez le nom du client, le nom affiché dans le reward, le message du créateur, le quota, la durée et la clé publique fournie par l’application iPhone. Le nom du vendeur connecté est prérempli dans le message du créateur.

L’application envoie ces champs avec le jeton vendeur à `POST /v1/reseller/iphone-file`. Elle ne contacte pas directement X-Net ni NPV Tunnel Creator. Après une réponse serveur valide, elle vérifie le marqueur `NPVS` et la version binaire 6, nomme le fichier `zephyr-<client>.npvs`, puis propose le partage natif ou l’enregistrement. Le texte de partage contient aussi la clé d’activation Zéphyr et le code appareil requis pour l’activation.

L’activation reste différée : le fichier et le forfait sont préparés à la vente, mais la durée commence à la première activation du client. Le quota et l’expiration doivent être appliqués par X-Net, pas par des métadonnées d’affichage de NPVS.

## Contrat serveur attendu

Le serveur doit authentifier le rôle vendeur (et les rôles administratifs autorisés), valider la clé publique, le nom, le quota (`0 < Go <= 1000`) et la durée (`1–3650 jours`), créer un client X-Net désactivé et générer une clé d’activation ainsi qu’un code appareil. Il doit récupérer la configuration réelle en utilisant l’identifiant X-Net du client — jamais l’identifiant local du forfait — puis appeler le Creator API officiel : `POST https://api.npvtunnel.com/v1/seal`.

Le Creator API exige une configuration complète encodée en base64url sans remplissage et une clé publique destinataire. Une réponse destinée à un destinataire doit porter `wireVersion: 6`; le binaire est renvoyé en base64url sous `configs[].file`. Le message `lock.displayMessage` est limité à 512 octets. Le serveur doit vérifier que la réponse est bien v6 avant de finaliser la vente et renvoyer à l’application un objet contenant le fichier, `wireVersion: 6`, `activationKey`, `deviceCode` et, si configurée, `activationUrl`.

La clé `NPV_CREATOR_API_KEY` est un secret serveur : elle ne doit apparaître ni dans l’APK, ni dans le code web, ni dans Git, ni dans les journaux. Elle se configure uniquement dans `/etc/zephyr-api.env`. Les tests utilisent un Creator API simulé et ne consomment pas le quota de création externe.

Si le scellement échoue, la vente ne doit pas être débitée. Le serveur doit restaurer le stock du revendeur et annuler ou désactiver le client X-Net provisoire, avec une trace d’audit de l’échec. Ne réessayez pas une requête de vente sans identifiant d’idempotence si son résultat est inconnu.

## État des validations

Les tests locaux couvrent le jeton Bearer, les champs envoyés, le mode d’activation différée, l’acceptation d’une réponse Creator encapsulée avec `configs[].file`, le marqueur NPVS v6 et le rejet d’un fichier v5, d’un encodage invalide ou de métadonnées d’activation absentes. Ils ne prouvent pas que le backend VPS a été mis à niveau ni que le fichier s’ouvre dans NPV Tunnel sur iOS.

**Aucun test d’import sur iPhone réel n’a été effectué.** Ne présentez pas le fichier comme validé sur iOS avant un essai avec l’application NPV Tunnel réelle. L’ancienne génération locale NPVS v5 a été retirée, car elle n’est pas le format v6 requis pour un verrouillage destinataire pris en charge par la Creator API officielle.
