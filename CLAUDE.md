# Fish a Human! · Guide permanent de Claude Code

L’équipe dirige le jeu. Réponds en français, avec des chemins précis et des résultats vérifiables. Nomme les symboles Luau en anglais selon les conventions du dépôt.

## La promesse
Un poisson observe les humains depuis l’eau, lance un appât sur terre, le déplace pour séduire un PNJ précis puis dose la tension de sa ligne. Sa prise rejoint une ville miniature sous cloche. Les métiers se combinent, les habitants inventent des choses et finissent par tenter de pêcher leur pêcheur. Préserve ce lien entre pêche et civilisation.

## Commencer en moins d’une minute
Pour une demande de travail, lis le début de ETAT.md puis la seule rubrique utile ci-dessous. Pour une question simple, réponds directement si possible. Ne relis jamais le prompt d’installation par défaut. Aucun import automatique des fiches.

| Besoin | Fichier à la racine | Repère |
|---|---|---|
| Où en est-on, prochaine action, blocage | ETAT.md | Maintenant |
| GitHub, Place1, MCP, Rojo, tests, chemins réels | INFRA.md | Connexions, Carte |
| Date, raison d’un choix, historique | JOURNAL.md | chercher l’identifiant ou la date |
| Vision, tutoriel, style, phases | JEU.md | V01, V02, P0–P4 |
| Appâts, PNJ, lancer, tension, capture | PECHE.md | F01–F05 |
| Terrarium, métiers, revenus, révolte | VILLE.md | C01–C05 |
| Données, sécurité, multijoueur, contrôle qualité | TECH.md | T01–T04 |

## Règles de travail
- **Règle fondamentale (équipe, 2026-12-20) : aucun asset visuel.** Ne crée ni décors, ni modèles 3D, ni textures, ni environnements stylisés : l’équipe les fera avec Meshy. Travaille uniquement les fonctionnalités des phases P, pour qu’elles marchent sans bug. Les formes neutres strictement nécessaires au gameplay restent permises.
- La dernière consigne de l’équipe détermine la tâche. Une idée du catalogue ne déclenche aucun développement. P0 ne crée aucun gameplay.
- Pour chercher un symbole, utilise d’abord la carte des chemins puis une recherche ciblée. Évite les dumps Studio, le dépôt entier, les dépendances, les binaires et les journaux complets.
- Avant modification, vérifie la cible, la propriété du fichier ou de l’instance et le diff en cours. Préserve le travail existant. Ne publie rien et ne pousse rien sans consigne explicite.
- Après une modification, vérifie le résultat, actualise seulement les repères touchés et résume ce qui a changé, ce qui a été testé et ce qui reste incertain. Date les décisions durables. N’invente aucun test.
