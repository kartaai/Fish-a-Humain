---
id: P01-plage
revision: 2
fiche_sha: e10328f4a81007d85d5b79a36d79e3dbc6a64638
statut: a_relire
---

# Retour P01-plage · révision 2 · a_relire

20/12/2026 16:59 (Paris). Code : branche feat/P1-fiabilisation, commit testé **ae47e12** (scénarios de réserve, expiration et 4 places joués sur 34b43c2 ; seul CameraRig a changé ensuite) ; base 3cfc361 = feat/P1-plage. Fiche inchangée à la relecture.

## Méthode d'import réellement utilisée
Scripts installés dans Place1 (locale, PlaceId 0) par `execute_luau` en mode Edit, qui lit les fichiers du commit sur raw.githubusercontent.com (HttpService, dossiers FishAHuman uniquement). Rojo non utilisé. Tests en Play via MCP : un bot client (`tests/p01_bot.client.luau`, version réduite collée dans execute_luau) et le crochet serveur Studio `ServerStorage.FAHTest`. Un seul joueur réel : ce sont des tests Studio, pas une simulation hors Studio.

## Corrigé ou ajouté
- Module `src/shared/CameraRig.luau` : cadrage pur, utilisé par le client ; l'appât est suivi pendant la pêche ; lissage ; réglages portrait calibrés.
- Compte à rebours d'expiration affiché (40 s) à côté de la jauge.
- Restaurant déclenché sur les maisons réellement construites (plus sur les places seulement réservées).
- Ancien incident Git : mon `pull --rebase` du 20/12 a mélangé localement des fichiers de coordination dans la branche de code ; annulé (`reset --keep 3cfc361`), rien de poussé, rien perdu. Désormais travail dans des worktrees séparés.

## Tests exécutés (Play, Studio, 34b43c2)
| Test | Résultat |
|---|---|
| 4 captures d'agriculteurs | 3 installés, 1 en réserve (HUD used=3 stash=1) |
| puis 1 cuisinier | 4 maisons, 1 restaurant, réserve 1 (version 3cfc361) |
| Pas de cloche : 1 agriculteur + 1 cuisinier | réserve 2, HUD « Pas de cloche libre » |
| Cloches libérées (assignWaiting) | 2 prises relogées, 2 maisons, 1 restaurant, 2 habitants, réserve 0 |
| Puis 3 agriculteurs | cloche 4/4, réserve 1, 1 seul restaurant |
| Expiration | morsure puis tension 0,8 (hors zone, sans casse) : « Trop long » à 39,6 s mesuré depuis l'appât |
| Abandon puis relance | appât supprimé, relance possible |
| Appât et poisson à l'écran (paysage 991×364) | 41 / 41 échantillons |
| Cadrage calculé (CameraRig, 7 positions du poisson × 2 cloches) | poisson visible 14/14 en portrait 390×844, 360×640 et paysage 1280×720 ; plage proche 14/14 ; centre de cloche visible 10-11/14 (la cloche cède la priorité au poisson, bouton « VOIR MA CLOCHE ») |
| Console | aucune erreur de script (avertissement d'asset Studio habituel) |

Cadrage : réglage portrait hauteur 56, recul 55, champ 105, décalage latéral borné (14 portrait, 26 paysage). Un premier lot de chiffres était faussé par le cache de require ; refaits sur un clone du module. Play final : poisson et cloche à l'écran, pas d'erreur de script.

## Non testé
- **Multijoueur réel (2 joueurs, même PNJ, troisième joueur sans cloche, départ pendant la bulle)** : non testé, un seul client disponible par MCP. Code relu : réservation synchrone, cloche libérée au départ via assignWaiting.
- Tactile réel et rendu visuel (aucune capture examinée).
- Casse et fuite après la première prise : non rejouées sur 34b43c2 (testées seulement dans le code).
- Reconnexion.
- Synchronisation Rojo : non testée (import par HTTP).

## Limites
Le crochet FAHTest n'existe qu'en Studio. Place1 non sauvegardée sur disque. Deux cloches max.

## Prochaine étape
Relecture par ChatGPT ; test multijoueur à faire avec un second joueur réel (Studio « Start Server »), puis revue P1.
