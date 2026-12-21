# Fish a Human! (Roblox, Luau)
Réponds en français, très court. Un poisson pêche des humains, qui peuplent une ville sous cloche (terrarium).
Code : src/server, src/client, src/shared. Ville (places, maisons, bâtiments) : src/server/Services/City.luau. Pêche : src/server/Main.server.luau. Générateurs Blender : sources/. Carte du code : CARTE.md. État : ETAT.md. Tâches : TACHES.md. Règles complètes et procédures Studio/Blender : REGLES.md et .claude/skills (à lire seulement si besoin).

Règles : conserve l'existant (modèles, textures, fonctionnalités, sauvegardes) ; un petit changement à la fois, en réutilisant les scripts existants ; aucune suppression sans grep des usages ; ne pousse rien (Git, Roblox) sans consigne ; pas de nouvelle phase sans accord. Après chaque modification : `bash scripts/verifier.sh`. Ne dis « fini » que si c'est vérifié. Compte rendu de 3 lignes maximum.
Tâche prête n°1 (détail dans TACHES.md) : faire marcher doucement les habitants devant leur maison (City.luau), avec un seul timer pour toute la ville.
