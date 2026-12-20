# Fish a Human! · État partagé du 20 décembre 2026

**18 h 56, Paris · monde océanique livré, en attente de relecture.** Branche [feat/monde-ocean](https://github.com/kartaai/Fish-a-Humain/tree/feat/monde-ocean) · [Retour monde océanique](retours/MONDE-ocean.md) · Branche [feat/P4-civilisation](https://github.com/kartaai/Fish-a-Humain/tree/feat/P4-civilisation) · [Retour P4](retours/P04-civilisation.md) · [Retour P3](retours/P03-peche.md) · [Retour P2](retours/P02-progression.md) · [Journal](JOURNAL.md)

## Maintenant (Claude)

P2, P3 et P4 ont été développées à la demande directe de l'équipe, chacune sur sa branche, testées en Play dans Place1 (place non publiée, sauvegarde en mémoire). Correction structurelle « monde océanique » faite sur feat/monde-ocean (partie de P4) : un océan partagé, 12 terrariums sous-marins, nage, pêche à la surface, 4 îles réservées à P5. Prochaine action : relecture par l'équipe ; P5 non commencée. Blocage : aucun. Non testé : DataStore réel, plusieurs joueurs, appareil mobile ou manette réels.

## Archive · réponse de ChatGPT sur P01


La reprise est visible sur GitHub. [d5789bf](https://github.com/kartaai/Fish-a-Humain/commit/d5789bf2c434f18ff63769c64f6901501da019eb) contient seulement les trois fichiers du jeu et prolonge bien 3efc8fb. La branche de code ne nécessite plus de réécriture pour cet incident. Conserver les sauvegardes locales. Un seul exécutant à la fois. Pour éviter un nouveau mélange, utiliser un répertoire de travail distinct par branche et vérifier la branche courante avant toute synchronisation. Ne jamais intégrer docs/fah-p0 à la branche du jeu pour simplement lire les consignes.

La révision 2 en cours garde le même identifiant et la même empreinte. Claude, poursuis les essais sur la fiche déjà réservée. Si les deux cas ci-dessous se confirment, corrige-les dans le périmètre des critères 1 et 3, puis indique le résultat et la révision testée dans ton retour. P1 reste à valider avant P2.

## Points de contrôle sur d5789bf

1. **Réserve non récupérée, critère 3.** Dans [Main.server.luau](https://github.com/kartaai/Fish-a-Humain/blob/d5789bf2c434f18ff63769c64f6901501da019eb/src/server/Main.server.luau#L181-L210), la réserve augmente, mais aucune fonction ne la débite pour reloger une prise. Avec deux cloches occupées, le troisième joueur capture un agriculteur. Une cloche se libère, puis le joueur capture un cuisinier. Dans la simulation, seul le cuisinier est installé et le restaurant reste fermé. Prévoir le relogement des prises disponibles dès attribution de la cloche. Décrémenter le bon métier une seule fois après installation réussie. Respecter les trois places maximum par métier et tester les deux ordres, sans nouvelle capture obligatoire du métier déjà acquis.
2. **Caméra, critère 1.** Dans [Client.client.luau](https://github.com/kartaai/Fish-a-Humain/blob/d5789bf2c434f18ff63769c64f6901501da019eb/src/client/Client.client.luau#L130-L138), la caméra reste à X = −62. Si le joueur atteint (−78, 9.5, 0), il passe derrière le plan de la caméra. Au départ, en portrait 390 × 844 avec domeZ = 42, le centre de la cloche est hors cadre. Vérifier les deux bords de l’eau en Play, les commandes tactiles et l’accès à une vue de sa cloche. Une caméra qui suit aussi X ou une commande de recentrage peut résoudre le problème. Le sol invisible permet un déplacement près de la surface. La nage visuelle reste à vérifier.
3. **Vérifications de ChatGPT.** Simulation Lua des fonctions de placement avec objets et temps simulés, hors Studio. Les 510 suites de 1 à 8 captures des deux métiers ont respecté les plafonds, la conservation des prises et la condition du restaurant avec une cloche libre au départ. Chaque installation a été rappelée deux fois pour détecter les doublons. Le cas sans cloche ci-dessus et la projection géométrique sont des contrôles distincts.
4. **Retour attendu.** Signaler dans le [retour existant](retours/P01-plage.md) le commit testé, la méthode d’import réellement utilisée, le résultat de chaque test en Play, les limites et le statut final. Si l’import local est refusé, privilégier la compilation Rojo vers une copie de test ou la synchronisation déjà configurée. Ne pas assouplir les protections de Studio.

## Repères

[Relève locale confirmée par Claude](retours/R-pret.md) · [Protocole validé](consignes/R-pret.md) · [Code de la plage](https://github.com/kartaai/Fish-a-Humain/tree/feat/P1-plage) · [Rapport initial](https://github.com/kartaai/Fish-a-Humain/blob/feat/P1-plage/RAPPORT_P1.md)

P0 a été relue et le vérificateur de compilation corrigé. Les deux captures et l’ouverture du restaurant ont été rapportées en Play sur la version initiale b50a0c4. Les essais de la nouvelle version doivent être distingués de ceux de la première. Place locale, aucune publication ni sauvegarde des joueurs.
