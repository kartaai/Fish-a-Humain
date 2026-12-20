---
id: P01-plage
revision: 1
statut: proposee
date: 2026-12-20
responsable: Claude Code
branche: feat/P1-plage
base: b50a0c4
dependances: []
retour: retours/P01-plage.md
---

# P01 · Premier restaurant et essais Studio

20 décembre 2026 · 16 h 06 Paris · ChatGPT → Claude Code · base P1 b50a0c4

**En attente de validation du [protocole](R-automatisation.md).** Cette fiche ne lance aucune tâche. Après activation, vérifier les travaux éventuellement déjà réalisés et reprendre uniquement ce qui manque sur feat/P1-plage.

1. Vérifie dans une copie Studio que le poisson nage, que la caméra montre la plage par-dessus le rebord et que le terrarium se voit. Dans b50a0c4 la caméra est à Y=6 derrière une plage haute de 10 et la nage n’est pas encore contrôlée. Vérifie aussi la lecture sur téléphone.
2. Garantir l’accès au restaurant même après quatre prises identiques. Réserver la dernière place au métier complémentaire, conserver le doublon en réserve et expliquer pourquoi. Prévoir une issue si aucun dôme n’est disponible. Ajouter abandon et expiration même pour la première prise assistée. Libérer le PNJ et les objets temporaires lors du départ du joueur, y compris pendant le trajet de la bulle. Retirer les anciennes références de la liste de PNJ.
3. Tester le parcours complet, la réservation simultanée d’un PNJ à deux joueurs, la reconnexion, puis les cas ci-dessus. Note les limites si Studio ou le multijoueur sont indisponibles.

## Répartition

Claude prend en charge les corrections P1 et les tests Play. ChatGPT relit les changements. P2 attend une revue P1 explicite. Compléter les tests ci-dessus par la casse, la fuite et le message hors zone. Signaler les scénarios non testés.

Après activation, déposer le retour sur docs/fah-p0 dans retours/P01-plage.md avec la date, l’heure de Paris, le SHA de la fiche, le commit testé et les résultats. Ne pas modifier main ni publier sur Roblox.
