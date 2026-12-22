# QUESTIONS ZÉPHYR — Informations manquantes

| # | Question | Où trouver | Contournement adopté |
|---|---|---|---|
| 1 | Quel est l'URL de l'API Zéphyr en production (PANEL_URL, INBOUND_ID, PUBLIC_HOST) ? | VPS, fichier .env ou variables d'environnement | Valeur par défaut `https://zephyr.spectrezones.top` dans ZephyrConfig, réglable par variable d'environnement |
| 2 | Quel est l'INBOUND_ID exact du serveur X-NET ? | VPS, configuration X-NET | API refuse la création si non configuré (XNET.configured = false) |
| 3 | Le revendeur Android utilise-t-il le même compte que celui créé sur le panel X-NET ? | Code existant, serveur/zephyr_api.py | Les comptes revendeurs sont créés dans la base Zéphyr (table accounts), pas dans X-NET |
| 4 | Quel numéro WhatsApp du vendeur afficher ? | À configurer | ZephyrConfig.supportWhatsApp, masqué si vide |
| 5 | Quel lien « Revendeur iPhone » ? | À configurer | ZephyrConfig.iphonePortalUrl, masqué si vide |
| 6 | Tarifs internes par Go (administration) | À définir par l'administrateur | Pas d'UI, retiré de l'écran |
| 7 | Prix des appareils supplémentaires | À définir | Pas d'UI, retiré de l'écran |
| 8 | Service de paiement automatique disponible ? | Non (paiement par capture uniquement) | Aucun paiement automatique simulé, entrée retirée si absent |
| 9 | Partage de connexion (proxy local) faisable sur hiddify-core ? | À vérifier | Entrée retirée de l'interface tant que non confirmé |
| 10 | Textes légaux complets (conditions, confidentialité, revendeur, remboursement) | À me faire relire | Pages créées avec des placeholders à relire |
