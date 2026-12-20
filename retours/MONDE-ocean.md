# Retour · Monde océanique (correction structurelle)

20 décembre 2026, 18 h 56 (Paris). Branche [feat/monde-ocean](https://github.com/kartaai/Fish-a-Humain/tree/feat/monde-ocean), partie de P4 (8b2d6ff).

## Commits
- f3c14f7 · serveur : océan Terrain, 12 terrariums, régions, zone de pêche à la surface, nage, voyage rapide.
- 1b25205 · client : caméra de nage Roblox, lancer au toucher bref, boutons MA VILLE et ZONE DE PÊCHE, indication de zone, TIRER seulement en combat.

## Implémenté
- **Un seul océan partagé** : eau Terrain de 1240 × 1160 studs, de la surface (y 8) au fond (y −168), fond marin et bords invisibles. Il est créé au démarrage du serveur, par blocs, avec une attente entre chaque bloc. On peut nager partout, sans téléportation ni place séparée.
- **Nage** : c'est la nage native de Roblox (horizontale, montée et descente), qui marche au clavier et à la souris, au tactile et à la manette. Vitesse 30. La caméra fixe de P1–P4 est remplacée par la caméra Roblox standard, qui suit le poisson.
- **12 parcelles** (`Config.Plots`, de 8 à 12) sur le fond, en grille 3 × 4 dans la « commune sous-marine ». Chaque parcelle est un terrarium permanent : socle, sphère de verre de 104 studs qui bloque les poissons, intérieur vidé d'eau (air), et un panneau « Parcelle n · libre » ou « Ville de X ».
- **Attribution** : le serveur attribue une parcelle libre à l'arrivée du joueur, y rend sa ville (30 emplacements, quartiers, bâtiments, habitants) et la libère à son départ. La ville reste dans le profil, pas dans le numéro de parcelle. Les profils n'ont pas été réinitialisés et aucune migration n'a été nécessaire. Chaque joueur ne modifie que sa ville : les validations côté serveur de P2–P4 sont inchangées.
- **Apparition** au-dessus de son terrarium. Les boutons MA VILLE et ZONE DE PÊCHE permettent un voyage rapide, refusé pendant une prise. La nage libre reste possible partout.
- **Pêche reliée à la surface** : la plage de départ est désormais une île qui sort de l'océan. Des bouées orange marquent la zone de pêche, dans l'eau devant le sable. Le serveur refuse le lancer si le poisson n'est pas à la surface dans cette zone. Pendant la prise, le poisson est immobilisé et la ligne part de lui. Tout le système de pêche de P1/P3 (cannes, appâts, mini-jeu, raretés, mutations, récompenses, technologies de P4) est conservé sans réécriture.
- **Lancer** : un toucher ou clic bref sur un humain. Un glissement fait tourner la caméra sans lancer. TIRER n'apparaît que pendant le combat, et la barre d'espace ne sert à tirer que dans ce cas ; sinon elle fait monter le poisson.
- **Indication de zone** en haut de l'écran : profondeur, « rejoins les bouées » ou « zone de pêche ».

## Préparé pour P5 (sans gameplay)
- `Config.Regions` décrit les régions du même océan. Quatre îles réservées sont visibles et atteignables à la nage : Côte glacée, Jungle mystérieuse, Métropole futuriste, Île volcanique. Chacune a son panneau « biome P5 · pêche verrouillée ». Elles n'ont ni humains ni zone de pêche : seule la plage de départ a `Fishable = true`.
- Pour ajouter une zone de pêche à une région, il faudra généraliser `Config.FishingZone` (aujourd'hui une seule zone) et la population de PNJ par région. Ce n'est pas fait.

## Testé en Play (Place1, un seul joueur)
- Démarrage : océan et 12 terrariums créés, eau dans la mer, air dans le terrarium, panneau « Ville de … » sur la parcelle 1.
- Le poisson apparaît près de sa parcelle et se trouve dans l'état Swimming, avec la caméra Custom.
- Lancer refusé en profondeur (message « Remonte à la surface… »). Voyage ZONE DE PÊCHE vers la surface (y 7), puis prise complète : « Capture PARFAIT ! Agriculteur ★ · +4 coquillages · +34 XP · direction ta ville ! ». Le poisson est ancré pendant la prise et libéré après.
- La bulle rejoint le terrarium (25 pièces dans City_1, HUD « Ville 1/4 »). Le voyage MA VILLE ramène devant le terrarium.
- Console : seulement les avertissements connus (DataStore indisponible, rbxassetid://203785492).

## Non testé, limites
- **Plusieurs joueurs** (12 en même temps), libération puis réattribution d'une parcelle à un autre joueur, et DataStore réel.
- Mobile et manette, essayés seulement par simulation de remotes. Le geste tactile « glisser = caméra, toucher = lancer » n'a pas été essayé sur un appareil.
- **Les panneaux (BillboardGui) n'apparaissent pas** dans les captures Studio : leur affichage en jeu n'a pas été vérifié visuellement.
- Temps de création de l'océan au démarrage non mesuré précisément : les parcelles étaient prêtes en moins de 60 s.
- Il n'y a pas de chargement progressif des régions. Le monde actuel (formes simples) ne le justifie pas encore ; à revoir quand les assets arriveront.
- `CameraRig.luau` n'est plus utilisé par le client mais reste dans le dépôt.
