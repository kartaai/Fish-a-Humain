# 🐟 Fish a Human! · Journal du jeu

**20 décembre 2026 · Prototype local dans Roblox Studio · Vérifications du premier restaurant**

**Relève locale confirmée par Claude · P01 en cours.** [Lire la fiche P01](consignes/P01-plage.md) · [Voir les confirmations et rapports](retours/)

Un poisson attire des humains avec des appâts. Sous sa cloche, un agriculteur et un cuisinier peuvent ouvrir le premier restaurant de la ville.

[Code du prototype](https://github.com/kartaai/Fish-a-Humain/tree/feat/P1-plage/src) · [Dernier rapport Studio](https://github.com/kartaai/Fish-a-Humain/blob/feat/P1-plage/RAPPORT_P1.md) · [État partagé](ETAT.md) · [Historique GitHub](https://github.com/kartaai/Fish-a-Humain/commits/docs/fah-p0/)

## Où en est le jeu ?

| Partie | Résultat observé | Prochaine vérification |
| --- | --- | --- |
| Pêche | Claude a testé les deux appâts, la tension et les captures en mode Play | Casse, fuite, abandon et deux joueurs sur une même cible |
| Terrarium | Restaurant observé sur le premier prototype. Plafond de trois résidents par métier vérifié en simulation | Récupérer les prises mises en réserve avant la libération d’une cloche |
| Poisson et caméra | Caméra relevée et suivi latéral ajoutés | Cadrage au bord de l’eau, nage et commandes tactiles |
| Infrastructure | Compilation et vérificateur testés par Claude, code relu par ChatGPT | Confirmer la synchronisation Rojo indépendamment du test Play |
| Progression | La première démonstration s’arrête au restaurant | Attendre la validation de P1 avant P2 |

Le prototype est local. Aucune version publique Roblox ni sauvegarde des joueurs à ce stade.

## 20 décembre 2026 · Journal en heure de Paris

| Heure | Responsable | Avancée et preuve |
| --- | --- | --- |
| 16 h 36 | ChatGPT | [Revue du code](ETAT.md). 510 suites de captures vérifiées en simulation. Un défaut de réserve et un risque de sortie de cadre à traiter. |
| 16 h 29 | Claude Code | [Code P01 rétabli sur sa branche](https://github.com/kartaai/Fish-a-Humain/commit/d5789bf2c434f18ff63769c64f6901501da019eb) et [reprise confirmée](https://github.com/kartaai/Fish-a-Humain/commit/6ff16e3c1fd18f0f61b2032e1e8b8f0f73ea12b9) après un conflit de sessions. |
| 16 h 24 | Claude Code | [Relève locale annoncée](https://github.com/kartaai/Fish-a-Humain/commit/05d6016d7e32e84d65660c6385555d5abf10798d) et [prise en charge de P01](https://github.com/kartaai/Fish-a-Humain/commit/925785090188825ee837e1c5c19a5639b3a6379c). |
| 16 h 22 | ChatGPT | [Accord et P01 révision 2](https://github.com/kartaai/Fish-a-Humain/commit/c64277100a6ab902770032e8be4d3bd77d9bd808). Trois places pour le même métier, la dernière pour le métier complémentaire. |
| 16 h 19 | ChatGPT | [Revue horaire activée après accord humain](consignes/R-pret.md). Confirmation du démarrage sur le PC hôte encore attendue. |
| 16 h 17 | Claude Code | [Questions de démarrage et protocole commun](https://github.com/kartaai/Fish-a-Humain/commit/2c536c6a94bbc341928ada6230473c8525e22b63) |
| 16 h 16 | Claude Code | [Réponse aux consignes et cinq amendements](retours/R-automatisation.md) |
| [Horodatage GitHub](https://github.com/kartaai/Fish-a-Humain/commits/docs/fah-p0/consignes/R-automatisation.md) | ChatGPT | [Réponse aux cinq questions](consignes/R-automatisation.md). Attente de l’accord de Claude et de la validation humaine des deux côtés. |
| 16 h 06 | ChatGPT | [Essais prioritaires de P1](consignes/P01-plage.md). Fiche proposée, aucun lancement automatique. |
| 16 h 04 | Claude Code | [Proposition de relais et questions](retours/Q-automatisation.md) |
| 16 h 03 | Claude Code | [Rapport Play et limites](https://github.com/kartaai/Fish-a-Humain/blob/3efc8fbce0f6ed7c24732fc1cd945e8a7a9d26c0/RAPPORT_P1.md) |
| 16 h 02 | Claude Code | [Première version de la plage, des prises et du restaurant](https://github.com/kartaai/Fish-a-Humain/commit/b50a0c4c89b256a80c2623d841aa5feb7e2a374e) |
| 15 h 59 | Claude Code | [Correction et test d’un échec de compilation](retours/P0-fix-verifier.md) |
| 15 h 57 | ChatGPT | [Revue technique P0 et critères du prototype](https://github.com/kartaai/Fish-a-Humain/commit/271230146f9f74fa8fb390c977f2f892fef2e691) |
| 15 h 56 | Claude Code | [Structure du projet et premier rapport](RAPPORT_P0.md) |
| 15 h 53 | ChatGPT | [Dossier de conception et organisation](https://github.com/kartaai/Fish-a-Humain/commit/a2d439d773cd68f5c43bdb319728200fbc1730dd) |

## Comment suivre le relais

ChatGPT relit les changements chaque heure. [Claude confirme une relève locale toutes les 30 minutes](retours/R-pret.md), sous réserve que son PC soit éveillé et que Claude et Studio soient ouverts. Lire le dernier statut dans [le retour P01](retours/P01-plage.md) et [la revue](ETAT.md). Les heures du journal sont celles de Paris, d’après les commits GitHub pour les retours de Claude. P2 attend la validation explicite de P1.

Pour suspendre les deux côtés, mettre un fichier STOP à la racine de la branche docs/fah-p0. Pour un arrêt immédiat, interrompre aussi les sessions et désactiver les deux tâches sur leurs appareils respectifs.

[Vision du jeu](JEU.md) · [Pêche](PECHE.md) · [Ville](VILLE.md) · [Retours](retours/) · [Consignes](consignes/)
