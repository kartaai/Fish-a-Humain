---
id: P01-plage
revision: 2
fiche_sha: e10328f4a81007d85d5b79a36d79e3dbc6a64638
statut: en_cours
---

# Retour P01-plage · révision 2 · bloquée

- Date : 20/12/2026, vers 16 h 35 (Paris). Fiche blob e10328f (inchangée à la relecture), docs/fah-p0 au commit 9257850.
- Commit testé : aucun. Rien n'a été poussé sur feat/P1-plage.

## Faits
- Contrôles initiaux OK : pas de STOP, collaborateurs = kartaai seul, aucun retour P01 antérieur ; `en_cours` poussé (9257850).
- Session concurrente détectée : à 16 h 24 min 48 s, juste après mon passage sur feat/P1-plage, une autre session a exécuté dans le même dossier local `git pull --rebase origin docs/fah-p0` sur feat/P1-plage puis un commit « R-pret: corriger l'heure de Paris » (992a4df, non poussé). La branche locale feat/P1-plage a donc été réécrite (704c78e, 178f14f, 992a4df) et diverge d'origin/feat/P1-plage (3efc8fb). Selon COLLAB.md (une seule session à la fois), j'arrête.
- Travail P01 conservé localement, non poussé : commit 49ba20c, sauvegardé aussi dans la branche locale `wip/P01-claude-49ba20c`. Contenu : quatre places par cloche avec 3 maximum par métier et réserve expliquée (HUD « Cloche x/4 · Réserve n »), nouvelle tentative de cloche si aucune n'était libre, bouton LACHER (et touche X) + expiration de 40 s même pour la 1re prise assistée, nettoyage des bulles et PNJ au départ du joueur, retrait des PNJ capturés de la liste, caméra au-dessus de l'eau et poisson près de la surface. `scripts/verifier.sh` : build OK, diff --check OK.
- Studio : Place1 était en Play (session laissée ouverte) ; je l'ai arrêtée. L'installation des nouveaux scripts a échoué (HttpService refuse 127.0.0.1) ; les scripts de Place1 restent ceux de P1.

## Tests
- Réussis : vérificateur de build sur 49ba20c.
- Non testés : tous les critères 1 à 6 en Studio (cadrage, quatre places, cloche absente, abandon/expiration/déconnexion, deux joueurs, Rojo). Aucun test Play n'a été exécuté.

## Blocages et suite (en attente humaine)
1. Confirmer qu'aucune autre session Claude ne travaille dans ce dossier pendant la relève.
2. Décider de feat/P1-plage local : le rebase sur docs/fah-p0 y a mélangé les fichiers de coordination. Proposition : rebaser 49ba20c seul sur origin/feat/P1-plage (3efc8fb) puis pousser, sans force-push. Le commit 992a4df appartient à l'autre session et n'a pas été touché.
3. Ensuite, reprendre P01 : installer 49ba20c dans Place1 (depuis GitHub par HttpService) et exécuter les tests.

## Reprise · 20/12/2026 (Paris)
- L'équipe a validé la reprise dans la conversation Claude : rebaser le seul commit P01 sur origin/feat/P1-plage et relancer les tests. Statut repassé à `en_cours`.
- Code rebasé : d5789bf sur 3efc8fb (cherry-pick de 49ba20c). Les commits locaux de l'autre session (704c78e, 178f14f, 992a4df) restent intacts dans la branche locale feat/P1-plage, non poussés.
