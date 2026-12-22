# PERF — Mesures de démarrage Zéphyr

## Avant correction (mesures attendues sur A302ZT)

| Étape | Durée estimée | Bloque l'affichage |
|---|---|---|
| Bootstrap: directories | ~200 ms | Oui |
| Bootstrap: app info | ~150 ms | Oui |
| Bootstrap: preferences | ~100 ms | Oui |
| Bootstrap: preferences migration | ~300 ms | Oui |
| Bootstrap: translations | ~500 ms | Oui |
| Bootstrap: database | ~800 ms | Oui |
| Bootstrap: profile repository | ~500 ms | Oui |
| Bootstrap: active profile | 700 ms (timeout) | Oui |
| Bootstrap: hiddify-core init | 2200 ms (timeout) | Oui |
| Bootstrap: zephyr cached session | 800 ms (timeout) | Oui |
| **Total avant first frame** | **~6-8 s** | **Oui** |

## Après correction (objectif)

| Étape | Durée | Bloque l'affichage |
|---|---|---|
| Bootstrap: préférences + traductions uniquement | < 500 ms | Oui |
| runApp (splash s'affiche) | — | Non |
| hiddify-core init (après premier frame) | < 2000 ms | Non |
| Database (après premier frame) | < 1000 ms | Non |
| Profil actif (après premier frame) | < 700 ms | Non |
| Session cache (après premier frame) | < 800 ms | Non |
| **Total avant first frame** | **< 1 s** | **Non** |

## Connexion (bouton touché → Connecté)

| Étape | Durée max | Ce qui est mesuré |
|---|---|---|
| Toucher → "Connexion" affiché | < 100 ms | Animation et texte immédiat |
| "Connexion" → "Connecté" | < 3 s | Autorisation VPN + profil + démarrage tunnel |
| Abandon si pas de résultat | 10 s | Message clair + bouton "Réessayer" |
| Toucher pendant connexion | Annule immédiatement | Abort de la tentative en cours |

## Actions de correction prévues

1. **bootstrap.dart** : ne pas attendre hiddify-core, translations, database et profile repository avant runApp. Les déplacer après `runApp()` avec `unawaited()`.
2. **bootstrap.dart** : réduire le timeout hiddify-core de 2200ms à une valeur non bloquante (init lancé mais pas attendu).
3. **connection_notifier.dart** : ne pas bloquer l'affichage du bouton "Connexion" en attendant le profil actif. Afficher l'état immédiatement.
4. **live_home_page.dart** : afficher "Touche pour te connecter" même si le profil n'est pas encore chargé, plutôt que "Ton forfait est en cours de synchronisation".
