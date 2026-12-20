# Retour P5 · Exploration et biomes

20 décembre 2026 · Claude · branche [feat/P5-exploration](https://github.com/kartaai/Fish-a-Humain/tree/feat/P5-exploration), partie de la version océan (1b25205).

Commits : [adda417](https://github.com/kartaai/Fish-a-Humain/commit/adda4175457a717fb84ba55b31e4c540c30f4d63) (P5 complète) · [ecaf39e](https://github.com/kartaai/Fish-a-Humain/commit/ecaf39e47975bed8bd39b6e0886ca8c40ed44a2e) (corrections après essais). Installé dans Place1 (non publiée). P6 non commencée.

## Ce qui est livré

**Catalogue commun** `src/shared/Biomes.luau` : régions, points de pêche, populations, raretés, mutations régionales, spécialisations, secrets, objectifs, succès, nage. Un seul système de pêche et un seul système de PNJ servent les cinq régions, sans script dupliqué.

**Cinq régions dans le même océan** (formes simples, aucun asset) :

| Région | Pêche | Relief | Humains | Mutation |
|---|---|---|---|---|
| Plage des débutants | niv 1 | plage existante | 6 métiers de base | communes |
| Côte glacée | niv 3 | glacier, pics, igloo | Glaciologue, Constructeur d'igloos, Pêcheur polaire · plus résistants, phases de résistance de 4,5 s, 3 paliers | Givré |
| Jungle mystérieuse | niv 7 | temple à étages, arbres | Botaniste, Explorateur, Pisteur · rapides (vitesse 13), changent de direction plus souvent, accélérations plus fréquentes | Sauvage |
| Métropole futuriste | niv 12 + civilisation industrielle | tours à néons, route | Roboticien, Ingénieur, Inventeur · refusent et examinent plus, patience réduite | Cybernétique |
| Île volcanique | niv 20 + civilisation futuriste | cône à étages, lave | Géologue, Mineur, Maître forgeron · traction et accélérations fortes | Magmatique |

Chaque région a 3 points de pêche balisés (bouées et panneaux), une bande habitée, des murs invisibles qui gardent le poisson dans l'eau, des raretés et des récompenses propres (coquillages ×1 à ×1,7, XP ×1 à ×2,5).

**12 spécialisations** : chacune a un identifiant permanent, une région, un métier de base parmi les 6, une aptitude de combat, des appâts préférés, un bonus de civilisation et une fiche HumanDex. Elles comptent comme leur métier de base pour les conditions des bâtiments (aucun changement des règles de P2 à P4).

**5 secrets** : Le Naufragé, Le Roi des glaces, Le Gardien du temple, Le Voyageur temporel, Le Maître du magma. Chacun a une condition d'apparition, un point de pêche précis, un appât unique, 3 indices progressifs (toujours, région découverte, condition remplie), une aptitude, une récompense de première capture (appâts, XP d'exploration, nage) et un bonus de civilisation. Un secret apparaît pour un seul joueur, 120 s, puis 180 s d'attente. Aucun Robux.

**Exploration** (`src/server/Services/Exploration.luau`, indépendante du niveau de pêcheur) : découverte physique en nageant (bannière, XP une seule fois, conditions de pêche affichées), 15 niveaux, 6 objectifs par région, pourcentage de complétion, récompense à 100 %, 7 succès, améliorations de nage (8 niveaux). Récompenses en appâts, XP et nage ; 50 coquillages seulement à 100 %.

**Voyages et navigation** : voyage rapide vers une région découverte et débloquée, vers sa ville et vers la plage ; refusé pendant une tentative de pêche. Carte provisoire (touche M ou bouton CARTE : régions, terrariums, sa ville, position, destination, VOYAGER), boussole avec cap, destination et direction de sa ville avec distances, sprint de nage avec endurance (Maj gauche, bouton tactile, bouton X à la manette) géré par le serveur.

**Civilisation** : bonus des spécialisations et secrets installés, plafonnés (30 % par ressource, 20 % pour la fabrication). Coefficients des 4 nouvelles mutations. Bâtiments P4 visibles et nommés dans le terrarium. Habitants affichés avec leur nom de spécialisation et le libellé français de la mutation.

**HumanDex** : 89 profils (6 métiers × 4 mutations, 12 spécialisations × 5, 5 secrets), anciennes clés conservées, filtres région, métier, rareté et mutation, nombre de captures, meilleure prise, plus grande taille, rareté maximale, indices des secrets, pourcentage de collection. Nouvel onglet EXPLORATION.

**Corrections demandées** : la caméra se tourne vers les humains à l'arrivée sur un point de pêche (nage ou voyage). L'indication de profondeur passe en bas de l'écran et ne recouvre plus les coquillages. Une caméra d'observation de la ville (OBSERVER/NAGER) est orientable et zoomable. Le défilement remonte en haut au changement d'onglet. « Golden » et « ✕ » sont traduits. Les 6 onglets sont plus compacts.

**Multijoueur et sécurité** : les PNJ sont gérés par le serveur. Un humain réservé ne peut pas être visé par un autre joueur. La population de base est toujours renouvelée, avec un renfort selon le nombre de joueurs proches. Lancer, voyages, déblocages, découvertes, captures, récompenses et sprint sont validés par le serveur.

**Sauvegarde** : profil v4 dans le ProfileStore existant. La migration v3 → v4 garde le HumanDex, reconstruit les statistiques par métier, place les anciens habitants dans la région « Start » et démarre l'exploration à zéro. Chaque récompense est liée à un drapeau enregistré.

## Tests en Play (Place1, un joueur, sauvegarde en mémoire)

- Monde : 5 régions construites, 36 PNJ répartis (12 plage, 6 par autre région). Captures des 4 nouveaux reliefs.
- Découverte de la Côte glacée en nageant : +100 XP, une seule fois ; après une sauvegarde, une déconnexion et un retour simulés, aucun gain répété.
- Pêche refusée au niveau 1 avec le message de conditions, et l'indication à l'écran. Au niveau 3 : Pêcheur polaire attiré par la Poêle, capture PARFAIT réelle par le mini-jeu, statistiques de région et HumanDex mis à jour.
- Voyages : Jungle refusée (non découverte), Côte glacée et plage acceptées, plage découverte à l'arrivée.
- Secret : 10 captures sur la plage → Le Naufragé apparaît au point 1, attiré par la Pizza, capturé au mini-jeu, récompense unique et objectif accordés.
- Sprint : vitesse 32 → 56, endurance vidée puis rechargée.
- Migration d'un profil v3 : version 4, HumanDex intact, statistiques reconstruites, habitants en « Start ».
- Carte (sélection, DESTINATION, VOYAGER), onglets EXPLORATION et HUMANDEX affichés.
- Console : seulement les avertissements connus (DataStore indisponible, rbxassetid://203785492).

## Limites et points non vérifiés

- **Caméra d'observation** : la position calculée est bien dans la bulle d'air (vérifiée par script), mais le rendu 3D de Studio est devenu blanc partout en fin de session, y compris en mode Édition. Le rendu de la caméra n'a donc pas pu être vu. À revoir visuellement.
- Pas testé : plusieurs joueurs réels (deux joueurs sur le même PNJ, renouvellement), DataStore réel, mobile, manette, Jungle, Métropole et Volcan pêchés au mini-jeu, les 4 autres secrets, le bonus de civilisation chiffré dans l'onglet.
- L'XP d'exploration monte vite (niveau 4 après quelques actions) : l'équilibrage reste à régler.
- Les PNJ régionaux tournent en continu (36 modèles) : performance avec 12 joueurs non mesurée.
- Les billboards (noms, panneaux) n'apparaissent pas dans les captures de l'outil.
