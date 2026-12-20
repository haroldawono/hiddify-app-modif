# Décisions techniques — Zéphyr P2

- 2026-12-20 — Le provider contractuel est nommé `zephyrSessionStateProvider` et expose `ZephyrSessionState`, avec un alias temporaire `zephyrSessionProvider` — préserver les usages existants tout en satisfaisant le contrat de session P2 sans refactorisation inutile.
- 2026-12-20 — Les routes Hiddify restent enregistrées uniquement lorsque `ZephyrFlags.expertMode` vaut `true` — empêcher toute navigation Hiddify par défaut tout en conservant le mode expert pour les besoins internes.
- 2026-12-20 — Les liens entrants et l'import OpenFileActivity sont neutralisés sans message — l'activation Zéphyr remplace l'import de profils pendant P2.
- 2026-12-20 — Les textes des gabarits sont ajoutés aux sources Slang français et anglais — respecter l'interdiction de chaînes écrites en dur dans les widgets.
