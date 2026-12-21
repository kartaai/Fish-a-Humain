# Fish a Human! · Contexte complet pour ChatGPT (généré le 2026-12-21)

Jeu Roblox en Luau. Dépôt : C:\Users\laper\Documents\GitHub\Fish-a-Humain (branche locale p01-rebase). Place Studio : C:\AI\FishAHuman_Place1.rbxl (non publiée). Réponds en français.


---
## Fichier CLAUDE.md

Réponds en français, très court. Un poisson pêche des humains, qui peuplent une ville sous cloche (terrarium).
Code : src/server, src/client, src/shared. Ville (places, maisons, bâtiments) : src/server/Services/City.luau. Pêche : src/server/Main.server.luau. Générateurs Blender : sources/. Carte du code : CARTE.md. État : ETAT.md. Tâches : TACHES.md. Règles complètes et procédures Studio/Blender : REGLES.md et .claude/skills (à lire seulement si besoin).

Règles : conserve l'existant (modèles, textures, fonctionnalités, sauvegardes) ; un petit changement à la fois, en réutilisant les scripts existants ; aucune suppression sans grep des usages ; ne pousse rien (Git, Roblox) sans consigne ; pas de nouvelle phase sans accord. Après chaque modification : `bash scripts/verifier.sh`. Ne dis « fini » que si c'est vérifié. Compte rendu de 3 lignes maximum.
Tâche prête n°1 (détail dans TACHES.md) : faire marcher doucement les habitants devant leur maison (City.luau), avec un seul timer pour toute la ville.

---
## Fichier REGLES.md


L’équipe dirige le jeu. Réponds en français, avec des chemins précis et des résultats vérifiables. Nomme les symboles Luau en anglais selon les conventions du dépôt. Comptes rendus finaux très courts.

## La promesse
Un poisson observe les humains depuis l’eau, lance un appât sur terre, le déplace pour séduire un PNJ précis puis dose la tension de sa ligne. Sa prise rejoint une ville miniature sous cloche (terrarium). Les métiers se combinent, les habitants inventent des choses et finissent par tenter de pêcher leur pêcheur. Préserve ce lien entre pêche et civilisation.

## Commencer en moins d’une minute
Lis ETAT.md (où en est-on, carte du code, prochaines étapes). Pour voir le travail apparaître en direct dans Studio : `rojo serve` (voir le skill fah-studio). Pour une question simple, réponds directement. Les skills du projet (`.claude/skills/`) donnent les procédures : **fah-studio** (pousser du code dans Studio, tester, sauvegarder) et **fah-blender** (générateurs Blender → Roblox). Les fiches de conception sont à la racine, à n’ouvrir que si utile :

| Besoin | Fichier | Repère |
|---|---|---|
| Où en est-on, carte du code, prochaine action | ETAT.md | tout le fichier |
| Chemins réels, Studio, Rojo, Blender, sauvegardes | INFRA.md | Carte, Procédures |
| Date, raison d’un choix | JOURNAL.md | chercher l’identifiant ou la date |
| Vision, tutoriel, style, phases | JEU.md | V01, V02, P0–P4 |
| Appâts, PNJ, lancer, tension, capture | PECHE.md | F01–F05 |
| Terrarium, métiers, revenus, révolte | VILLE.md | C01–C05 |
| Données, sécurité, multijoueur, qualité | TECH.md | T01–T04 |

## RÈGLES PERMANENTES (consigne de l’équipe, toujours valables)
- Travaille directement dans Blender et Roblox Studio.
- CONSERVE les modèles 3D, textures, animations et éléments visuels existants. Ne les refais pas et ne les modifie pas sans nécessité technique.
- Priorité : optimiser et compresser le jeu existant (scripts, ressources, performances, mémoire, chargements, organisation). Réutilise les systèmes et scripts déjà développés.
- Évite les longues analyses, explications et documentations inutiles. Ne demande aucune validation intermédiaire. Évite les campagnes de tests massives.
- Préserve intégralement les fonctionnalités existantes (sauvegardes, pêche, métiers, bâtiments, P1 à P5). Sauvegarde durablement chaque modification.
- Ne déclare jamais une tâche terminée si elle n’est pas réellement implémentée. Signale honnêtement les blocages. Compte rendu final très court.
- Ne commence jamais une nouvelle phase sans autorisation. La dernière consigne de l’équipe détermine la tâche. Une idée du catalogue ne déclenche aucun développement.
- Objectif : un jeu plus léger, performant et propre, sans dégrader l’apparence ni supprimer de fonctionnalités. Le maximum d’effort va aux modifications réelles, pas aux explications.

## Règles de travail
- Cherche un symbole avec la carte de ETAT.md puis une recherche ciblée. Évite les dumps Studio, le dépôt entier, les binaires et les journaux complets.
- Avant modification, vérifie la cible, la propriété du fichier ou de l’instance et le diff en cours. Ne publie rien (Roblox) et ne pousse rien (Git) sans consigne explicite. Commits locaux seulement, avec le co-auteur demandé par l’environnement.
- Après modification : `bash scripts/verifier.sh` (build Rojo + diff --check), test en jeu si le comportement change, mise à jour des repères touchés dans ETAT.md. N’invente aucun test ; dis ce qui a été testé et ce qui reste incertain.
- Date les décisions durables dans JOURNAL.md (format en bas du fichier).

