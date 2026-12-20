# Décisions techniques — Zéphyr P2

- 2026-12-20 — Le provider contractuel est nommé `zephyrSessionStateProvider` et expose `ZephyrSessionState`, avec un alias temporaire `zephyrSessionProvider` — préserver les usages existants tout en satisfaisant le contrat de session P2 sans refactorisation inutile.
- 2026-12-20 — Les routes Hiddify restent enregistrées uniquement lorsque `ZephyrFlags.expertMode` vaut `true` — empêcher toute navigation Hiddify par défaut tout en conservant le mode expert pour les besoins internes.
- 2026-12-20 — Les liens entrants et l'import OpenFileActivity sont neutralisés sans message — l'activation Zéphyr remplace l'import de profils pendant P2.
- 2026-12-20 — Les textes des gabarits sont ajoutés aux sources Slang français et anglais — respecter l'interdiction de chaînes écrites en dur dans les widgets.
- 2026-12-20 — Les services d’activation et l’identité d’appareil sont exposés en FutureProviders et sélectionnés par `ZephyrFlags.useMockServices` — attendre proprement les préférences partagées et garder le point d’injection du futur backend.
- 2026-12-20 — L’identité simulée est un UUID v4 mémorisé sous `zephyr_device_id` — fournir une identité stable sans introduire de stockage de licence avant la phase prévue.
- 2026-12-20 — La clé est normalisée par un formateur unique et les représentations textuelles des sessions la masquent — éviter toute divulgation dans l’interface ou les journaux.
- 2026-12-20 — Le cas simulé QUOT est représenté par `ActivationError.quotaExhausted` et un message localisé — conserver son sens de test sans le confondre avec une clé invalide.
- 2026-12-20 — Les fichiers variables Sora et Plus Jakarta Sans sont intégrés sous leurs licences OFL officielles — appliquer la maquette sans ajouter de dépendance.
- 2026-12-20 — `ZLogoMark` réutilise l’image de griffe exportée dans `maquetes-zehpir/assets` — remplacer le placeholder par le symbole exact de la maquette tout en gardant l’animation existante.
