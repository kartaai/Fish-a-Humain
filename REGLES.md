# Fish a Human! · Règles complètes (lues à la demande ; le résumé est dans CLAUDE.md)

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
