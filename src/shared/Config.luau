-- Fish a Human! · configuration publique (aucune regle privee).
return {
	Beach = { MinX = 3, MaxX = 77, HalfZ = 57, Top = 10 },
	Zone = { Min = 0.4, Max = 0.7 },
	NoticeRange = 40,
	NpcPerJob = 2, -- PNJ par metier sur la plage (augmente avec le nombre de joueurs)
	NpcPerJobPerPlayers = 3, -- +1 PNJ par metier tous les 3 joueurs
	HookTimeout = 40, -- secondes max entre la morsure et la capture (meme pour la 1re prise assistee)
	-- Ocean partage (un seul monde) : eau Terrain de Floor a Surface, limites horizontales.
	-- Surface et Floor sont des multiples de 4 (grille des voxels Terrain).
	Ocean = { Surface = 8, Floor = -168, MinX = -700, MaxX = 540, MinZ = -580, MaxZ = 580 },
	-- Zone de peche de la plage de depart : eau devant le sable, pres de la surface (bouees orange).
	FishingZone = { MinX = -75, MaxX = 3, HalfZ = 80, Depth = 10 },
	-- Douze parcelles (terrariums) sur le fond, dans la commune sous-marine. La ville appartient au profil,
	-- pas a la parcelle : un joueur recoit une parcelle libre a son arrivee, elle se libere a son depart.
	Plots = {
		Vector3.new(-560, -168, -150), Vector3.new(-410, -168, -150), Vector3.new(-260, -168, -150), Vector3.new(-110, -168, -150),
		Vector3.new(-560, -168, 0), Vector3.new(-410, -168, 0), Vector3.new(-260, -168, 0), Vector3.new(-110, -168, 0),
		Vector3.new(-560, -168, 150), Vector3.new(-410, -168, 150), Vector3.new(-260, -168, 150), Vector3.new(-110, -168, 150),
	},
	TerrariumRadius = 52,
	-- Regions emergees du meme ocean. Seule la plage de depart est peuplee et pechable ; les autres sont
	-- des emplacements reserves aux biomes de P5 (visibles et atteignables a la nage, peche verrouillee).
	Regions = {
		{ Id = "Start", Label = "Plage du départ", Center = Vector3.new(40, 0, 0), Size = Vector3.new(80, 0, 120), Color = Color3.fromRGB(240, 215, 150), Fishable = true },
		{ Id = "Ice", Label = "Côte glacée", Center = Vector3.new(260, 0, -420), Size = Vector3.new(150, 0, 110), Color = Color3.fromRGB(215, 240, 255), Phase = "P5" },
		{ Id = "Jungle", Label = "Jungle mystérieuse", Center = Vector3.new(260, 0, 420), Size = Vector3.new(150, 0, 110), Color = Color3.fromRGB(70, 150, 70), Phase = "P5" },
		{ Id = "Metropolis", Label = "Métropole futuriste", Center = Vector3.new(440, 0, 60), Size = Vector3.new(120, 0, 160), Color = Color3.fromRGB(150, 160, 190), Phase = "P5" },
		{ Id = "Volcano", Label = "Île volcanique", Center = Vector3.new(-330, 0, 440), Size = Vector3.new(130, 0, 110), Color = Color3.fromRGB(90, 60, 55), Phase = "P5" },
	},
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
