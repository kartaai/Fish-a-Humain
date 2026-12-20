# Retour P4 · Civilisations vivantes

Branche `feat/P4-civilisation` (base P3 a2d7790), commits c4c343d et 8b2d6ff. Installée dans Place1 et testée en Play le 2026-12-20.

## Fonctionnalités implémentées
- **Âges** (`src/shared/CivCatalog.luau`) : Village, Ville industrielle, Civilisation futuriste. Passage contrôlé par le serveur : ressources et coquillages, habitants actifs (8 puis 18), technologies précises. Chaque âge augmente le stockage (600, 3000, 15000) et ouvre bâtiments et technologies. Les 30 places et 5 quartiers sont inchangés.
- **Habitants autonomes** : tout habitant installé travaille selon son métier (agriculteur et cuisinier → nourriture, architecte et ouvrier → matériaux, opticien et scientifique → recherche). Efficacité = rareté (×1 à ×1,5) × mutation (×1 à ×1,25) × aptitude × expérience (+8 % par niveau, niveau 1 à 10 selon le temps travaillé). Un commun expérimenté égale un légendaire débutant. Spécialités : cuisinier accélère la fabrication, architecte réduit le coût des bâtiments, ouvrier produit un peu d'énergie, opticien allonge la visée à la pêche.
- **Ressources** : nourriture, matériaux, énergie, recherche, plus les coquillages existants. Production en jeu toutes les 15 s et pendant l'absence (8 h maximum), appliquée une seule fois grâce à l'horodatage `Civ.LastTick`, avancé à chaque calcul et à chaque sauvegarde. Calcul agrégé : un débit par ressource, aucune boucle par habitant et par image.
- **Bâtiments** (`src/server/Services/Civilization.luau`) : Restaurant, Chantier et Laboratoire optique conservent leurs règles P2 et gagnent 5 niveaux (+30 % de revenus par niveau). Nouveaux : Ferme et Atelier (âge 1), Centrale énergétique, Centre de recherche, Manufacture d'appâts (âge 2), Usine avancée (âge 3). Chacun a un âge requis, un coût croissant (×1,6 par niveau), 5 niveaux et ne fonctionne qu'avec un habitant du bon métier installé.
- **Technologies** : 14 (5 à l'âge 1, 5 à l'âge 2, 4 à l'âge 3), chacune avec un effet concret : production, coût des bâtiments, expérience, stockage, recettes, fabrication, et 3 effets directs sur la pêche (visée +6 m, ligne +0,5 s avant casse ou fuite, +5 % d'amélioration de rareté).
- **Fabrication d'appâts** : la Manufacture fabrique les consommables de P3 (apaisant, doré au niveau 1 ; arc-en-ciel et aimanté au niveau 2 avec la technologie). Choisir une recette, attendre, récupérer : les appâts rejoignent l'inventaire de pêche et suivent les règles de P3 (niveau de pêcheur requis, consommés à la morsure). 1 fabrication à la fois, 2 dès le niveau 3.
- **Événements** (en jeu seulement, toutes les 8 à 14 min) : récolte exceptionnelle (nourriture ×2), panne d'un bâtiment (réparable pour 20 matériaux, sinon 2 min 30), découverte scientifique (+25 recherche par âge), pénurie (matériaux ×0,5 pendant 2 min), bonus de productivité (×1,3). Aucun ne retire de ressource.
- **Interface provisoire** : onglet CIVILISATION avec âge, ressources et débits, événements, conditions de l'âge suivant et bouton PASSER, sous-onglets Bâtiments, Technologies, Fabrication, Habitants (niveau, efficacité, contribution, prochain niveau, effets sur la pêche).
- **Sauvegarde** : profil Version 3 ; migration v2 → v3 sans production rétroactive, ville, captures et équipement conservés.

## Tests en Play (Studio, Place1)
- Migration d'un profil P3 (canne Carbone, 3 appâts dorés, niveau 7, 20 captures, 7 habitants, 2 quartiers) : tout conservé, âge 1.
- Débits par minute conformes au calcul (nourriture 3,6, matériaux 4,1, recherche 3,7 pour 6 habitants).
- Absence 1 h : +218 nourriture (attendu ~216). Absence 20 h : plafonné à 8 h et au stockage (énergie 144 = 0,3 × 480). Reconnexion immédiate : pas de double crédit.
- Refus serveur : bâtiment et technologie d'un âge non atteint, passage d'âge sans assez d'habitants, recette sans manufacture niveau 2, deuxième fabrication sans emplacement, ressources insuffisantes, technologie déjà découverte.
- Technologies, Ferme, Atelier, amélioration du Restaurant, passage à l'âge 2 avec 9 habitants, Manufacture, fabrication d'apaisants (54 s), récupération (0 → 2) puis équipement en pêche.
- Événements imposés : récolte (nourriture/min ×2), découverte (+50 à l'âge 2), panne de la Ferme puis réparation.
- Âge 3 : 5 technologies, Usine avancée ; production ×1,44 ; effets pêche affichés (+7 m, +0,5 s, +5 %).
- Sauvegarde puis rechargement : âge, technologies, niveaux, événements, ressources, expérience identiques.
- Vraie prise au mini-jeu avec la civilisation active : capture PARFAIT.
- Clics réels sur l'onglet et ses sous-onglets ; console sans erreur après correctif.

## Corrigé pendant les tests
- Sous-onglets : la fonction d'affichage était appelée avant sa déclaration (erreur console, affichage au rafraîchissement suivant seulement).
- Bâtiments P2 actifs mais pas encore marqués ouverts dans un profil migré : amélioration désormais acceptée.

## Limites
- DataStore réel non testé (place non publiée) ; plusieurs joueurs non testés.
- Événements seulement en jeu : l'absence n'en subit aucun.
- Coquillages hors ligne : règle P2 inchangée (revenu par seconde × absence, 8 h max), indépendante des ressources.
- Équilibrage (coûts, durées, seuils d'âge) à affiner avec de vrais joueurs ; interface provisoire.

## Pistes suivantes (non commencées)
Consommation d'énergie par l'Usine avancée, métiers débloqués par âge, effets visibles de l'âge sur la ville, quêtes de civilisation, commerce entre joueurs.
