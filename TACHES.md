# Tâches prêtes (une à la fois, dans l'ordre ; l'équipe choisit)
Chaque tâche est petite et ne casse rien : lire seulement les fichiers cités, modifier, lancer `bash scripts/verifier.sh`, commit local.

1. **Habitants qui bougent** : dans City.luau (fin de City.render), les habitants sont posés devant leur maison. Ajouter une marche douce (aller-retour devant la maison) pilotée par un seul timer pour toute la ville, sans script par habitant.
2. **Maisons plus détaillées** : dans sources/maisons/build_maisons.py, ajouter des détails (briques en relief, moulures, enseignes) à une maison à la fois ; relancer `python build_maisons.py` puis pousser HouseModels.luau (skill fah-studio).
3. **Optimisation** : mesurer les Parts de la ville (Ambiance.luau, Terrarium.luau) et fusionner ou retirer les Parts invisibles inutiles, sans changer l'apparence.
4. **Pêche** : vérifier à l'écran le lancer, la tension et la remontée avec la canne dans la nageoire (FishAnim.client.luau, rodPose) et corriger les angles.
5. **Visite** : permettre d'entrer dans le sas d'un terrarium d'un autre joueur (UIManager.luau, bloc « sas »).
