# Repères techniques · architecture cible à adapter

## T01 · Responsabilités
La carte réellement constatée vit dans INFRA.md. Les noms ci-dessous servent à la recherche si aucune convention locale ne prévaut. Aucun module de jeu à créer en P0.

| Repère | Serveur envisagé | Client envisagé |
|---|---|---|
| F01–F02 | FishingService, validation de la zone | FishController, CameraController, visée |
| F03 | HumanService, routine et réservation | Indices et animations |
| F04–F05 | FishingService, InventoryService | FishingController, jauge et fiche |
| C01–C02 | CivilizationService | Sélection des parcelles |
| C03 | EconomyService, DataService | Affichage des soldes |
| C04–C05 | EventService, TradeService | Notifications et menus |

Cibles usuelles — ServerScriptService pour les règles, ReplicatedStorage pour les définitions publiques, StarterPlayer/StarterPlayerScripts pour les contrôleurs, StarterGui pour les vues. Les fichiers sources et le mapping existants priment.

## T02 · Contrats futurs
Le client demande une action. Le serveur arbitre les cibles, distances, délais, propriété, droits, gains et transitions. Rejeter une action incohérente sans modifier le solde. Une tentative possède un identifiant et une seule issue. Nettoyer les états temporaires en cas de déconnexion. Séparer configuration publique et règles privées.

## T03 · Persistance future
Profil versionné, inventaire par identifiant, affectations, monnaie, découvertes et dernière attribution. Distinguer chargement impossible et nouveau joueur. Ne jamais écraser une sauvegarde après un chargement en erreur. Isoler les données de test. Documenter les migrations avant déploiement.

## T04 · Vérifications à prévoir
P0 — vérifier chemins, correspondances, état Git, cible Studio et absence de modification de comportement.
P1 — tester tactile et souris, deux joueurs sur un même PNJ, abandon, reprise, terrarium plein, installation répétée et absence de double gain.
P2 — reconnexion, erreur de chargement, migration et crédit hors ligne répété. Mesurer la charge avant d’augmenter le nombre d’habitants visibles.
