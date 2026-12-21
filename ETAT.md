# Fish a Human! · État du projet · 2026-12-21

Branche `codex/ocean-p7`. Place locale non publiée dans `C:\AI\FishAHuman_Place1.rbxl`.

## Phase 7 (branche `codex/ocean-p7`)
- **7.1–7.4** Océan : 410 maillages Blender (`sources/ocean/*.py`, `bash sources/ocean/fab.sh <Nom>`), parterres regroupés, versions lointaines `_L`, 36 lieux remarquables et 9 courants dans `src/shared/Atlas.luau`. Placement : `OceanView.luau`. Lumière et nuit : `WaterLight.luau`. Courants et végétation : `Tides.luau`.
- **7.5–7.7** Biomes : côtes sculptées, une boutique par métier, véhicules (`Coasts.luau`) ; oiseaux, manchots, drones (`Skylife.luau`) ; faune (`Shoals.luau`). Tout est calculé côté client.
- **7.8** Niveaux 1/10/20/35, conditions, appâts, cannes, missions. Accès conservés pour les anciens joueurs.
- **7.9** Carte, fiches, carnet (25 animaux, 36 lieux, position vérifiée par le serveur), 24 variantes avec maison 3D, arrivée animée (`UI/Explorer.luau`, `UI/Arrival.luau`). Profil v7 (`Variants`, `Explore.Animals`, `Explore.Places`).
- **7.10** Mesuré dans Studio au réglage Équilibré : 60 images/s, environ 300 000 triangles et 480 à 600 appels de dessin. Mode adaptatif par défaut sur tactile.
- **7.11** `SoundBank.luau` (sons Pro Sound Effects du Creator Store), `Theme.luau` (thème original joué note à note), `Soundscape.luau` (gestionnaire central). Réglages : 7 volumes et réduction des sons intenses.
- Tests : `tests/p07_studio.luau` côté serveur. Attributs de test Studio : `workspace.FAHHour` (heure figée), `LocalPlayer.FAHOpen` (ex. `Exploration|Fiches|Ice`).
- À vérifier : 12 vrais joueurs, téléphone réel, DataStore publié, écoute humaine du mixage. Écran 3D blanc vu deux fois dans Studio avec moins de 1,4 Go de RAM libre, cause non confirmée.

## Phase 6
- Les six métiers partagent les pièces de `sources/humans/Humains.blend`. Le serveur conserve le prénom et le SkinId de chaque habitant. Les huit raretés et huit mutations de base donnent 384 cases dans le HumanDex. Les mutations régionales historiques sont conservées à part.
- Le serveur tire les traits à l’apparition. Les bonus de chance modifient l’attraction des humains déjà présents. Le ver arc-en-ciel peut ajouter une mutation à la capture. Les effets de pêche, les maisons et les portraits utilisent les réglages graphiques locaux.
- La collection reste privée par défaut. Les prises mythiques, divines et secrètes sont verrouillées à la capture. Trois favoris peuvent être exposés dans la ville.
- Le profil v5 reprend les étoiles v4 en Commun, Rare, Épique et Légendaire. Quand il ne reste qu’une entrée historique, sa date et son nombre exact de captures ne sont pas connus.
- Dans Studio en mode Play, exécuter `tests/p06_studio.luau` côté serveur pour contrôler la migration, les 384 multiplicateurs et la confidentialité sur des profils fictifs. L’essai local de 12 villes et 360 habitants a utilisé un seul client. Le test à 12 joueurs, le test sur téléphone et le DataStore publié restent à vérifier.

## Fait (phases P1 à P5.5)
- P1–P4 : plage, pêche (appâts, tension, capture), PNJ, ville sous cloche (30 places, 5 quartiers), métiers et bâtiments, progression, canne, civilisation (3 âges, ressources, technologies, événements).
- P5 : exploration (biomes Glace, Jungle, Métropole, Volcan), île de départ.
- P5.3 : 12 terrariums (dôme, socle, relief, place centrale, 5 quartiers, 30 emplacements, sas d’entrée) générés depuis Blender ; galaxie dispersée sans alignement dans un océan agrandi (`Config.Ocean`, `Config.Plots`), mondes secondaires déplacés (la plage de départ est inchangée et branchée) ; couloir de sas dégagé (Ambiance) ; entrée par le sas → vue intérieure (UIManager + ObserveCam), sortie animée.
- P5.4 : maisons V3 par métier (6 métiers × 3 âges) dans un seul Model « Ville », apparition animée, LOD client ; canne V3 tenue dans la nageoire (squelette Blender 7 os, 4 animations ; en jeu : articulations RodRoot/RodMid/RodTip/RodCrank animées par FishAnim), cachée sous l’eau.

- Animation du poisson : nage et sprint progressifs, virages avec roulis, bulles 3D locales et sillage de surface ; les anciens VFX de fumée de l'avatar sont désactivés (FishAnim).
- P5.5 : HUD compact et menu latéral, inventaire, HumanDex, menus et paramètres locaux, carte, jauge de pêche et fiche de capture ; marqueurs contextuels centralisés (proximité, regard, occlusion, limite et réglage). Les actions utilisent les requêtes serveur existantes.

## Prochaines étapes possibles (rien ne démarre sans consigne de l’équipe)
- Tester la canne en vraie pêche (lancer, tension, remontée) ; relier les os du poisson au squelette de la canne.
- Visiter la ville des autres joueurs ; test multijoueur à 12 ; vérification mobile.
- Publier la place (permet l’envoi de vrais MeshParts, d’animations et du DataStore). Décision de l’équipe.

## Tests
Crochet Studio uniquement : `ServerStorage.FAHTest` (BindableFunction, commandes `coins`, `catch <Job>`, `reload`, `xp`, `give`, `res`, `event`, `civ`, `age`, `work`, `legacy`). Bot client : tests/p01_bot.client.luau. Aucun test automatisé hors Studio ; `bash scripts/verifier.sh` vérifie seulement le build et le diff.

## Limites connues
DataStore indisponible tant que la place n’est pas publiée (sauvegarde en mémoire en test) ; avertissement `rbxassetid://203785492` sans effet ; dôme de verre traversant l’intérieur du tube du sas ; herbe du Terrain des collines un peu hérissée.
