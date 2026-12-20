# Infrastructure · inventaire vivant

## Connexions
| Élément | Valeur constatée | Preuve courte et date |
|---|---|---|
| Racine relative et branche | racine du dépôt, branche docs/fah-p0 | git rev-parse, 2026-12-20 |
| Dépôt GitHub et accès distant | kartaai/Fish-a-Humain, public, défaut main | gh repo view, ls-remote, 2026-12-20 |
| Révision locale et amont | a2d439d, suit origin/docs/fah-p0 | git status, 2026-12-20 |
| Session Studio et mode | 1 session « Place1 », mode Edit | list_roblox_studios, get_studio_state |
| Nom, PlaceId, GameId | Place1, PlaceId 0, GameId 0 (non publiée) | execute_luau lecture seule |
| MCP lecture / écriture | lecture vérifiée, écriture non testée | aucune écriture faite |
| Liaison fichiers → Studio | non testée ; plugins Rojo 7.6.1 et 7.7.1 présents | pas de rojo serve lancé |
| Outils, versions et commandes locales | git 2.55.0, rojo 7.6.1, aftman 0.3.0, node 24 ; absents : luau-analyze, selene, stylua, wally | version de chaque outil |

Contenu Place1 : Workspace (Camera, Baseplate, Terrain, SpawnLocation), StarterPlayer (2 dossiers vides), Lighting (5 effets), les autres services vides. Place vierge.

## Carte
| Responsabilité | Chemin Git | Chemin Studio | Source faisant autorité | État |
|---|---|---|---|---|
| Documentation | *.md | sans objet | fichiers | fournie |
| Serveur | src/server | ServerScriptService.FishAHuman | Git (prévu) | dossier vide |
| Client | src/client | StarterPlayer.StarterPlayerScripts.FishAHuman | Git (prévu) | dossier vide |
| Configuration partagée | src/shared | ReplicatedStorage.FishAHuman | Git (prévu) | dossier vide |
| Monde et modèles | hors mapping | Workspace | Studio | non géré, conservé |
| Tests | tests/ | sans objet | Git | dossier vide |

## Reproduire les contrôles
- `bash scripts/verifier.sh` : vérifie les dossiers du mapping, compile `default.project.json` vers un dossier temporaire et lance `git diff --check`. Dernier résultat : OK (2026-12-20).
- Mapping limité aux sous-dossiers FishAHuman, sans script de démarrage ; les services restent propriété de Studio.
- Synchronisation active (non testée) : `rojo serve`, puis connecter un seul plugin Rojo dans Studio ; arrêt avec Ctrl+C.
- Écarts : deux plugins Rojo (7.6.1 et 7.7.1) ; CLI épinglée en 7.6.1 via aftman.toml ; aucun linter Luau installé ; pas de workflow GitHub.
