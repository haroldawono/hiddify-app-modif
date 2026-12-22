# Zéphyr — espaces mobile administrateur et revendeur

## Principes

- L'application Flutter expose l'espace professionnel dans `/business`.
- L'authentification utilise les comptes Zéphyr `accounts` via `POST /v1/reseller/login`.
- Les identifiants du panel X-Net ne sont jamais acceptés par cet écran et ne créent jamais un compte Zéphyr.
- Le jeton professionnel est stocké dans le stockage sécurisé du système et supprimé à la déconnexion.
- Les contrôles de rôle restent côté API sur chaque route ; masquer un onglet ne constitue pas une autorisation.
- X-Net demeure la source des clients VPN, des sessions et des compteurs live.

## Espaces dans l'application

### Administrateur
Vue générale, création/suspension/réactivation de revendeurs, attribution de stock, liste des clients et forfaits, contrôle des sessions X-Net/sing-box, journal d'audit.

### Revendeur
Stock disponible et reçu, clients attribués à ce revendeur uniquement, création d'un forfait, suspension/réactivation/révocation selon les protections serveur, journal limité à ses propres actions.

### iPhone
L'entrée iPhone ouvre le portail Web Zéphyr dédié. La même API et les mêmes comptes Zéphyr servent de source d'autorisation ; le navigateur ne reçoit jamais les identifiants techniques X-Net. La compilation iOS nécessite macOS et Xcode.

## Premier administrateur Zéphyr

Depuis le dossier `serveur` sur le VPS, après vérification du `DB_PATH` réellement utilisé par le service :

```sh
cd /opt/zephyr-api
sudo -u root DB_PATH=/var/lib/zephyr-api/zephyr.db python3 /opt/zephyr-api/provision_admin.py --username VOTRE_IDENTIFIANT
```

Le mot de passe est saisi interactivement et haché avec PBKDF2. Le script refuse de créer un deuxième administrateur si un compte admin existe déjà. Il n'utilise pas `PANEL_ADMIN_USER` ni `PANEL_ADMIN_PASSWORD`.

## API professionnelle consommée par Flutter

- `POST /v1/reseller/login`, `GET /v1/me`, `POST /v1/logout`
- `GET /v1/admin/overview`, `/v1/admin/resellers`, `/v1/admin/customers`, `/v1/admin/sessions`, `/v1/admin/audit`
- `POST /v1/admin/resellers`, `/v1/admin/stock`, `/v1/admin/resellers/action`
- `GET /v1/reseller/dashboard`, `/v1/reseller/customers`, `/v1/reseller/audit`
- `POST /v1/reseller/customers`, `/v1/reseller/action`

Toute création d'abonnement échoue en fermeture si X-Net n'est pas configuré ou ne confirme pas l'opération. Aucun faux état de tunnel n'est présenté comme réel.
