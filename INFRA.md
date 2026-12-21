# Infrastructure · inventaire vivant (mis à jour 2026-12-21)

## Connexions
| Élément | Valeur | Remarque |
|---|---|---|
| Dépôt | C:\Users\laper\Documents\GitHub\Fish-a-Humain, branche locale p01-rebase | GitHub kartaai/Fish-a-Humain ; rien de poussé depuis P1 |
| Place | C:\AI\FishAHuman_Place1.rbxl, PlaceId 0 (non publiée) | hors Git ; sauvegarde via save_place ; copies datées dans C:\AI\ |
| Studio | outils mcp__Roblox_Studio__*, lecture et écriture vérifiées | id de session : list_roblox_studios |
| Blender | 5.2 (et 4.5), outils mcp__Blender__*, CLI -b -P | générateurs dans sources/ |
| Rojo | CLI 7.6.1 (aftman.toml) ; plugins 7.6.1 et 7.7.1 dans Studio | un seul plugin connecté à la fois |
| Hunyuan3D-2 | C:\AI\Hunyuan3D2_WinPortable, HY3D_ROOT | seulement pour de nouveaux assets sur demande |

## Carte (Git → Studio)
| Responsabilité | Git | Studio | Autorité |
|---|---|---|---|
| Serveur | src/server | ServerScriptService.FishAHuman | Git |
| Client | src/client | StarterPlayer.StarterPlayerScripts.FishAHuman | Git |
| Partagé et données générées | src/shared | ReplicatedStorage.FishAHuman (sauf Assets) | Git |
| Monde, terrain, Assets (PoissonBloc) | hors Git | Workspace, ReplicatedStorage.FishAHuman.Assets | Studio / place |
| Modèles Blender | sources/*.py | C:\AI\terrarium, C:\AI\maisons | scripts Git |

## Procédures
- Contrôle : `bash scripts/verifier.sh` (dossiers, build Rojo vers un dossier temporaire, `git diff --check`).
- Pousser et tester dans Studio, générer dans Blender : skills `.claude/skills/fah-studio` et `fah-blender`.
- Synchronisation continue : `rojo serve` + plugin Rojo (Connect). `$ignoreUnknownInstances` protège le monde et les Assets.
- Écarts : aucun linter Luau installé ; pas de workflow GitHub ; pas de test automatisé du jeu.
