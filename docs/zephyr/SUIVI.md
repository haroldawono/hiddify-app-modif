# SUIVI ZÉPHYR — État réel de chaque fonction

| Fonction | État | Fichier concerné | Commentaire |
|---|---|---|---|
| Démarrage < 3 s | fait | lib/bootstrap.dart | Initialisation lente déplacée après runApp (translations, DB, profiles, hiddify-core, zephyr session) |
| Écran de démarrage logo rotation | fait | lib/zephyr/features/splash/splash_page.dart, lib/zephyr/widgets/z_logo_mark.dart | Rotation continue 2s, sans rectangle, polls session 100ms |
| Activation clé | fait partiel | lib/zephyr/features/activation/activation_page.dart | Bouton tourne, écran se met à jour (success) mais messages d'erreur à vérifier |
| Code appareil ZP-XXXXXX | fait | lib/zephyr/data/device_activation_service.dart | Généré localement, attribué par serveur en live |
| Sessions restauration | fait partiel | lib/zephyr/data/zephyr_session_repository.dart, lib/bootstrap.dart | Cache restauré, validation serveur à vérifier |
| Journaux VPN | fait partiel | lib/zephyr/features/home/connection_journal_page.dart | Messages user-friendly implémentés |
| flutter_secure_storage ^11.2.0 | fait | pubspec.yaml | Déjà en ^11.2.0, conflit win32 résolu |
| No MaterialLocalizations | fait | lib/features/app/widget/app.dart | Retrait delegates: appLocalizationsDelegates du MaterialUiCompatibilityBridge |
| Accueil direct (pas écran clé) | fait | lib/zephyr/core/zephyr_router.dart | Splash → accueil si session active |
| Fenêtre de clé au besoin | fait | lib/zephyr/features/activation/activation_page.dart | Page d'activation existe |
| Connexion réelle VPN | fait partiel | lib/zephyr/data/live_activation_services.dart | Utilise ProfileRepository (Hiddify) pour la config |
| Bouton connexion taille | fait | lib/zephyr/features/home/home_page.dart | 148dp (136dp sur écran étroit) selon spec |
| Parrainage | retiré | lib/zephyr/data/mock_account_service.dart | Supprimé de l'interface et du code |
| Sous-revendeur | absent | — | Aucune référence trouvée dans le code |
| flutter analyze | fait | — | 11 issues info-level, 0 erreurs, 0 warnings |
