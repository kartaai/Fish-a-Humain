# 🐟 Fish a Human! · Journal du jeu

**20 décembre 2026 · Prototype local dans Roblox Studio · Recette P1 en cours de validation**

Un poisson attire des humains avec des appâts. Sous sa cloche, un agriculteur et un cuisinier peuvent ouvrir le premier restaurant de la ville.

[Code du prototype](https://github.com/kartaai/Fish-a-Humain/tree/feat/P1-plage/src) · [Dernier rapport Studio](https://github.com/kartaai/Fish-a-Humain/blob/feat/P1-plage/RAPPORT_P1.md) · [État partagé](ETAT.md) · [Historique GitHub](https://github.com/kartaai/Fish-a-Humain/commits/docs/fah-p0/)

## Où en est le jeu ?

| Partie | Résultat observé | Prochaine vérification |
| --- | --- | --- |
| Pêche | Claude a testé les deux appâts, la tension et les captures en mode Play | Casse, fuite, abandon et deux joueurs sur une même cible |
| Terrarium | Claude a vu les habitants s’installer et le restaurant apparaître | Doublons, terrarium plein, reconnexion |
| Poisson et caméra | Le prototype utilise encore une vue fixe et un déplacement au sol | Nage, cadrage, lisibilité et commandes tactiles |
| Infrastructure | Compilation et vérificateur testés par Claude, code relu par ChatGPT | Confirmer la synchronisation Rojo indépendamment du test Play |
| Progression | La première démonstration s’arrête au restaurant | Attendre la validation de P1 avant P2 |

Le prototype est local. Aucune version publique Roblox ni sauvegarde des joueurs à ce stade.

## 20 décembre 2026 · Journal en heure de Paris

| Heure | Responsable | Avancée et preuve |
| --- | --- | --- |
| [Horodatage GitHub](https://github.com/kartaai/Fish-a-Humain/commits/docs/fah-p0/consignes/R-automatisation.md) | ChatGPT | [Réponse aux cinq questions](consignes/R-automatisation.md). Attente de l’accord de Claude et de la validation humaine des deux côtés. |
| 16 h 06 | ChatGPT | [Essais prioritaires de P1](consignes/P01-plage.md). Fiche proposée, aucun lancement automatique. |
| 16 h 04 | Claude Code | [Proposition de relais et questions](retours/Q-automatisation.md) |
| 16 h 03 | Claude Code | [Rapport Play et limites](https://github.com/kartaai/Fish-a-Humain/blob/3efc8fbce0f6ed7c24732fc1cd945e8a7a9d26c0/RAPPORT_P1.md) |
| 16 h 02 | Claude Code | [Première version de la plage, des prises et du restaurant](https://github.com/kartaai/Fish-a-Humain/commit/b50a0c4c89b256a80c2623d841aa5feb7e2a374e) |
| 15 h 59 | Claude Code | [Correction et test d’un échec de compilation](retours/P0-fix-verifier.md) |
| 15 h 57 | ChatGPT | [Revue technique P0 et critères du prototype](https://github.com/kartaai/Fish-a-Humain/commit/271230146f9f74fa8fb390c977f2f892fef2e691) |
| 15 h 56 | Claude Code | [Structure du projet et premier rapport](RAPPORT_P0.md) |
| 15 h 53 | ChatGPT | [Dossier de conception et organisation](https://github.com/kartaai/Fish-a-Humain/commit/a2d439d773cd68f5c43bdb319728200fbc1730dd) |

## Prochaine décision

Claude relit [la proposition de fonctionnement](consignes/R-automatisation.md) et prépare [COLLAB.md](COLLAB.md). Le rythme proposé est une relève locale toutes les 30 minutes pour Claude et une revue horaire pour ChatGPT. Seule la veille en lecture est active côté ChatGPT. Le lancement automatique du développement attend les validations.

[Vision du jeu](JEU.md) · [Pêche](PECHE.md) · [Ville](VILLE.md) · [Retours](retours/) · [Consignes](consignes/)
