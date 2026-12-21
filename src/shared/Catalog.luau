-- Fish a Human! P2 · catalogue de progression (donnees publiques, chiffres ajustables).
local Catalog = {}

Catalog.Rarities = {
	{ Id = "Common", Label = "Commun", Weight = 70, Mult = 1, Stars = 1, Color = Color3.fromRGB(235, 235, 235) },
	{ Id = "Rare", Label = "Rare", Weight = 22, Mult = 1.3, Stars = 2, Color = Color3.fromRGB(90, 170, 255) },
	{ Id = "Epic", Label = "Épique", Weight = 7, Mult = 1.7, Stars = 3, Color = Color3.fromRGB(190, 110, 255) },
	{ Id = "Legendary", Label = "Légendaire", Weight = 1, Mult = 2.5, Stars = 4, Color = Color3.fromRGB(255, 200, 40) },
}
Catalog.Mutations = {
	{ Id = "None", Label = "Aucune", Weight = 90, Mult = 1 },
	{ Id = "Golden", Label = "Doré", Weight = 6, Mult = 2, Color = Color3.fromRGB(255, 205, 50) },
	{ Id = "Giant", Label = "Géant", Weight = 3, Mult = 1.5, Scale = 1.5 },
	{ Id = "Rainbow", Label = "Arc-en-ciel", Weight = 1, Mult = 3, Color = Color3.fromRGB(255, 90, 200) },
}
-- P5 : mutations exclusives des regions (Weight 0 : jamais tirees hors de leur region)
for _, m in ipairs(require(script.Parent:WaitForChild("Biomes")).Mutations) do table.insert(Catalog.Mutations, m) end
-- Personnalite : effet sur la peche (F03)
Catalog.Personalities = {
	{ Id = "Curious", Label = "Curieux", Weight = 30, Notice = 12, Hint = "remarque l'appât de plus loin" },
	{ Id = "Wary", Label = "Méfiant", Weight = 25, ApproachTime = 9, Hint = "se lasse vite de l'appât" },
	{ Id = "Strong", Label = "Costaud", Weight = 20, Progress = 0.8, Hint = "résiste plus longtemps" },
	{ Id = "Calm", Label = "Calme", Weight = 25, Progress = 1.15, Hint = "se laisse remonter facilement" },
}
-- Aptitude : effet sur la production en ville
Catalog.Aptitudes = {
	{ Id = "Hardworking", Label = "Travailleur", Weight = 25, Mult = 1.2 },
	{ Id = "Leader", Label = "Meneur", Weight = 25, Mult = 1.1 },
	{ Id = "Inventive", Label = "Inventif", Weight = 20, Mult = 1.15 },
	{ Id = "Dreamer", Label = "Rêveur", Weight = 30, Mult = 0.9 },
}
Catalog.Sizes = { "Petit", "Moyen", "Grand" }

-- Batiments : une paire de metiers complementaires = une production (une personne ne produit que dans un batiment)
Catalog.Buildings = {
	{ Id = "Restaurant", Label = "Restaurant", Jobs = { "Farmer", "Cook" }, PerMinute = 12, FirstBonus = 25, Offset = Vector3.new(-27, 0, -31), Color = Color3.fromRGB(235, 90, 70), Effect = "Revenus réguliers" },
	{ Id = "Chantier", Label = "Chantier", Jobs = { "Architect", "Worker" }, PerMinute = 20, FirstBonus = 40, Offset = Vector3.new(27, 0, -31), Color = Color3.fromRGB(240, 160, 50), Effect = "Quartiers 25 % moins chers", DistrictDiscount = 0.25 },
	{ Id = "Labo", Label = "Laboratoire optique", Jobs = { "Optician", "Scientist" }, PerMinute = 32, FirstBonus = 60, Offset = Vector3.new(-27, 0, 31), Color = Color3.fromRGB(150, 100, 230), Effect = "Visée : appât remarqué de plus loin", NoticeBonus = 15 },
}

-- Quartiers (agrandissements). Le premier est la cloche de P1 (4 places). Total 30 places.
local function grid(cx, cz, cols, rows, step)
	local t = {}
	for r = 1, rows do
		for c = 1, cols do
			table.insert(t, Vector3.new(cx + (c - (cols + 1) / 2) * step, 0, cz + (r - (rows + 1) / 2) * step))
		end
	end
	return t
