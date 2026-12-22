# Zéphyr — Lot 2 livré

## Périmètre

Le Lot 2 apporte le raccordement métier autour de l’activation principale par clé, de l’espace web iPhone, du revendeur et de l’administrateur. Après l’achat, l’utilisateur saisit la clé fournie; elle est conservée et rafraîchie au démarrage, sans nouvelle saisie à chaque ouverture. Le téléphone Android affiche aussi un code stable `ZP-XXXXXX`, que le revendeur peut préparer avec un nom, un quota et une durée. L’application peut interroger `POST /v1/device/status` pour retrouver le forfait associé. L’iPhone utilise `POST /v1/iphone` depuis l’espace web et copie une configuration sans exposer de paramètre technique dans l’application.

Le panneau ne réutilise pas l’interface de référence à l’identique : il reprend ses principes utiles — fond sombre, cartes arrondies, accents Zéphyr, menu par sections, actions visibles et états lisibles — sans reprendre la marque, les textes ou les secrets d’une autre application.

## API

- `POST /v1/device/status` : `{deviceCode}` → `pending` ou `associated` uniquement. Ce point de contrôle public ne révèle aucune donnée client et ne donne aucun accès ; la clé d’activation puis le ticket serveur restent obligatoires.
- `POST /v1/activate` : activation principale par clé; `X-Device` peut vérifier l’association au téléphone.
- `POST /v1/iphone` : échange une clé existante contre l’état et la configuration copiables.
- `POST /v1/reseller/login`, `GET /v1/me` : authentification de session.
- `GET /v1/reseller/dashboard`, `GET /v1/reseller/customers`, `POST /v1/reseller/customers`, `POST /v1/reseller/action` : stock, clients, attribution idempotente côté interface et actions suspendre/réactiver/supprimer/délier.
- `GET/POST /v1/admin/resellers`, `GET /v1/admin/overview`, `GET /v1/admin/servers`, `GET /v1/admin/audit` : administration et traçabilité.
- `GET /health` : contrôle de service.

Toutes les requêtes protégées exigent un Bearer token. Les revendeurs ne voient et ne modifient que les forfaits dont `owner_account` est leur propre identifiant. Les actions d’administration vérifient le rôle à chaque route. Un forfait payé et actif ne peut pas être supprimé par le revendeur. Le stock est débité dans la même transaction logique que la création du forfait et n’est jamais autorisé à devenir négatif.

## Données

L’API utilise SQLite et crée son schéma au démarrage dans `DB_PATH`. Les tables livrées sont `accounts`, `devices`, `plans`, `servers` et `audit`. Aucun mot de passe en clair n’est stocké : seul le hash SHA-256 avec poivre d’environnement est conservé. Les configurations de connexion sont générées uniquement pour l’espace iPhone; l’application Android reçoit un état métier et ne construit pas de configuration.

## Installation VPS

Depuis un répertoire de livraison contenant `serveur/` :

```sh
export PANEL_ADMIN_PASSWORD='mot-de-passe-admin-existant'
export PANEL_ADMIN_USER='spectre'
export PUBLIC_HOST='vps.spectrezones.top'
sudo -E sh serveur/installer.sh
curl -fsS https://zephyr.spectrezones.top/health
```

L’installeur sauvegarde le Caddyfile avant ajout, installe `zephyr-api.service`, active le redémarrage automatique et garde la base dans `/var/lib/zephyr-api/`. Il ne modifie pas X-Net, sing-box ni les comptes existants. La liaison X-Net est optionnelle via `PANEL_URL`; le code supporte l’absence du panneau pendant les tests locaux.

## Tests locaux réalisés

Le runtime Flutter n’est pas présent dans l’environnement de livraison; la validation Flutter doit donc être exécutée sur la machine de développement avec `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze` et `flutter test`. L’API a été conçue pour être testée avec la bibliothèque standard Python et son endpoint `/health`; les tests fonctionnels sont à lancer avec une base temporaire et un port local avant toute installation VPS.

## Décisions

1. Le code appareil est `ZP-XXXXXX`, plus lisible et non confondu avec une clé de licence. Il est indépendant de la configuration technique.
2. La configuration de connexion n’est jamais placée dans la session Android. Le serveur reste la seule source de vérité et l’iPhone ne reçoit la configuration que lors d’une action explicite de copie.
3. Le VPS fourni est traité en lecture seule dans ce lot. Le script d’installation est livré mais n’a pas été exécuté contre le VPS réel.
4. L’API reste en bibliothèque standard pour permettre une installation contrôlée sur le VPS fourni, sans migration système ni dépendance supplémentaire.
