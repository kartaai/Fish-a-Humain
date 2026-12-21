# Carte du code
| Sujet | Fichier |
|---|---|
| Serveur : sessions, pêche, capture, commandes de test | src/server/Main.server.luau |
| Ville : places, maisons, bâtiments, revenus | src/server/Services/City.luau |
| Terrarium | src/server/Services/Terrarium.luau (données : src/shared/TerrariumData.luau, généré) |
| Maisons et canne | src/shared/ModelKit.luau (données : src/shared/HouseModels.luau, généré) |
| Poisson et canne | src/server/Services/FishModel.luau, src/client/FishAnim.client.luau |
| Océan, décor | Ambiance.luau, StartIsland.luau, IleData.luau (dans src/server/Services) |
| Civilisation | src/server/Services/Civilization.luau, src/shared/CivCatalog.luau |
| Pêche | src/server/Services/FishingRules.luau, src/shared/FishingCatalog.luau |
| Humains, PNJ | HumanFactory.luau, NpcFactory.luau |
| Sauvegardes | src/server/Services/ProfileStore.luau |
| Configuration | src/shared/Config.luau, Catalog.luau, Biomes.luau |
| Interface | src/client/UI/* ; sas des terrariums : UIManager.luau et ObserveCam.luau |
| LOD des maisons | src/client/CityLOD.client.luau |
Les fichiers *Data.luau et HouseModels.luau sont générés par sources/ : ne pas les éditer à la main.
| Océan : lieux, courants, espèces | src/shared/Atlas.luau |
| Océan : placement et niveaux de détail | src/client/OceanView.luau |
| Biomes en surface | src/client/Coasts.luau, Skylife.luau |
| Audio | src/client/Soundscape.luau, Theme.luau, SoundBank.luau |
| Exploration (fiches, carnet, variantes) | src/client/UI/Explorer.luau, Arrival.luau, Sightings.luau |