end
Catalog.Districts = {
	{ Label = "Cloche", Price = 0, Center = Vector3.new(0, 0, 0), Slots = grid(0, 0, 2, 2, 16), House = 8 },
	{ Label = "Quartier Nord", Price = 80, Center = Vector3.new(0, 0, 25), Slots = grid(0, 25, 3, 2, 9), House = 6.5 },
	{ Label = "Quartier Sud", Price = 200, Center = Vector3.new(0, 0, -25), Slots = grid(0, -25, 3, 2, 9), House = 6.5 },
	{ Label = "Quartier Ouest", Price = 450, Center = Vector3.new(-27, 0, 4), Slots = grid(-27, 4, 2, 3, 9), House = 6.5 },
	{ Label = "Quartier Est", Price = 900, Center = Vector3.new(27, 0, 4), Slots = grid(27, 4, 2, 4, 8.5), House = 6.5 },
}

-- Cannes : voir FishingCatalog (P3).

Catalog.DecorOrder = { "Bench", "Lamp", "Fountain", "Statue" }
Catalog.Decorations = {
	Bench = { Label = "Banc", Price = 10, Size = Vector3.new(4, 1.2, 1.5), Color = Color3.fromRGB(160, 110, 70) },
	Lamp = { Label = "Lampadaire", Price = 15, Size = Vector3.new(0.8, 6, 0.8), Color = Color3.fromRGB(250, 230, 120) },
	Fountain = { Label = "Fontaine", Price = 30, Size = Vector3.new(5, 2, 5), Color = Color3.fromRGB(120, 200, 240) },
	Statue = { Label = "Statue du poisson", Price = 60, Size = Vector3.new(3, 5, 3), Color = Color3.fromRGB(255, 140, 40) },
}
Catalog.DecorSpots = {
	Vector3.new(27, 0, 33), Vector3.new(0, 0, 41), Vector3.new(14, 0, 41), Vector3.new(-14, 0, 41), Vector3.new(0, 0, -41),
	Vector3.new(14, 0, -41), Vector3.new(-14, 0, -41), Vector3.new(41, 0, 0), Vector3.new(-41, 0, -16), Vector3.new(41, 0, -18),
}

-- P5.3 : emplacements, batiments et decors places selon le modele Blender du terrarium (TerrariumData).
-- Meme nombre de places par quartier (4, 6, 6, 6, 8 = 30) et meme ordre : les sauvegardes (index de place) restent valides.
do
	local TD = require(script.Parent:WaitForChild("TerrariumData")).Layout
	local function v3(t) return Vector3.new(t[1], t[2], t[3]) end
	local function list(src)
		local out = {}
		for _, t in ipairs(src) do table.insert(out, v3(t)) end
		return out
	end
	for d, def in ipairs(Catalog.Districts) do
		if TD.Slots[d] then
			def.Slots, def.House = list(TD.Slots[d]), TD.House[d] or def.House
			def.Yaws = TD.Yaws[d] -- orientation de chaque lot (facade vers sa rue)
			local sum = Vector3.zero
			for _, p in ipairs(def.Slots) do sum += p end
			def.Center = sum / #def.Slots
		end
	end
	for _, b in ipairs(Catalog.Buildings) do
		if TD.Buildings[b.Id] then b.Offset = v3(TD.Buildings[b.Id]) end
	end
	Catalog.DecorSpots = list(TD.DecorSpots)
	Catalog.CivSpots = list(TD.CivSpots)
end

Catalog.Economy = {
	CaptureCoins = 3, -- coquillages par prise, multiplies par la rarete et la mutation
	ReleaseCoins = 2, -- relacher un habitant de la reserve rapporte 2 x son multiplicateur
	DexBonus = 10, -- premiere decouverte d'un profil (metier + mutation)
	BasePerMinute = 1, -- chaque habitant installe rapporte un peu, selon ses traits
	MaxHumans = 200,
	TickSeconds = 5,
	OfflineMaxSeconds = 8 * 3600,
	AutosaveSeconds = 60,
	Currency = "Coquillages",
}

function Catalog.find(list, id)
	for _, e in ipairs(list) do
		if e.Id == id then return e end
	end
	return nil
end

function Catalog.building(id)
	return Catalog.find(Catalog.Buildings, id)
end

return Catalog
