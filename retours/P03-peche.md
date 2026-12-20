# Retour P3 · Pêche avancée

Branche `feat/P3-peche-avancee`, commits c5700b4, 74f3007, 46518e8, a2d7790 (base P2 71f6cba). Installée dans Place1 et testée en Play le 2026-12-20.

## Systèmes ajoutés
- **Cannes** (`src/shared/FishingCatalog.luau`) : Bois et Renforcée (anciennes cannes 1 et 2), Pro, Carbone, Précision, Abyssale, Légende. Prix 0 à 6000 coquillages, niveau requis 1 à 20. Statistiques : Puissance (traction des costauds), Précision (largeur de zone verte), Vitesse (remontée), Chance (amélioration de rareté), Résistance (délai avant casse ou fuite). Achat, équipement et sauvegarde côté serveur.
- **Appâts** : les 6 appâts et leurs déblocages P2 sont conservés. Chacun a une attraction par métier, des préférences par personnalité et un petit bonus de rareté. Un appât verrouillé est refusé au choix et revérifié au lancer.
- **Consommables** : Appât doré (rareté +15 %), apaisant (combat adouci, refus impossible), ver arc-en-ciel (mutation 25 %), aimanté (morsure immédiate, portée ×1,6). Inventaire sauvegardé, consommé seulement à la morsure. Gagnés aux paliers ou achetés.
- **Comportements** (`src/server/Services/FishingRules.luau`) : calmes faciles, curieux mordent vite, méfiants hésitent, peuvent refuser et accélèrent souvent, costauds tirent fort. Taille, rareté et mutation augmentent la traction et la remontée nécessaire.
- **Mini-jeu** : phases Résistance (viser le trait central), Fatigue (remonter vite), accélérations annoncées 0,9 s à l'avance (RELÂCHE). Notes S PARFAIT, A, B, C selon le temps passé en zone et l'absence de zone rouge ; multiplicateur de récompense ×1 à ×1,6. Expiration, casse et fuite conservées.
- **Progression** (`src/server/Services/Progression.luau`) : niveau 1 à 50, XP par capture (rareté, mutation, note, nouvelle fiche), paliers avec coquillages et consommables, déblocages annoncés. Statistiques : captures, parfaites, séries, casses, fuites, refus, meilleure rareté et meilleur multiplicateur, prise la plus rapide, captures par métier.
- **Missions** : 3 à la fois, tirées parmi les métiers et appâts réellement débloqués (métier, nombre, prise parfaite, mutation, appât, rareté). Récompenses en coquillages et XP, remplacement pour 10 coquillages.
- **Sauvegarde** : profil Version 2. Migration v1 : canne 1-3 → cannes possédées et équipée, captures → statistiques et niveau (20 XP par capture, paliers versés). Ville, habitants, décor et HumanDex sont conservés.
- **Interface provisoire** : onglet PÊCHE (missions, cannes, consommables, statistiques), zone verte de la canne, texte de phase, rappel de l'appât spécial, niveau dans le bandeau. Le panneau se ferme au lancer.

## Tests en Play (Studio, Place1)
- Vraies prises avec le bot client : 5 captures, grades PARFAIT, montée aux niveaux 2-4, 4 missions accomplies, cadeaux de palier reçus.
- Agriculteur ★★★★ Géant Costaud Grand avec la canne en bois : casse avant correctif (traction trop forte), capturé en 18 s après plafonnement de la traction ; résistance, fatigue, alerte et accélération observées.
- Méfiant ★★★ : capturé au 1er essai.
- Forcer TIRER : casse (Breaks +1). Forcer LÂCHER : fuite (Escapes +1).
- Appât verrouillé refusé ; consommable et canne de niveau trop élevé refusés.
- Achat de la canne Carbone (niveau 6) puis équipement ; achat d'un apaisant ; apaisant consommé à la morsure (6 → 5).
- Appât doré lancé sur un Cuisinier : refus (stock non consommé, 5 → 5).
- Remplacement de mission : nouvelle mission, 10 coquillages débités.
- Migration d'un profil v1 (canne 2, 12 captures, habitant, quartier, restaurant) : v2, Renforcée équipée, niveau 3, consommables des paliers, ville intacte.
- Sauvegarde puis rechargement : niveau, XP, cannes, consommables, statistiques et missions identiques.
- Clics réels sur l'onglet PÊCHE et défilement ; capture d'écran de la jauge pendant un combat.
- Console : seulement l'avertissement d'asset connu 203785492 et DataStore indisponible (place non publiée).

## Limites
- DataStore réel non testé (place non publiée) : migration vérifiée en mémoire.
- Pas de test à plusieurs joueurs.
- L'appât doré attire tous les métiers débloqués, mais un méfiant peut toujours le refuser (sans perte).
- Équilibrage chiffré à affiner après essais humains (prix, XP, fréquence des accélérations).
- Interfaces provisoires ; étiquettes au-dessus des PNJ non visibles en capture d'écran (propriétés vérifiées).

## Pistes suivantes (non commencées)
Records par métier affichés dans le HumanDex, missions journalières avec renouvellement horaire, cannes améliorables par niveaux, fabrication de consommables par les métiers de la ville, classement entre joueurs.
