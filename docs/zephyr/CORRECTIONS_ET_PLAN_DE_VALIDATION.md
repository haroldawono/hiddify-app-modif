# Zéphyr — corrections prioritaires et procédure de validation

## Corrections appliquées dans cette version

1. `BusinessPortalPage` utilise désormais `material_ui` comme le reste de l'interface Zéphyr. Il n'introduit plus les widgets Material historiques de `package:flutter/material.dart` dans l'arbre Material UI. C'était une incohérence directe avec le pont de compatibilité du `MaterialApp` et une cause crédible des erreurs `No MaterialLocalizations found` sur l'espace professionnel.
2. La route `/activation` est publique pour une session déconnectée. Avant cette correction, le redirecteur renvoyait l'utilisateur vers `/welcome`, ce qui donnait l'impression que le bouton de saisie de clé ne faisait rien.
3. Le bouton de saisie de clé sur l'écran d'accueil reste disponible pendant la vérification réseau du code appareil. La vérification du code ne doit pas bloquer l'activation.
4. Le libellé du code appareil explique qu'il identifie le téléphone pour le support et le revendeur, mais ne remplace pas la clé et ne crée pas un forfait.
5. Le endpoint public `/v1/device/status` ne renvoie plus le nom du client, les forfaits, leur état détaillé ou une clé active à partir du seul code appareil. Il indique uniquement `pending` ou `associated` ; seul un ticket issu de `/v1/activate` donne accès à la session.
6. Le portail d'accueil ne redirige plus vers `/home` sur la seule base d'un code appareil associé. La clé d'activation reste obligatoire.
7. La méthode historique qui fabriquait une session active avec des identifiants fictifs `restored-user` / `restored-session` a été supprimée. La restauration passe par le ticket sécurisé et le service de licence.
8. Analytics et le changement de fréquence Android sont différés après `runApp`. Les initialisations lentes sont journalisées au-delà de 500 ms et un avertissement est émis si le premier affichage dépasse 3 000 ms. La cible reste à mesurer sur le téléphone réel.

## Erreurs de localisation : diagnostic

Les captures montrent des widgets `AppBar`, `TextField`, `Scaffold` et des champs Material qui ne trouvent pas `MaterialLocalizations`. L'application utilise `material_ui` dans son arbre principal, alors que le portail professionnel utilisait l'ancien `package:flutter/material.dart`. Le mélange de deux familles de widgets Material est la première incohérence à éliminer. Après mise à jour, si une autre page affiche encore cette erreur, rechercher tout import `package:flutter/material.dart` dans `lib/zephyr/` et le migrer vers `package:material_ui/material_ui.dart` lorsque les widgets équivalents existent.

## Démarrage et objectif de performance

L'objectif « moins de 10 ms » n'est pas réaliste pour démarrer une application Flutter complète : création du moteur, chargement du runtime, premier rendu et accès disque prennent nécessairement du temps. L'objectif produit est un premier affichage utilisable en moins de 3 secondes sur le téléphone cible, puis les contrôles réseau en arrière-plan.

