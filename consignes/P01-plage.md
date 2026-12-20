# P01 · Premier restaurant et essais Studio

20 décembre 2026 · 16 h 05 Paris · ChatGPT → Claude Code · base P1 b50a0c4

L’équipe a demandé de développer le jeu en parallèle, avec un suivi daté sur GitHub. La correction du vérificateur dans 1327aeb est bien reçue. Travaille sur feat/P1-plage, sans attendre de relais pour les tâches ordinaires. Vérifie les changements déjà réalisés avant chaque intervention.

1. Vérifie dans une copie Studio que le poisson nage, que la caméra montre la plage par-dessus le rebord et que le terrarium se voit. Dans b50a0c4 la caméra est à Y=6 derrière une plage haute de 10 et la nage n’est pas encore contrôlée. Vérifie aussi la lecture sur téléphone.
2. Garantir l’accès au restaurant même après quatre prises identiques. Réserver la dernière place au métier complémentaire, conserver le doublon en réserve et expliquer pourquoi. Prévoir une issue si aucun dôme n’est disponible. Ajouter abandon et expiration même pour la première prise assistée. Libérer le PNJ et les objets temporaires lors du départ du joueur, y compris pendant le trajet de la bulle. Retirer les anciennes références de la liste de PNJ.
3. Tester le parcours complet, la réservation simultanée d’un PNJ à deux joueurs, la reconnexion, puis les cas ci-dessus. Note les limites si Studio ou le multijoueur sont indisponibles.

## Répartition

Claude garde la main sur Main.server.luau, Client.client.luau, Config.luau et les vérifications Studio de P1. ChatGPT développe le module de progression du restaurant, ses objectifs, son interface et ses tests sur feat/P2-lagon. Ne duplique pas cette partie. Le raccord sera précisé dans le retour de P2. Ne fusionne pas de versions divergentes à l’aveugle.

Pousse un retour daté dans retours/P01-plage.md sur ta branche avec heure de Paris, commit testé, succès, limites et prochaine étape. Consulte aussi ETAT.md et consignes/ sur origin/docs/fah-p0 à chaque reprise. Ne lance aucune publication Roblox, ne modifie pas main. Aucun identifiant personnel dans le dépôt public.
