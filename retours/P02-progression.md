---
id: P02-progression
statut: a_relire
auteur: Claude
date: 2026-12-20 17h30 (Paris)
branche: feat/P2-progression
commit: 71f6cba
---

# Retour P2 · Progression (demande directe de l'équipe, sans fiche consigne)

L'équipe a demandé en direct de « finir totalement la P2, jouable, toutes les fonctionnalités utilisables », en blocs provisoires (aucun asset, règle du 2026-12-20 dans CLAUDE.md). Périmètre retenu, d'après JEU.md (P2), VILLE.md (C01–C03), PECHE.md (F03, F05) et TECH.md (T02, T03).

## Ce qui est construit
| Système | Contenu | Fichiers |
|---|---|---|
| Fiches (F05) | Identifiant unique, métier, rareté (4), mutation (Normal, Doré, Géant, Arc-en-ciel), personnalité, aptitude, taille, origine, date. Traits tirés dès l'apparition sur la plage et affichés au-dessus du PNJ (étoiles, mutation). | Services/HumanFactory.luau, Services/NpcFactory.luau, shared/Catalog.luau |
| Personnalités (F03) | Curieux remarque de plus loin, Méfiant se lasse en 9 s, Costaud résiste, Calme se laisse remonter. Expliqué au lancer et en cas d'abandon. | Main.server.luau |
| 6 métiers, 6 appâts | Agriculteur, Cuisinier, Architecte, Ouvrier, Opticien, Scientifique. Appâts 3-6 verrouillés tant que le bâtiment qui les débloque n'est pas ouvert (refus côté serveur). | shared/Config.luau |
| Ville (C01) | Une parcelle par joueur (8). 5 quartiers, 4 + 6 + 6 + 6 + 8 = 30 places. Installer, retirer, relâcher (contre coquillages), tout installer. Réserve sans perte si la ville est pleine. | Services/City.luau |
| Bâtiments (C02) | Restaurant (Agri + Cuisinier), Chantier (Architecte + Ouvrier, quartiers −25 %), Laboratoire optique (Opticien + Scientifique, appât remarqué +15 studs). Bâtiment incomplet affiché en fantôme avec le métier manquant et son appât. Retirer un partenaire suspend, réinstaller réactive ; le bonus d'ouverture n'est versé qu'une fois. | City.luau |
| Économie (C03) | Coquillages : capture (3 × multiplicateur), 1re découverte HumanDex (+10), revenus par habitant et par bâtiment, toutes les 5 s. Dépenses : 2 cannes (60, 250), 4 quartiers (80, 200, 450, 900), 4 décorations. Hors ligne jusqu'à 8 h. Temps jusqu'au premier achat enregistré dans le profil. | Catalog.luau, Main.server.luau |
| Cannes | Remontée plus rapide, tolérance à la surtension et au mou plus grande. | Catalog.Rods |
| HumanDex | 24 profils (6 métiers × 4 mutations), meilleure rareté retenue, silhouettes « ??? » avec indice d'appât et bâtiment qui le débloque. | Panels.client.luau |
| Sauvegarde (T03) | Profil versionné avec migration, DataStore si disponible, sinon mémoire du serveur (signalée). Chargement impossible ≠ nouveau joueur : profil temporaire jamais écrit. Verrou de session (UpdateAsync) contre deux serveurs. Données de test isolées en Studio. Sauvegarde auto 60 s, au départ, à la fermeture. | Services/ProfileStore.luau |
| Multijoueur | Sessions isolées, 8 parcelles, PNJ par métier = 2 + 1 tous les 3 joueurs, réservation de cible P1 conservée. | Main.server.luau |
| Interface provisoire | Monnaie et remplissage, panneaux VILLE / BOUTIQUE / HUMANDEX, VOIR MA VILLE, appâts sur deux colonnes masqués pendant la tension. | Client.client.luau, Panels.client.luau |

## Tests réels (Studio Play, un client, via MCP)
- Pêche réelle par bot : 6 captures réussies, casse (surtension) et fuite (mou) déclenchées, appât verrouillé refusé.
- Restaurant ouvert à la 1re paire, +25, appâts Plans et Marteau débloqués ; Chantier ouvert, prix du quartier 200 → 150.
- Ville pleine 4/4 → réserve ; achat de quartier → 10 places ; tout installer.
- Retirer le cuisinier → restaurant suspendu ; réinstaller → actif, sans second bonus. Relâcher refusé si installé, accepté depuis la réserve.
- Achats refusés sans fonds (solde inchangé), décoration inconnue ignorée.
- Sauvegarde/rechargement : profil identique (coquillages, habitants, canne, quartiers, décor, HumanDex), 4 modèles reconstruits. Absence simulée 1 h : +1 702 (= 28,38/min × 60). Rechargements suivants : aucun double crédit.
- Charge : 5 quartiers, 30/30 habitants + 4 en réserve, 3 bâtiments actifs, 314 pièces, rechargement complet.
- Clics réels de souris : 3 panneaux, VOIR MA VILLE, bouton d'appât. Captures d'écran de la ville et des panneaux.
- Console : aucune erreur de script (seulement l'avertissement d'asset Studio connu et « DataStore indisponible »).

## Bug trouvé et corrigé
Le chat Roblox capte les clics en haut à gauche : VOIR MA VILLE y était inutilisable. Boutons et bandeau déplacés à droite (71f6cba).

## Non testé / incertain
- DataStore réel : la place n'est pas publiée, seul le repli mémoire a été exercé. Le verrou de session n'est donc pas vérifié en conditions réelles.
- 8 joueurs réels, tactile, téléphone réel.
- Étiquettes 3D (BillboardGui) : présentes et correctes en propriétés, mais invisibles sur les captures MCP ; à confirmer à l'œil.
- Équilibrage : tous les chiffres (prix, taux, probabilités) sont provisoires.

## Décisions à valider
- Les villes sont hors de l'étang (x −160 / −260) ; la caméra de pêche ne les vise plus, VOIR MA VILLE les montre.
- Le plafond P1 « 3 par métier » est retiré : l'installation manuelle le remplace.
- Une seule production par type de bâtiment et par ville (meilleur habitant de chaque métier).
