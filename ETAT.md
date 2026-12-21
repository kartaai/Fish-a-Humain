# Fish a Human! · État du projet · 2026-12-21

Branche de travail locale `p01-rebase` (commits locaux, rien de poussé depuis P1). Place : `C:\AI\FishAHuman_Place1.rbxl` (locale, non publiée).

## Fait (phases P1 à P5.4)
- P1–P4 : plage, pêche (appâts, tension, capture), PNJ, ville sous cloche (30 places, 5 quartiers), métiers et bâtiments, progression, canne, civilisation (3 âges, ressources, technologies, événements).
- P5 : exploration (biomes Glace, Jungle, Métropole, Volcan), île de départ.
- P5.3 : 12 terrariums (dôme, socle, relief, place centrale, 5 quartiers, 30 emplacements, sas d’entrée) générés depuis Blender ; galaxie dispersée sans alignement dans un océan agrandi (`Config.Ocean`, `Config.Plots`), mondes secondaires déplacés (la plage de départ est inchangée et branchée) ; couloir de sas dégagé (Ambiance) ; entrée par le sas → vue intérieure (UIManager + ObserveCam), sortie animée.
- P5.4 : maisons V3 par métier (6 métiers × 3 âges) dans un seul Model « Ville », apparition animée, LOD client ; canne V3 tenue dans la nageoire (squelette Blender 7 os, 4 animations ; en jeu : articulations RodRoot/RodMid/RodTip/RodCrank animées par FishAnim), cachée sous l’eau.

## Prochaines étapes possibles (rien ne démarre sans consigne de l’équipe)
- Affiner les six maisons (briques en relief, moulures, enseignes, accessoires) et l’évolution des âges 2 et 3.
- Habitants qui circulent entre maisons, lieux de travail et espaces communs ; routes, lampadaires et bancs qui s’ajoutent au fil de la ville.
- Tester la canne en vraie pêche (lancer, tension, remontée) ; relier les os du poisson au squelette de la canne.
- Visiter la ville des autres joueurs ; test multijoueur à 12 ; vérification mobile.
- Publier la place (permet l’envoi de vrais MeshParts, d’animations et du DataStore). Décision de l’équipe.

## Carte du code
| Sujet | Fichier |
|---|---|
| Serveur : sessions, pêche, capture, commandes de test | src/server/Main.server.luau |
| Ville : places, maisons V3, bâtiments, revenus, rendu | src/server/Services/City.luau |
| Terrarium (Parts, terrain, sas) | src/server/Services/Terrarium.luau ← src/shared/TerrariumData.luau (généré) |
| Maisons et canne (kit commun) | src/shared/ModelKit.luau ← src/shared/HouseModels.luau (généré) |
| Poisson du joueur et canne | src/server/Services/FishModel.luau, client/FishAnim.client.luau |
| Océan, décor, récifs, particules | src/server/Services/Ambiance.luau, StartIsland.luau, IleData.luau |
| Civilisation (âges, technologies, événements) | src/server/Services/Civilization.luau, shared/CivCatalog.luau |
| Règles de pêche, difficulté | src/server/Services/FishingRules.luau, shared/FishingCatalog.luau |
| Humains, PNJ | HumanFactory.luau, NpcFactory.luau |
| Profil, sauvegardes (DataStore) | src/server/Services/ProfileStore.luau |
| Progression, exploration | Progression.luau, Exploration.luau, shared/Biomes.luau |
| Configuration (océan, parcelles, métiers, appâts) | src/shared/Config.luau |
| Catalogue (quartiers, bâtiments, décors, places) | src/shared/Catalog.luau |
| Interface | src/client/UI/* (UIManager, UIScreens…), Interface.client.luau |
| Caméra d’observation et entrée du sas | src/client/UI/ObserveCam.luau, UIManager.luau (bloc « sas ») |
| LOD des maisons | src/client/CityLOD.client.luau |
| Générateurs Blender | sources/terrarium/*.py, sources/maisons/build_maisons.py |

## Tests
Crochet Studio uniquement : `ServerStorage.FAHTest` (BindableFunction, commandes `coins`, `catch <Job>`, `reload`, `xp`, `give`, `res`, `event`, `civ`, `age`, `work`, `legacy`). Bot client : tests/p01_bot.client.luau. Aucun test automatisé hors Studio ; `bash scripts/verifier.sh` vérifie seulement le build et le diff.

## Limites connues
DataStore indisponible tant que la place n’est pas publiée (sauvegarde en mémoire en test) ; avertissement `rbxassetid://203785492` sans effet ; dôme de verre traversant l’intérieur du tube du sas ; herbe du Terrain des collines un peu hérissée.