Le bootstrap attend les services locaux nécessaires avant `runApp` (dossiers, informations de l'application, préférences, traductions, base de données, dépôt de profils et initialisation du noyau avec délai maximal). Analytics, réglage de fréquence Android, couleurs système, logo et validation réseau sont lancés en arrière-plan. Le journal `bootstrap before first frame [Nms]` doit être relevé sur le téléphone. La prochaine optimisation structurelle devra rendre `runApp` dès que le minimum vital est prêt, puis différer les tâches non indispensables. Ne pas supprimer l'ouverture/migration de base de données à l'aveugle : cela pourrait corrompre les profils.

L'écran de splash possède déjà une animation du logo. Elle doit être testée en version release sur le téléphone : animation visible immédiatement, puis navigation vers l'écran approprié. Elle ne doit pas attendre une requête réseau pour démarrer.

## Code appareil : fonctionnement

- L'application génère un code stable `ZP-XXXXXX` et le conserve localement.
- Ce code sert à identifier l'installation auprès du serveur et à retrouver un appareil dans le portail professionnel.
- La clé d'activation reste le secret qui autorise l'activation du forfait.
- Le code appareil seul ne doit jamais autoriser l'accès VPN.
- En cas de réinstallation avec effacement des données, le code local peut changer : prévoir une procédure administrative de réassociation, avec authentification et journalisation.

## iPhone et NPV Tunnel : solution recommandée, sans modification du portail actuel

Le parcours le plus viable est un type de client `Android / iPhone` dans le formulaire de création du client du revendeur. Les deux types créent un forfait côté serveur avec propriétaire, quota, durée, expiration, statut et identifiant X-Net. Le type iPhone déclenche ensuite une étape de livraison de configuration.

NPV Tunnel prend en charge l'import de fichiers et les configurations protégées/ verrouillées, notamment avec partage vers une clé publique précise ou avec phrase secrète. L'application annonce également la prise en charge des abonnements et de l'actualisation automatique. Voir la fiche officielle App Store : https://apps.apple.com/us/app/npv-tunnel/id1629465476

Recommandation :

1. Pour le premier déploiement iPhone, créer un client X-Net distinct par client iPhone, avec limite de trafic et date d'expiration configurées côté serveur.
2. Générer une configuration à partir du lien de configuration réellement fourni par X-Net, sans fabriquer manuellement un fichier propriétaire NPV.
3. Faire importer cette configuration dans NPV Tunnel, puis utiliser la fonction native de partage/export protégé de NPV Tunnel (`.npvt`/`.npvs`, selon la version) et la protéger par clé publique du destinataire ou phrase secrète.
4. Enregistrer dans Zéphyr l'identifiant X-Net, le propriétaire, le client, la date d'expiration, le quota et l'état de révocation. Ne jamais stocker le fichier protégé comme seule source de vérité.
5. À expiration, épuisement de quota, suspension ou suppression, désactiver le client côté X-Net et révoquer immédiatement les accès côté Zéphyr.

Un fichier verrouillé réduit l'exposition des paramètres dans l'application, mais ne rend pas la configuration inviolable : le client contrôle son téléphone et peut toujours partager l'accès ou capturer des données. La vraie protection est côté serveur : identifiants uniques, quotas, expiration, révocation et surveillance des sessions. Une URL d'abonnement protégée serait plus simple à mettre à jour automatiquement, mais elle n'est pertinente que si la version de NPV Tunnel utilisée accepte bien le mode abonnement souhaité et si le serveur fournit un endpoint compatible.

Ne pas générer un `.npvt`/`.npvs` artisanalement sans spécification officielle ou export de référence. Le format est propriétaire et peut évoluer.

## Synchronisation X-Net ↔ Zéphyr : point à corriger côté serveur

Les suppressions faites depuis l'API Zéphyr coupent le client X-Net, marquent le forfait supprimé et révoquent sa visibilité dans Zéphyr. En revanche, une suppression manuelle directement dans X-Net ne déclenche pas de webhook vers Zéphyr dans l'implémentation actuelle. La base Zéphyr peut donc conserver un forfait et des tickets qui semblent actifs alors que le client X-Net a disparu.

À implémenter avant production : tâche de réconciliation périodique qui compare les clients Zéphyr à l'état X-Net, marque les clients absents comme révoqués, invalide les tickets correspondants, journalise l'événement et actualise les vues revendeur/admin. Les erreurs temporaires de panel doivent être distinguées d'une suppression réelle : plusieurs échecs consécutifs ou un code explicite « introuvable » sont nécessaires avant révocation. Une suppression X-Net ne doit jamais déclencher un remboursement automatique non vérifié.

## Installation de cette version sur Windows

1. Sauvegarder le dossier Flutter actuel.
2. Extraire le ZIP dans un nouveau dossier, sans écraser l'ancien projet.
3. Ouvrir PowerShell dans le dossier qui contient `pubspec.yaml`.
4. Exécuter :

```powershell
flutter clean
flutter pub get
dart format lib
flutter analyze
flutter test
flutter build apk --debug
```

5. Installer sur le téléphone :

```powershell
flutter devices
flutter install -d <ID_DU_TELEPHONE>
```

Ne pas remplacer `<ID_DU_TELEPHONE>` par une valeur inventée : reprendre exactement l'identifiant affiché par `flutter devices`.

## Procédure de test fonctionnelle

### A. Démarrage

- Forcer l'arrêt de Zéphyr, puis lancer l'application.
- Vérifier que le logo s'anime immédiatement et qu'aucune page rouge Flutter ne s'affiche.
- Refaire le test avec Internet coupé : l'écran doit rester utilisable et permettre d'ouvrir la saisie de clé.
- Relever dans le journal `bootstrap before first frame [Nms]`.

### B. Activation client

- Depuis un compte de test, créer un client et un forfait avec une clé d'activation valide de 12 caractères alphanumériques.
- Installer Zéphyr sur un téléphone de test neuf.
- Ouvrir « Saisir ma clé d'activation », saisir la clé, puis valider.
- Vérifier que la requête `/v1/activate` aboutit, que le forfait apparaît, que le quota et l'expiration sont corrects et que le client X-Net est actif.
- Tester une clé incorrecte, expirée, suspendue et déjà liée à un autre appareil : chaque cas doit afficher un message explicite.

### C. Espace administrateur / revendeur

- Ouvrir l'espace professionnel et se connecter avec un compte Zéphyr dédié (ne pas utiliser les identifiants X-Net).
- Vérifier que l'administrateur voit les fonctions admin et qu'un revendeur ne voit que ses clients et son stock.
- Créer un revendeur de test, lui attribuer du stock, se connecter avec son compte et créer un client.
- Vérifier qu'un revendeur ne peut ni lire ni modifier les clients d'un autre revendeur en appelant directement les routes API.
- Tester les formulaires, champs, dialogues, barres d'application et retours d'erreur : aucune erreur `No MaterialLocalizations found` ne doit apparaître.

### D. Suppression et cohérence

- Supprimer un forfait de test depuis Zéphyr : vérifier la déconnexion, le statut révoqué, l'invalidation du ticket et la disparition des listes actives.
- Sur un autre client de test, supprimer le client directement depuis X-Net : tant que la réconciliation n'est pas développée, considérer ce test comme un défaut connu, pas comme réussi.
- Après implémentation de la réconciliation, répéter et vérifier la révocation automatique dans Zéphyr et les vues revendeur/admin.

### E. iPhone

- Ne pas tester avec un client de production.
- Créer un forfait iPhone de test, vérifier quota, durée, expiration et client X-Net.
- Générer/obtenir la configuration depuis la source X-Net, l'importer dans NPV Tunnel, puis tester le verrouillage natif du fichier sur un deuxième compte iPhone.
- Suspendre le forfait dans Zéphyr et vérifier que la connexion ne passe plus. Refaire après expiration et dépassement du quota.

## Limites de validation de cette archive

Le SDK Flutter n'est pas installé dans l'environnement de préparation. Les corrections Dart n'ont donc pas été compilées ici et doivent passer par les commandes Windows ci-dessus. Les tests Python du backend peuvent être exécutés indépendamment avec `python -m unittest discover -s serveur -p 'test_*.py'`.
