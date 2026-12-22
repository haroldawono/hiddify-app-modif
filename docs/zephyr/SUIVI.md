# SUIVI ZÉPHYR — État réel de chaque fonction

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Démarrage < 3 s | cassé | lib/bootstrap.dart | Initialisation en séquence, hiddify-core timeout 2200ms, translations, DB avant runApp |
| Écran de démarrage logo rotation | fait partiel | lib/zephyr/features/splash/splash_page.dart, lib/zephyr/widgets/z_logo_mark.dart | Logo existe, rotation courte, pas de rectangle visible |
| Activation clé | fait partiel | lib/zephyr/features/activation/activation_page.dart | Bouton tourne, écran se met à jour (success) mais pas de message d'erreur détaillé |
| Code appareil ZP-XXXXXX | fait | lib/zephyr/data/device_activation_service.dart | Généré localement, pas encore attribué par le serveur |
| Sessions restauration | cassé | lib/zephyr/data/zephyr_session_repository.dart, lib/bootstrap.dart | Cache restauré mais pas de validation serveur au premier écran |
| Journaux VPN | absent | lib/zephyr/features/home/connection_journal_page.dart | Existe mais non relié aux vrais événements core |
| flutter_secure_storage ^11.2.0 | fait | pubspec.yaml | Déjà en ^11.2.0, conflit win32 à vérifier |
| No MaterialLocalizations | absent | lib/features/app/widget/app.dart | Delegates configurés mais pas de MaterialLocalizations pour toutes les locales |
| Accueil direct (pas écran clé) | fait | lib/zephyr/core/zephyr_router.dart | Splash → accueil si session active |
| Fenêtre de clé au besoin | fait | lib/zephyr/features/activation/activation_page.dart | Page d'activation existe |
| Connexion réelle VPN | cassé | lib/zephyr/data/live_activation_services.dart | Utilise ProfileRepository (Hiddify) pour la config |
| Revendeur - clés | fait partiel | serveur/zephyr_api.py, lib/zephyr/features/business/business_portal_page.dart | API crée des plans, UI liste et agit |
| Revendeur - stock | fait partiel | serveur/zephyr_api.py | stock_bytes sur accounts |
| Revendeur - clients | fait partiel | serveur/zephyr_api.py, business_portal_page.dart | Liste et actions suspendre/réactiver/révoquer |
| Revendeur - captures | absent | — | Pas d'endpoint ni d'UI |
| Revendeur - boutique/prix | absent | — | Pas d'endpoint ni d'UI |
| Revendeur - ventes | absent | — | Pas d'endpoint ni d'UI |
| Revendeur - demander stock | absent | — | Pas d'endpoint ni d'UI |
| Revendeur - durée espace | absent | — | Pas d'endpoint panel_until utilisé |
| Administration - admins | absent | — | Pas d'endpoint créer/désactiver admin |
| Administration - clients | fait partiel | serveur/zephyr_api.py | v1/admin/customers liste tous |
| Administration - serveurs | fait partiel | serveur/zephyr_api.py | v1/admin/servers renvoie l'inbound configuré |
| Administration - annonces | absent | — | Pas d'endpoint |
| Administration - journal d'audit | fait partiel | serveur/zephyr_api.py | v1/admin/audit existe |
| Clients - comptes/clés/appareils | fait partiel | serveur/zephyr_api.py | Plans et devices, pas d'écran dédié client |
| Synchronisation X-NET | fait partiel | serveur/zephyr_api.py | XNetAdapter appelle le panel, pas de détection suppression X-NET |
| Suppression X-NET révoque | absent | — | Pas de détection de suppression dans X-NET |
| Notifications/annonces | absent | — | Pas d'endpoint ni d'UI |
| Achats et preuves | absent | — | Pas d'endpoint ni d'UI |
| Clonage et transfert | fait partiel | lib/zephyr/data/mock_account_service.dart | Simulé uniquement, pas d'API |
| Parrainage | absent | lib/zephyr/data/mock_account_service.dart | Simulé, doit être retiré (hors périmètre) |
| Conditions revendeur / remboursement | absent | — | Textes à écrire |
| Style Flamme | absent | — | Pas d'implémentation |
| Partage de connexion | absent | — | Non vérifié sur hiddify-core |
| Anglais | absent | — | Slang généré uniquement français |
| Bouton noir sous Activer | absent | — | À vérifier dans l'UI |
