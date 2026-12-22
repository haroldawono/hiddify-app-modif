# Références analysées pour Zéphyr

- `zephyr-leger.zip` : base Flutter existante.
- `zephyr-lot2-point-arret(3).zip` : base de travail retenue, car elle contient les changements Lot 2 API/activation et le dossier de limites.
- `zephyr-lot1-complet.zip` : éléments antérieurs de l'activation et du panneau web, conservés comme historique de comparaison.
- `Zéphyr vues manquantes-project (2).zip` : écrans de référence visuelle et états d'interface fournis pour compléter le parcours client.
- `apktool-decoded.tar.gz` et `jadx-sources-and-resources.tar.gz` : analyse statique de l'application Android de référence Vyro Tunnel 2.3.1. Utilisés pour comprendre les parcours, les sections, les transitions et le comportement du portail intégré. Le code, la marque, les textes et les secrets de cette application ne sont pas copiés.
- `image-ficiher-reference.zip` : captures de référence montrant notamment le menu, l'espace revendeur, l'espace iPhone, les appareils et l'activation.
- `releve-20261222-2041.tar.gz` : relevé système et X-Net du VPS. Utilisé pour identifier les routes et l'environnement existants ; ce n'est pas un livrable applicatif à installer.
- `Texte collé(1).txt` et `Texte collé (2).txt` : prompts directeurs P0-P9 et A-L. Le périmètre fonctionnel est plus large que l'implémentation du Lot 2.

## Choix de la base

Le travail est construit sur le point d'arrêt Lot 2, pas sur `zephyr-leger.zip`, afin de conserver les correctifs backend et les mécanismes de session plus récents.

## Contrat statique X-Net observé dans le relevé Linux

Le bundle Web présent dans le relevé décrit l'authentification JWT via `POST /api/auth/login`, les inbounds via `GET /api/inbounds`, la création et modification des clients via `/api/inbounds/:id/clients`, le lien client via `/link`, les compteurs détaillés via `/api/traffic/singbox/clients/:clientId` et les appareils via `/api/traffic/singbox/clients/:clientId/devices`. Le contrat documente aussi un client créé actif par défaut dans sa réponse d'exemple et un objet `{devices:[...]}` pour la liste d'appareils.

Le code de l'adaptateur a été renforcé pour ne pas supposer qu'un champ `status=disabled` envoyé au POST suffit : il effectue une modification d'état et relit le client avant de rendre la vente disponible. La liste des appareils est décodée depuis son enveloppe `devices`. Cela reste une validation statique du bundle : seule une requête authentifiée sur le VPS pourra confirmer les réponses de l'instance en fonctionnement.
