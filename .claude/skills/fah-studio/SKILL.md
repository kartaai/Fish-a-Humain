---
name: fah-studio
description: Fish a Human — envoyer le code de src/ dans Roblox Studio (Place1), lancer un test en jeu, lire la console, prendre des captures, sauvegarder. À utiliser pour tout changement de scripts à voir ou tester dans Studio.
---

# Studio ↔ dépôt (Place1)

Prérequis : Studio ouvert sur `C:\AI\FishAHuman_Place1.rbxl` ; outils `mcp__Roblox_Studio__*` (id de session : `list_roblox_studios`). Instances : `ServerScriptService.FishAHuman` (Main + Services/*), `ReplicatedStorage.FishAHuman` (modules partagés), `StarterPlayer.StarterPlayerScripts.FishAHuman` (client, UI/*). `ReplicatedStorage.FishAHuman.Assets` (PoissonBloc…) n’existe que dans Studio : ne jamais le toucher.

## Méthode A — synchronisation continue (Rojo)
`rojo serve` depuis la racine du dépôt (en tâche de fond), puis dans Studio : plugin Rojo → Connect. Garde **un seul** plugin Rojo actif (7.6.1 ou 7.7.1). Chaque sauvegarde dans `src/` apparaît dans Studio ; les instances inconnues ne sont jamais supprimées. Si la connexion échoue, utiliser la méthode B. Arrêt : Ctrl+C (ou arrêter seulement le processus lancé).

## Méthode B — push par HTTP (testée, fiable)
1. Racine du dépôt : `python -m http.server 8765 --bind 127.0.0.1` en tâche de fond.
2. `execute_luau` (Edit) : `HttpService:GetAsync("http://localhost:8765/src/<chemin>", true)` (« localhost », pas 127.0.0.1) puis `.Source = src` sur l’instance cible ; créer le ModuleScript/LocalScript s’il n’existe pas (nouveau fichier de `src/`).
3. Arrêt du serveur (PowerShell) : `Get-CimInstance Win32_Process -Filter "Name like 'python%'" | Where-Object { $_.CommandLine -like '*http.server 8765*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }`.

## Tester
- `start_stop_play` (is_start true), attendre ~20 s le chargement. **Piège** : si Play démarre juste après un push, le serveur peut tourner sur d’anciennes sources → arrêter, relancer, et vérifier avec `Source:find("<marqueur>")` en Server.
- Console : `get_console_output` (bruit connu : DataStore non publié, `rbxassetid://203785492`). Captures : `screen_capture` Client avec `camera_position` / `look_at_position`.
- Crochet de test serveur : `game.ServerStorage.FAHTest:Invoke(cmd, a1, a2)` → `coins`, `catch <Job>` (Farmer, Cook, Architect, Worker, Optician, Scientist), `reload`, `xp`, `give`, `res`, `event`, `civ`, `age <1-3>`, `work`, `legacy`.
- Les clics simulés (`user_mouse_input`) tournent parfois la caméra au lieu de cliquer : viser avec `instance_path` ou les coordonnées lues dans `AbsolutePosition`.
- Après test : `start_stop_play` false, puis `save_place` (écrit `C:\AI\FishAHuman_Place1.rbxl`). Contrôle final : `bash scripts/verifier.sh`.

## Règles
Un seul état à la fois : ne pas laisser Play ouvert, ne pas laisser un serveur HTTP actif. Jamais de publication ni de `git push` sans consigne.
