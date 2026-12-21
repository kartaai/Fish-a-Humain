-- Fish a Human! · configuration publique (aucune regle privee).
return {
	Beach = { MinX = 8, MaxX = 28, HalfZ = 60, Top = 10 }, -- bande de plage de l'ile tropicale (= Biomes.Regions.Start.Walk)
	Zone = { Min = 0.4, Max = 0.7 },
	NoticeRange = 40,
	NpcPerJob = 2, -- PNJ par metier sur la plage (augmente avec le nombre de joueurs)
	NpcPerJobPerPlayers = 3, -- +1 PNJ par metier tous les 3 joueurs
	HookTimeout = 40, -- secondes max entre la morsure et la capture (meme pour la 1re prise assistee)
	-- Ocean partage (un seul monde) : eau Terrain de Floor a Surface, limites horizontales.
	-- Surface et Floor sont des multiples de 4 (grille des voxels Terrain).
	Ocean = { Surface = 8, Floor = -168, MinX = -880, MaxX = 760, MinZ = -780, MaxZ = 780 }, -- P5.3 : agrandi pour les terrariums
	-- P5 : regions, points de peche et populations : voir Biomes.luau (catalogue commun).
	-- P5.3 : douze parcelles (terrariums) dispersees sur tout le fond de l'ocean, loin des mondes, des points de peche et des bords.
	-- Y = fond (-168) + 2 : sol interieur du terrarium, socle visible au-dessus du fond. L'ordre (index 1 a 12) est
	-- celui de l'attribution : un joueur recoit la premiere parcelle libre a son arrivee, elle se libere a son depart.
	-- La ville appartient au profil, pas a la parcelle (rien de la parcelle n'est sauvegarde).
	Plots = { -- P5.3 : galaxie de terrariums (>= 354 studs entre deux, jamais 3 alignes, couloir du sas degage), du plus proche de l'ile au plus loin
		Vector3.new(-240, -166, 160), Vector3.new(-200, -166, -240), Vector3.new(80, -166, 400), Vector3.new(500, -166, -280),
		Vector3.new(500, -166, 300), Vector3.new(-560, -166, -220), Vector3.new(-180, -166, 640), Vector3.new(360, -166, -640),
		Vector3.new(-620, -166, 220), Vector3.new(-360, -166, -600), Vector3.new(-720, -166, -560), Vector3.new(-740, -166, 600),
	},


	TerrariumRadius = 86, -- = TerrariumData.Radius (modele Blender)
	SwimSpeed = 30,
	JobOrder = { "Farmer", "Cook", "Architect", "Worker", "Optician", "Scientist" },
	Jobs = {
		Farmer = { Label = "Agriculteur", Color = Color3.fromRGB(110, 175, 70), Hat = Color3.fromRGB(240, 205, 80), Bait = "Pizza" },
		Cook = { Label = "Cuisinier", Color = Color3.fromRGB(245, 245, 245), Hat = Color3.fromRGB(255, 255, 255), Bait = "Pan" },
		Architect = { Label = "Architecte", Color = Color3.fromRGB(70, 120, 220), Hat = Color3.fromRGB(30, 60, 140), Bait = "Plans" },
		Worker = { Label = "Ouvrier", Color = Color3.fromRGB(240, 150, 40), Hat = Color3.fromRGB(255, 220, 40), Bait = "Hammer" },
		Optician = { Label = "Opticien", Color = Color3.fromRGB(150, 90, 210), Hat = Color3.fromRGB(230, 230, 255), Bait = "Glasses" },
		Scientist = { Label = "Scientifique", Color = Color3.fromRGB(200, 235, 245), Hat = Color3.fromRGB(90, 220, 200), Bait = "Flask" },
	},
	BaitOrder = { "Pizza", "Pan", "Plans", "Hammer", "Glasses", "Flask" },
	-- Unlock = batiment dont la premiere ouverture debloque l'appat (nil = disponible des le depart). Tous les appats sont gratuits.
	Baits = {
		Pizza = { Label = "Pizza gratuite", Color = Color3.fromRGB(235, 150, 55) },
		Pan = { Label = "Poêle brillante", Color = Color3.fromRGB(195, 200, 215) },
		Plans = { Label = "Plans roulés", Color = Color3.fromRGB(90, 140, 230), Unlock = "Restaurant" },
		Hammer = { Label = "Marteau doré", Color = Color3.fromRGB(255, 205, 60), Unlock = "Restaurant" },
		Glasses = { Label = "Lunettes rondes", Color = Color3.fromRGB(170, 120, 230), Unlock = "Chantier" },
		Flask = { Label = "Fiole fumante", Color = Color3.fromRGB(90, 230, 200), Unlock = "Chantier" },
	},
}
