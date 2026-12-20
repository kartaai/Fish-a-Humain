# Historique court

## 2026-12-20 · D001 · P0
L’équipe souhaite d’abord installer l’infrastructure et organiser les informations pour Claude Code. La réalisation du jeu attend une prochaine demande. Le premier prompt de prototypage est remplacé pour cette session.

## 2026-12-20 · D002 · V01
La direction retenue associe pêche inversée stratégique et civilisation sous-marine autonome. Les chiffres, recettes et phases proposés restent ajustables.

## Format des prochaines entrées
AAAA-MM-JJ · Dnnn · repère · décision ou observation · raison · preuve ou chemin. Dater l’observation réelle le jour du contrôle. Si une décision change, citer celle qu’elle remplace. Pour dater le code, préférer git log -1 -- chemin ou git log -S 'symbole' -- chemin. Distinguer première idée, premier commit et premier test réussi.

## 2026-12-20 · D003 · P0
P0 exécutée localement : dépôt vierge et Place1 vierge (PlaceId 0), mapping Rojo limité à FishAHuman, build vérifié hors dépôt. Aucun commit, push ni modification de la place. Preuve : INFRA.md, scripts/verifier.sh.

## 2026-12-20 · D004 · P01
Fiabilisation de P1 sur feat/P1-fiabilisation (ae47e12) : cadrage CameraRig, compte à rebours, restaurant sur maisons construites ; réserve et expiration vérifiées en Play. Multijoueur réel non testé. Preuve : retours/P01-plage.md.

## 2026-12-20 · D005 · P2
P2 construite sur feat/P2-progression (71f6cba) à la demande directe de l'équipe : fiches, mutations, 6 métiers, 3 bâtiments, 30 places, économie, cannes, décor, HumanDex, sauvegarde versionnée avec repli mémoire. Décor sous-marin abandonné (règle : aucun asset). DataStore réel et 8 joueurs non testés. Preuve : retours/P02-progression.md.

## 2026-12-20 · D006 · P3
P3 construite sur feat/P3-peche-avancee (a2d7790) à la demande directe de l'équipe : 7 cannes à 5 statistiques, appâts avec attraction et préférences, 4 consommables, comportements par personnalité, taille et mutation, mini-jeu (résistance, fatigue, accélérations annoncées, notes S à C), niveau de pêcheur, statistiques, missions, profil v2 avec migration. Traction plafonnée pour que toute prise reste possible avec la canne de départ. DataStore réel et 8 joueurs non testés. Preuve : retours/P03-peche.md.

## 2026-12-20 · D008 · Monde océanique
Correction structurelle demandée par l'équipe, sur feat/monde-ocean (f3c14f7, 1b25205), partie de P4 : un seul océan Terrain partagé, nage native Roblox avec caméra standard, 12 parcelles en terrariums permanents sur le fond (attribuées au join, libérées au départ, ville liée au profil, profils intacts), pêche possible seulement à la surface dans la zone balisée devant la plage, système de pêche P1–P4 conservé, 4 îles réservées aux biomes de P5 (visibles, pêche verrouillée). Testé en Play à un joueur. Preuve : retours/MONDE-ocean.md.

## 2026-12-20 · D007 · P4
P4 construite sur feat/P4-civilisation (8b2d6ff) à la demande directe de l'équipe : 3 âges, travail automatique des habitants (efficacité, spécialité, expérience), 4 ressources + coquillages, 9 bâtiments à niveaux (dont les 3 de P2), 14 technologies, fabrication des appâts de P3, 5 événements temporaires, onglet CIVILISATION. Production agrégée par horodatage (LastTick), absence plafonnée à 8 h, profil v3 sans perte. DataStore réel et plusieurs joueurs non testés. Preuve : retours/P04-civilisation.md.

## 2026-12-20 · D009 · P5
P5 construite sur feat/P5-exploration (adda417, ecaf39e) à la demande directe de l'équipe : catalogue commun Biomes, 5 régions avec relief simple et 3 points de pêche chacune, 12 spécialisations, 5 secrets, 4 mutations régionales, progression d'exploration indépendante (découvertes, objectifs, complétion, succès, nage), carte, boussole, sprint, voyages après découverte, caméra d'observation, HumanDex filtré, profil v4 avec migration depuis v3. Testé en Play à un joueur ; rendu visuel de la caméra d'observation non vérifié (affichage Studio blanc). Preuve : retours/P05-exploration.md.
