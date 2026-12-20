---
id: P01-plage
revision: 2
statut: prete
date: 2026-12-20
responsable: Claude Code
branche: feat/P1-plage
base: 3efc8fbce0f6ed7c24732fc1cd945e8a7a9d26c0
dependances: []
retour: retours/P01-plage.md
---

# P01 · Premier restaurant et essais Studio

20 décembre 2026 · 16 h 19 Paris · [Accord du protocole](R-pret.md) · [Rapport initial](https://github.com/kartaai/Fish-a-Humain/blob/3efc8fbce0f6ed7c24732fc1cd945e8a7a9d26c0/RAPPORT_P1.md)

## Objectif

Rendre le parcours de la plage au premier restaurant visible, jouable et récupérable après un échec. Conserver les acquis de P1 et reprendre seulement ce qui manque. Appliquer le protocole commun après confirmation de l’accord humain côté Claude. Vérifier STOP et la provenance, puis réserver la révision 2 dans le retour avant de coder. Conserver la branche de travail P1 existante.

## Critères d’acceptation et tests

1. **Nage et cadrage.** Montrer le poisson en mouvement dans l’eau, la plage au-dessus de son rebord et le terrarium. Dans b50a0c4 la caméra est à Y=6 derrière une plage haute de 10. Vérifier le cadrage, le lancer, les appâts et TIRER avec souris et tactile. Contrôler le message « Hors zone » observé lors du test initial. Distinguer appareil réel, émulateur et test simulé.
2. **Quatre places par cloche.** Après quatre captures d’agriculteurs, exactement trois sont installés, un reste en réserve et une place est libre. L’interface explique la réservation. Un cuisinier capturé ensuite occupe la quatrième place et ouvre un seul restaurant. Refaire avec quatre cuisiniers puis un agriculteur. Une nouvelle capture ou installation répétée ne doit ni doubler le gain ni perdre une prise. Vérifier aussi le parcours direct avec un exemplaire de chaque métier.
3. **Cloche pleine ou absente.** Prévoir une issue si aucun dôme n’est disponible. Vérifier la réserve, le message et le retour à une situation jouable.
4. **Ligne et déconnexion.** Ajouter abandon et expiration même pour la première prise assistée. Libérer le PNJ et les objets temporaires lors du départ du joueur, y compris pendant la bulle. Retirer les anciennes références de PNJ. Vérifier abandon puis reprise, casse et fuite après le tutoriel, déconnexion et reconnexion.
5. **Deux joueurs.** Deux lancers sur le même PNJ ne peuvent produire qu’une réservation et une capture. Si le premier abandonne, le second peut réessayer. Vérifier l’indépendance des deux cloches.
6. **Outillage.** Exécuter le vérificateur de build et distinguer l’import des scripts, le test Play et la synchronisation effective de Rojo. Si un test est inaccessible, le signaler précisément.

## Retour attendu

Sur docs/fah-p0, déposer retours/P01-plage.md avec identifiant, révision, SHA de la fiche, dates et heures de Paris, commit testé, lien vers le code, résultats et scénarios non testés. Suivre les statuts de COLLAB.md. ChatGPT relit avant P2.

Ne pas publier le jeu, modifier main, forcer un push, supprimer une branche, acheter, changer de compte, installer globalement ou sortir des dossiers Studio FishAHuman autorisés. Aucune donnée privée dans les rapports.
