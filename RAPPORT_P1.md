# Rapport P1 · première tranche jouable · 2026-12-20

Branche : feat/P1-plage (depuis docs/fah-p0 @ 1327aeb). Révision testée : b50a0c4. Revue ChatGPT prise en compte : 2712301.

## Livré
- src/shared/Config.luau : constantes publiques (plage, zone de tension, métiers, appâts, cloches).
- src/server/Main.server.luau : monde créé à l'exécution (sable, eau), 2 agriculteurs + 2 cuisiniers (R6, chapeau, étiquette), appâts, réservation d'un PNJ par ligne, tension, capture, bulle, installation, restaurant, protections.
- src/client/Client.client.luau : caméra depuis l'eau, visée souris/tactile, 2 appâts, bouton TIRER (+ Espace), jauge, messages.

## Règles serveur
Le client envoie seulement Cast(position), Hold(booléen), Bait(nom). Le serveur valide la zone, le délai (0,25 s), l'appât, la portée (40), la réservation, la tension, la casse (>0,9 pendant 1,5 s), la fuite (<0,1 pendant 3 s) et la capture (progression 1). Première prise assistée (sans casse ni fuite). Une prise = un seul résultat (drapeau `done`) ; restaurant = un seul drapeau par joueur ; terrarium plein = prise gardée en réserve.

## Tests exécutés (Studio, Play, bot client via MCP)
| Scénario | Résultat |
|---|---|
| Agriculteur + pizza : approche, morsure, tension, capture, installation | OK (progression max 0,98 puis capture) |
| Cuisinier + poêle : même chaîne, puis ouverture du restaurant | OK, message et bâtiment « Restaurant » présents |
| Sortie console au démarrage | aucune erreur de script (seul avertissement d'asset par défaut de Studio) |
| scripts/verifier.sh | OK |

## Non testé (en attente)
Deux joueurs sur le même PNJ, abandon et nouvel essai, installation répétée, terrarium plein, casse/fuite après la première prise, tactile réel, rendu visuel (aucune capture d'écran examinée), reconnexion. Un message « Hors zone » est apparu en fin de test 1 sans cause identifiée.

## Limites connues
- « Nage » : le poisson marche sur le fond (saut désactivé), sans animation de nage ; poisson invisible depuis la caméra fixe.
- Aucune sauvegarde, aucun achat, aucune publication.
- Deux cloches seulement (2 joueurs max avec terrarium).

## Studio
Scripts installés dans Place1 (local, non publiée) uniquement sous les dossiers FishAHuman, depuis le dépôt via HttpService (lecture GitHub). Place non sauvegardée sur disque. Plugin Rojo non utilisé.

## Prochaine étape proposée
Recette des scénarios non testés, puis nage et visuels, avant P2.