## Garde-fous : ne rien casser
- Avant tout gros changement (plus d’un fichier, ou un système central : Main, City, ProfileStore, Civilization), vérifie `git status` ; si du travail n’est pas commité, fais d’abord un commit local propre pour pouvoir revenir en arrière.
- Un changement à la fois, petit et ciblé : pas de réécriture complète d’un fichier existant sans nécessité. Aucune suppression de fichier, d’instance Studio ou de donnée de sauvegarde sans contrôle préalable de ce qui s’y rattache (grep des usages).
- Le profil joueur (`ProfileStore`) est versionné : toute évolution de sa structure doit migrer les anciennes sauvegardes, jamais les invalider.
- Avant de dire « fini » : `bash scripts/verifier.sh` OK, puis test en jeu (Play dans Studio, console sans nouvelle erreur, la fonctionnalité touchée vue à l’écran). Ce qui n’a pas été testé est dit comme tel.
- Rojo ne supprime rien dans Studio (`$ignoreUnknownInstances` sur les trois dossiers FishAHuman) : le monde et `Assets` restent intacts.
- Honnêteté : ces règles réduisent le risque, elles ne le suppriment pas. Il n’existe pas de test automatisé du jeu ; seul le build est contrôlé automatiquement.

## Source de vérité (important)
- **Scripts** : Git (`src/`) fait foi. Studio ne les reçoit que par push (skill fah-studio) ou Rojo.
- **Monde, modèles, terrain, `ReplicatedStorage.FishAHuman.Assets` (PoissonBloc…)** : uniquement dans la place locale `C:\AI\FishAHuman_Place1.rbxl` (non publiée, PlaceId 0, **hors Git**). Ne jamais écraser la place ; sauvegarder dans Studio (`save_place`) après un changement ; en garder des copies datées dans `C:\AI\`.
- **Modèles Blender** : générés depuis `sources/*/*.py` (Git) ; `.blend`, FBX et rendus dans `C:\AI\terrarium\` et `C:\AI\maisons\`.
- L’envoi d’assets (meshes, animations) vers Roblox est bloqué tant que la place n’est pas publiée : on construit à partir de Parts générées depuis Blender (`TerrariumData`, `HouseModels`) et d’animations recalculées par code.

## Machine et outils
- Windows 11, shell Git Bash ou PowerShell. Roblox Studio ouvert sur Place1 (outils `mcp__Roblox_Studio__*`, identifiant de session via `list_roblox_studios`). Blender 5.2 ouvert pour les outils `mcp__Blender__*`, ou en ligne de commande : `"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -P <script.py>`.
- Rojo 7.6.1 (aftman.toml). Python 3 pour les générateurs. RTX 4060 8 Go, 16 Go de RAM.

## Assets 3D via Blender (seulement sur demande explicite)
Sans consigne de l’équipe, on ne fabrique aucun asset : on reste sur les fonctionnalités. Pour un nouvel asset du jeu (personnage, PNJ, poisson, objet) fait avec Blender, charge le skill global `blender-creature` (Hunyuan3D-2 local dans `C:\AI\Hunyuan3D2_WinPortable`, variable `HY3D_ROOT`) et suis son flux : référence recadrée, forme générée, nettoyage dans Blender (collection `COL_<Nom>`), rendus de contrôle, export FBX, import Studio. Règles : face avant vers −Y, 1 unité Blender = 1 stud, origine au centre du sol, 20 000 triangles max par maillage ; forme ratée → changer la graine ; dire honnêtement ce qui vient de l’IA. Licence Tencent Hunyuan Community à vérifier avant usage commercial. Les générateurs maison (terrarium, maisons, canne) sont décrits dans le skill fah-blender.

---
## Fichier ETAT.md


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

## Tests
Crochet Studio uniquement : `ServerStorage.FAHTest` (BindableFunction, commandes `coins`, `catch <Job>`, `reload`, `xp`, `give`, `res`, `event`, `civ`, `age`, `work`, `legacy`). Bot client : tests/p01_bot.client.luau. Aucun test automatisé hors Studio ; `bash scripts/verifier.sh` vérifie seulement le build et le diff.

## Limites connues
DataStore indisponible tant que la place n’est pas publiée (sauvegarde en mémoire en test) ; avertissement `rbxassetid://203785492` sans effet ; dôme de verre traversant l’intérieur du tube du sas ; herbe du Terrain des collines un peu hérissée.

---
## Fichier CARTE.md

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

---
## Fichier TACHES.md

Chaque tâche est petite et ne casse rien : lire seulement les fichiers cités, modifier, lancer `bash scripts/verifier.sh`, commit local.

1. **Habitants qui bougent** : dans City.luau (fin de City.render), les habitants sont posés devant leur maison. Ajouter une marche douce (aller-retour devant la maison) pilotée par un seul timer pour toute la ville, sans script par habitant.
2. **Maisons plus détaillées** : dans sources/maisons/build_maisons.py, ajouter des détails (briques en relief, moulures, enseignes) à une maison à la fois ; relancer `python build_maisons.py` puis pousser HouseModels.luau (skill fah-studio).
3. **Optimisation** : mesurer les Parts de la ville (Ambiance.luau, Terrarium.luau) et fusionner ou retirer les Parts invisibles inutiles, sans changer l'apparence.
4. **Pêche** : vérifier à l'écran le lancer, la tension et la remontée avec la canne dans la nageoire (FishAnim.client.luau, rodPose) et corriger les angles.
5. **Visite** : permettre d'entrer dans le sas d'un terrarium d'un autre joueur (UIManager.luau, bloc « sas »).

---
## Fichier INFRA.md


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
