---
name: fah-blender
description: Fish a Human — régénérer les modèles Blender (terrarium, galaxie de parcelles, maisons V3, canne) et les données Luau associées. À utiliser pour modifier la forme des terrariums, des maisons par métier ou de la canne.
---

# Générateurs Blender → Roblox

Aucun envoi d’asset vers Roblox (place non publiée) : les modèles sont des **Parts** décrites par des données Luau générées. Le script Python est la source ; ne pas éditer les `.luau` générés à la main.

| Objet | Script | Données générées | Rendu / fichiers |
|---|---|---|---|
| Terrarium (dôme, socle, 5 quartiers, 30 places, sas) | `sources/terrarium/build_terrarium.py` | `src/shared/TerrariumData.luau`, `terrarium_manifest.json` | `C:\AI\terrarium\` (.blend + rendus) |
| Position des 12 parcelles et des mondes | `sources/terrarium/placement_galaxie.py` | à recopier dans `Config.Plots` et `Biomes.luau` | — |
| Maisons V3 (6 métiers × 3 âges) et canne | `sources/maisons/build_maisons.py` | `src/shared/HouseModels.luau` | `C:\AI\maisons\` (.blend, .fbx, rendus age1/2/3, canne) |

Commandes (depuis le dossier du script) :
- Valider + écrire les données Luau : `python build_maisons.py` / `python build_terrarium.py` (le script s’arrête avec « PLAN INVALIDE » ou « HORS LOT » si une pièce déborde).
- Construire dans Blender et rendre : `"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -P build_maisons.py`. Regarder les PNG (`Read`) avant de conclure.
- Blender interactif : outils `mcp__Blender__*` (Blender ouvert avec l’add-on MCP).

Conventions : repère Roblox dans les scripts (X droite, Y haut, Z vers la rue), lot de 8 studs, formes B/C/S/W, `d=1` = accessoire masqué au loin (LOD). Style : blocky low poly cartoon, arêtes légèrement arrondies. Squelette de la canne : os Root, Low, Mid, Tip, Line, Reel, Crank = articulations RodRoot/RodMid/RodTip/RodCrank animées par `client/FishAnim.client.luau`.

Après régénération : pousser le `.luau` dans Studio (skill fah-studio), tester en jeu (`FAHTest:Invoke("catch", "<Job>")`), sauvegarder, `bash scripts/verifier.sh`.
