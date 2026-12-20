# Rapport technique P0 · Fish a Human! · 2026-12-20

P0 terminée localement. Build Rojo (dossier temporaire) et `git diff --check` OK. Synchronisation Studio non testée. Aucun gameplay.

| Point | Statut | Preuve |
|---|---|---|
| Git local | vérifié | Branche docs/fah-p0 récupérée (fetch + checkout), base a2d439d, arbre propre avant ajouts |
| GitHub distant | vérifié | kartaai/Fish-a-Humain public ; ls-remote : main et docs/fah-p0 |
| Studio MCP | vérifié en lecture | 1 session, mode Edit ; écriture non testée |
| Identité Place1 | vérifié | PlaceId 0, GameId 0 : place locale non publiée ; seul le nom la relie au projet |
| Contenu Place1 | vérifié | Vierge : Baseplate, SpawnLocation, Terrain, Camera ; autres services vides |
| Mapping | préparé | default.project.json : src/server, src/client, src/shared vers sous-dossiers FishAHuman ; aucun script de démarrage |
| Build | vérifié | scripts/verifier.sh : compilation vers dossier temporaire hors dépôt |
| Synchronisation Rojo | non testé | ni rojo serve ni connexion du plugin |
| Documentation | vérifié | ETAT.md, INFRA.md, JOURNAL.md (D003) à jour |

## Fichiers
Créés : default.project.json, aftman.toml (Rojo 7.6.1), .gitignore, scripts/verifier.sh, src/{server,client,shared}/.gitkeep, tests/.gitkeep, RAPPORT_P0.md.
Modifiés : ETAT.md, INFRA.md, JOURNAL.md. Les 9 documents de ChatGPT ne sont pas touchés.

## Écarts
- Deux plugins Rojo dans Studio (7.6.1 et 7.7.1) ; CLI en 7.6.1.
- Absents : luau-analyze, selene, stylua, wally (non installés, P0 interdit les installations globales).
- Aucun workflow GitHub.
- Avertissement Git LF/CRLF sur fichiers modifiés (sans gravité).
- Routage « où est la tension ? » : F04, aucun script identifié. Test des trois questions de routage non exécuté.
- Dépôt rendu public pour l'accès de ChatGPT ; à repasser en privé plus tard.

## Place et GitHub
Place Roblox non modifiée. Avant ce commit, rien n'avait été indexé ni poussé.

## Suite possible
Validation ChatGPT, puis P1 sur demande de l'équipe.
