# Rapport de fin de phase P2 — Coque et navigation Zéphyr

## Résultat

La coque de l’application est branchée sur le routeur Zéphyr au point d’entrée prévu. Le démarrage conserve `/splash`, puis la session en mémoire détermine la destination : `signedOut` mène à `/activation`, `active` à `/home` et `blocked` à `/blocked`. Les routes Hiddify ne sont enregistrées que lorsque `ZephyrFlags.expertMode` est vrai. En mode normal, l’accès à `/home` est protégé par session.

Les routes Zéphyr demandées sont disponibles, les vues concernées sont des gabarits provisoires, l’activation simulée est limitée au mode debug et le splash utilise le logo avec animation fondu/zoom de 600 ms avant de poursuivre le routage. Le retour depuis `/home` et `/activation` quitte l’application ; les autres écrans reviennent à l’écran précédent. QR et import presse-papiers restent inaccessibles hors mode expert.

Les mécanismes Android d’ouverture/import ont été neutralisés : retrait des intent-filters `VIEW`, activité d’ouverture de fichiers non exportée et auto-deep-link Flutter désactivé. La notification VPN utilise le nom et l’icône Zéphyr.

## Validation

- `flutter test test/zephyr` : réussi, 3 tests couvrant notamment les transitions de session et l’interdiction d’ouvrir `/home` sans session.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` : code de sortie 0, aucune erreur et aucun avertissement ; 84 informations non bloquantes subsistent dans le dépôt.
- `dart format` : 6 fichiers Dart modifiés examinés, aucun changement nécessaire.
- `git diff --check` : réussi.
- Le manifeste Android et l’icône vectorielle ont été vérifiés comme XML.

## Limite de vérification

Le test demandé avec `adb shell am start -a android.intent.action.VIEW -d "hiddify://import/test"` n’a pas été exécuté : cet environnement ne dispose ni d’un Android SDK/ADB ni d’un appareil connecté. Le contrôle statique confirme cependant qu’aucun filtre `VIEW` n’est déclaré, que l’activité d’import n’est pas exportée et que le deep-linking automatique Flutter est désactivé.

## Intégration Git

Branche de travail `feature/p2-coque` publiée au commit `9314d1db`. Les changements sont fusionnés dans `dev` et poussés au commit de merge `b909811d`.

Le tag `zephyr-p2-ok` existe déjà et pointe sur l’intégration P2 antérieure `844b3db4`, pas sur le nouveau commit de merge. Il n’a pas été déplacé. Toute mise à jour de ce tag publié nécessite une confirmation explicite.
