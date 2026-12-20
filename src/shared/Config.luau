-- Fish a Human! P1 · configuration publique (aucune regle privee).
return {
	Beach = { MinX = 3, MaxX = 77, HalfZ = 57, Top = 10 },
	Zone = { Min = 0.4, Max = 0.7 },
	NoticeRange = 40,
	NpcPerJob = 2,
	MaxPerJob = 3, -- une cloche a 4 places : un metier n'en prend que 3, la 4e reste libre pour l'autre metier
	HookTimeout = 40, -- secondes max entre la morsure et la capture (meme pour la 1re prise assistee)
	Domes = { Vector3.new(-35, 0, 42), Vector3.new(-35, 0, -42) },
	Slots = { Vector3.new(-8, 0, -8), Vector3.new(8, 0, -8), Vector3.new(-8, 0, 8), Vector3.new(8, 0, 8) },
	Jobs = {
		Farmer = { Label = "Agriculteur", Color = Color3.fromRGB(110, 175, 70), Hat = Color3.fromRGB(240, 205, 80), Bait = "Pizza" },
		Cook = { Label = "Cuisinier", Color = Color3.fromRGB(245, 245, 245), Hat = Color3.fromRGB(255, 255, 255), Bait = "Pan" },
	},
	Baits = {
		Pizza = { Label = "Pizza gratuite", Color = Color3.fromRGB(235, 150, 55) },
		Pan = { Label = "Poele brillante", Color = Color3.fromRGB(195, 200, 215) },
	},
}
