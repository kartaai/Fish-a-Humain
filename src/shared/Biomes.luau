-- Fish a Human! P5 · catalogue commun des biomes : regions, points de peche, populations, specialisations,
-- humains secrets, mutations regionales, objectifs, succes et progression d'exploration.
-- Une seule source de donnees pour le serveur (regles) et le client (carte, boussole, HumanDex).
local Biomes = {}

Biomes.Surface = 8 -- = Config.Ocean.Surface
Biomes.LandTop = 10 -- dessus de toutes les terres (= Config.Beach.Top)
Biomes.SpotRadius = 30 -- rayon d'un point de peche (horizontal), a la surface
Biomes.SpotDepth = 10 -- profondeur maximale sous la surface pour pecher
Biomes.CastRange = 150 -- distance horizontale maximale poisson -> appat
Biomes.DiscoverMargin = 70 -- distance au rivage a laquelle une region est decouverte

-- Walk : bande de terre ou vivent les humains (face aux points de peche). Relief : formes simples decoratives.
-- Level / Age : conditions pour PECHER (la region reste visible et explorable).
-- Rarity : poids Commun, Rare, Epique, Legendaire. Fight : modificateurs du combat. Reward : multiplicateurs.
Biomes.Order = { "Start", "Ice", "Jungle", "Metropolis", "Volcano" }
Biomes.Regions = {
	Start = {
		Label = "Plage des débutants", Short = "Plage", Level = 1, Age = 1,
		-- Ile tropicale (Blender, sources/ile) : plage a l'ouest (X 0..30), village derriere le muret, colline a l'est
		Island = true,
		Center = Vector3.new(75, 0, 0), Size = Vector3.new(164, 0, 208), Color = Color3.fromRGB(240, 215, 150),
		Walk = { MinX = 8, MaxX = 28, MinZ = -60, MaxZ = 60 },
		Spots = { Vector3.new(-26, 8, -45), Vector3.new(-26, 8, 0), Vector3.new(-26, 8, 45) },
		Species = { "Farmer", "Cook", "Architect", "Worker", "Optician", "Scientist" }, PerSpecies = 2,
		Rarity = { 70, 22, 7, 1 }, Mutation = nil,
		Fight = {}, Reward = { Coins = 1, XP = 1 },
		Text = "Humains tranquilles : idéal pour apprendre.",
	},
	Ice = {
		Label = "Banquise", Short = "Banquise", Level = 10, Age = 1, Prior="Start", Quota=4, Residents=2, Lure="Krill", Bias=.07,
		Center = Vector3.new(120, 0, -560), Size = Vector3.new(150, 0, 110), Color = Color3.fromRGB(225, 240, 255),
		Walk = { MinX = 52, MaxX = 188, MinZ = -548, MaxZ = -509 },
		Spots = { Vector3.new(75, 8, -480), Vector3.new(120, 8, -480), Vector3.new(165, 8, -480) },
		Species = { "Glaciologist", "IglooBuilder", "PolarFisher", "Farmer", "Worker", "Optician" }, PerSpecies = 1,
		Rarity = { 60, 27, 10, 3 }, Mutation = "Frost", MutationWeight = 7,
		Fight = { Need = 1.25, ResistTime = 4.5 }, Reward = { Coins = 1.2, XP = 1.3 },
		Text = "Humains résistants : phases de résistance plus longues.",
	},
	Jungle = {
		Label = "Jungle mystérieuse", Short = "Jungle", Level = 20, Age = 2, Prior="Ice", Quota=6, Lure="Guava", Bias=.105,
		Center = Vector3.new(300, 0, 540), Size = Vector3.new(150, 0, 110), Color = Color3.fromRGB(80, 160, 75),
		Walk = { MinX = 232, MaxX = 368, MinZ = 489, MaxZ = 528 },
		Spots = { Vector3.new(255, 8, 460), Vector3.new(300, 8, 460), Vector3.new(345, 8, 460) },
		Species = { "Botanist", "Explorer", "Tracker", "Cook", "Architect", "Scientist" }, PerSpecies = 1,
		Rarity = { 55, 29, 12, 4 }, Mutation = "Wild", MutationWeight = 7,
		Fight = { SurgeMult = 0.7, ResistSteps = { 0.25, 0.5, 0.75 }, WalkSpeed = 13 }, Reward = { Coins = 1.35, XP = 1.6 },
		Text = "Humains rapides et imprévisibles : comportements changeants.",
	},
	Metropolis = {
		Label = "Métropole futuriste", Short = "Métropole", Level = 35, Age = 3, Prior="Jungle", Quota=8, Lure="Pulse", Bias=.14,
		Center = Vector3.new(500, 0, 40), Size = Vector3.new(120, 0, 160), Color = Color3.fromRGB(160, 170, 195),
		Walk = { MinX = 444, MaxX = 482, MinZ = -36, MaxZ = 116 },
		Spots = { Vector3.new(412, 8, -10), Vector3.new(412, 8, 40), Vector3.new(412, 8, 90) },
		Species = { "Roboticist", "Engineer", "Inventor", "Farmer", "Cook", "Optician" }, PerSpecies = 1,
		Rarity = { 50, 30, 15, 5 }, Mutation = "Cyber", MutationWeight = 7,
		Fight = { Refuse = 0.12, Bite = 1, Patience = 0.75 }, Reward = { Coins = 1.5, XP = 2 },
		Text = "Humains intelligents et méfiants : ils examinent et refusent plus souvent.",
	},
	Volcano = {
		Label = "Île volcanique", Short = "Volcan", Level = 20, Age = 3,
		Center = Vector3.new(-430, 0, 560), Size = Vector3.new(130, 0, 110), Color = Color3.fromRGB(95, 65, 58),
		Walk = { MinX = -492, MaxX = -368, MinZ = 509, MaxZ = 548 },
		Spots = { Vector3.new(-475, 8, 478), Vector3.new(-430, 8, 478), Vector3.new(-385, 8, 478) },
		Species = { "Geologist", "Miner", "Blacksmith" }, PerSpecies = 2,
		Rarity = { 42, 32, 19, 7 }, Mutation = "Magma", MutationWeight = 7,
		Fight = { Pull = 0.04, SurgeForce = 0.2, Need = 1.15 }, Reward = { Coins = 1.7, XP = 2.5 },
		Text = "Humains puissants : accélérations violentes.",
	},
}
Biomes.AgeLabels = { "Village", "Civilisation industrielle", "Civilisation futuriste" }

-- Mutations exclusives (ajoutees a Catalog.Mutations avec Region : jamais tirees hors de leur region)
Biomes.Mutations = {
	{ Id = "Frost", Label = "Givré", Region = "Ice", Weight = 0, Mult = 2.2, Color = Color3.fromRGB(170, 225, 255) },
	{ Id = "Wild", Label = "Sauvage", Region = "Jungle", Weight = 0, Mult = 2.2, Color = Color3.fromRGB(60, 200, 60) },
	{ Id = "Cyber", Label = "Cybernétique", Region = "Metropolis", Weight = 0, Mult = 2.5, Color = Color3.fromRGB(80, 240, 255) },
	{ Id = "Magma", Label = "Magmatique", Region = "Volcano", Weight = 0, Mult = 3, Color = Color3.fromRGB(255, 90, 30) },
}

-- Especes = metiers de base (Config.Jobs), specialisations et secrets. Identifiants permanents (sauvegardes).
-- Job : metier de base (batiments, travail en ville). Baits : attraction par appat de base (1 = prefere).
-- Fight : comportement de peche. Civ : contribution a la civilisation (bonus plafonnes, voir Biomes.SpecCap).
Biomes.SpecOrder = {
	"Glaciologist", "IglooBuilder", "PolarFisher",
	"Botanist", "Explorer", "Tracker",
	"Roboticist", "Engineer", "Inventor",
	"Geologist", "Miner", "Blacksmith",
}
Biomes.Specs = {
	Glaciologist = { Label = "Glaciologue", Region = "Ice", Job = "Scientist", Color = Color3.fromRGB(190, 230, 255),
		Baits = { Flask = 1, Glasses = 0.5 }, Fight = { Bite = 1 }, FightText = "patient : examine longtemps l'appât",
		Civ = { Research = 0.06 }, CivText = "Recherche +6 %" },
	IglooBuilder = { Label = "Constructeur d'igloos", Region = "Ice", Job = "Architect", Color = Color3.fromRGB(235, 245, 255),
		Baits = { Plans = 1, Hammer = 0.5 }, Fight = { Need = 1.15 }, FightText = "robuste : long à remonter",
		Civ = { Materials = 0.06 }, CivText = "Matériaux +6 %" },
	PolarFisher = { Label = "Pêcheur polaire", Region = "Ice", Job = "Cook", Color = Color3.fromRGB(70, 110, 170),
		Baits = { Pan = 1, Pizza = 0.5 }, Fight = { Pull = 0.02 }, FightText = "connaît les lignes : tire fort",
		Civ = { Food = 0.06 }, CivText = "Nourriture +6 %" },
	Botanist = { Label = "Botaniste", Region = "Jungle", Job = "Farmer", Color = Color3.fromRGB(120, 200, 90),
		Baits = { Pizza = 1, Flask = 0.5 }, Fight = { SurgeMult = 0.9 }, FightText = "nerveux : accélère souvent",
		Civ = { Food = 0.08 }, CivText = "Nourriture +8 %" },
	Explorer = { Label = "Explorateur", Region = "Jungle", Job = "Optician", Color = Color3.fromRGB(190, 150, 90),
		Baits = { Glasses = 1, Plans = 0.5 }, Fight = { Notice = 10 }, FightText = "curieux : remarque l'appât de loin",
		Civ = { Research = 0.05 }, CivText = "Recherche +5 %" },
	Tracker = { Label = "Pisteur", Region = "Jungle", Job = "Worker", Color = Color3.fromRGB(110, 90, 60),
		Baits = { Hammer = 1, Pizza = 0.5 }, Fight = { SurgeMult = 0.8, Pull = 0.01 }, FightText = "imprévisible : accélérations fréquentes",
		Civ = { Materials = 0.05 }, CivText = "Matériaux +5 %" },
	Roboticist = { Label = "Roboticien", Region = "Metropolis", Job = "Scientist", Color = Color3.fromRGB(150, 160, 180),
		Baits = { Flask = 1, Hammer = 0.6 }, Fight = { Refuse = 0.05 }, FightText = "calculateur : refuse les appâts douteux",
		Civ = { Energy = 0.1 }, CivText = "Énergie +10 %" },
	Engineer = { Label = "Ingénieur", Region = "Metropolis", Job = "Worker", Color = Color3.fromRGB(240, 190, 60),
		Baits = { Hammer = 1, Plans = 0.6 }, Fight = { Need = 1.1 }, FightText = "méthodique : résiste longtemps",
		Civ = { Energy = 0.06, Materials = 0.04 }, CivText = "Énergie +6 %, matériaux +4 %" },
	Inventor = { Label = "Inventeur", Region = "Metropolis", Job = "Architect", Color = Color3.fromRGB(200, 120, 230),
		Baits = { Plans = 1, Glasses = 0.6 }, Fight = { Bite = 0.8 }, FightText = "distrait : hésite avant de mordre",
		Civ = { Research = 0.06 }, CivText = "Recherche +6 %" },
	Geologist = { Label = "Géologue", Region = "Volcano", Job = "Scientist", Color = Color3.fromRGB(160, 120, 90),
		Baits = { Flask = 1, Hammer = 0.5 }, Fight = { Need = 1.1 }, FightText = "têtu : long à remonter",
		Civ = { Research = 0.05, Materials = 0.04 }, CivText = "Recherche +5 %, matériaux +4 %" },
	Miner = { Label = "Mineur", Region = "Volcano", Job = "Worker", Color = Color3.fromRGB(90, 80, 75),
		Baits = { Hammer = 1, Pan = 0.5 }, Fight = { Pull = 0.03 }, FightText = "costaud : tire très fort",
		Civ = { Materials = 0.1 }, CivText = "Matériaux +10 %" },
	Blacksmith = { Label = "Maître forgeron", Region = "Volcano", Job = "Worker", Color = Color3.fromRGB(200, 80, 40),
		Baits = { Hammer = 1, Pan = 0.6 }, Fight = { SurgeForce = 0.1 }, FightText = "explosif : accélérations puissantes",
		Civ = { CraftSpeed = 0.08 }, CivText = "Fabrication d'appâts −8 % de durée" },
}

-- Humains secrets : un par region. Apparition personnelle (seul le joueur qui remplit la condition le voit
-- pecher), a un point de peche precis, pendant 2 min. Bait : appat requis (base ou special). Rarete legendaire.
Biomes.SecretOrder = { "Castaway", "IceKing", "TempleGuardian", "TimeTraveler", "MagmaMaster" }
Biomes.Secrets = {
	Castaway = { Label = "Le Naufragé", Region = "Start", Job = "Farmer", Spot = 1, Bait = "Pizza", Color = Color3.fromRGB(200, 170, 120),
		Condition = { Captures = { Region = "Start", Count = 10 } },
		Hints = { "Une silhouette rôde au nord de la plage.", "Il apparaît après 10 captures sur la plage, au point de pêche nord.", "Il ne résiste pas à une pizza gratuite." },
		Civ = { Food = 0.1 }, CivText = "Nourriture +10 %", Ability = "Survivant : nourriture +10 %",
		Reward = { Consumables = { Golden = 3 }, ExploreXP = 150 } },
	IceKing = { Label = "Le Roi des glaces", Region = "Ice", Job = "Architect", Spot = 3, Bait = "Golden", Color = Color3.fromRGB(150, 210, 255),
		Condition = { Mutation = "Frost" },
		Hints = { "Une couronne brille à l'est de la côte glacée.", "Il se montre à qui a déjà pêché un humain givré, au point de pêche est.", "Seul l'appât doré l'intéresse." },
		Civ = { Materials = 0.1 }, CivText = "Matériaux +10 %", Ability = "Bâtisseur royal : matériaux +10 %",
		Reward = { Consumables = { Soothing = 4 }, ExploreXP = 250, Swim = 1 } },
	TempleGuardian = { Label = "Le Gardien du temple", Region = "Jungle", Job = "Optician", Spot = 2, Bait = "Glasses", Color = Color3.fromRGB(230, 200, 60),
		Condition = { RegionSpecies = "Jungle" },
		Hints = { "Des tambours résonnent au cœur de la jungle.", "Il apparaît au point central après avoir découvert les trois habitants de la jungle.", "Il porte des lunettes rondes, comme celles qu'il cherche." },
		Civ = { Research = 0.1 }, CivText = "Recherche +10 %", Ability = "Sagesse ancienne : recherche +10 %",
		Reward = { Consumables = { Rainbow = 2 }, ExploreXP = 350 } },
	TimeTraveler = { Label = "Le Voyageur temporel", Region = "Metropolis", Job = "Scientist", Spot = 2, Bait = "Magnet", Color = Color3.fromRGB(120, 255, 220),
		Condition = { Tech = "Industrial" },
		Hints = { "Un éclair bleu traverse la métropole.", "Il apparaît au point central quand ta ville maîtrise l'Optimisation industrielle.", "Un appât aimanté le ramène à notre époque." },
		Civ = { Energy = 0.12 }, CivText = "Énergie +12 %", Ability = "Paradoxe : énergie +12 %",
		Reward = { Consumables = { Magnet = 3 }, ExploreXP = 450, Swim = 1 } },
	MagmaMaster = { Label = "Le Maître du magma", Region = "Volcano", Job = "Worker", Spot = 2, Bait = "Rainbow", Color = Color3.fromRGB(255, 120, 20),
		Condition = { Perfect = { Region = "Volcano", Count = 3 } },
		Hints = { "La lave bouillonne au pied du volcan.", "Il apparaît au point central après 3 prises parfaites sur l'île volcanique.", "Seul un ver arc-en-ciel résiste à sa chaleur." },
		Civ = { CraftSpeed = 0.1, Materials = 0.05 }, CivText = "Fabrication −10 %, matériaux +5 %", Ability = "Forge éternelle : fabrication −10 %",
		Reward = { Consumables = { Golden = 5, Rainbow = 3 }, ExploreXP = 600, Swim = 1 } },
}
Biomes.SecretSeconds = 120 -- duree d'apparition
Biomes.SecretCooldown = 180 -- avant une nouvelle apparition pour le meme joueur
Biomes.SecretFight = { Need = 1.35, Pull = 0.03 }

-- Bonus de civilisation des specialisations et secrets : plafond par ressource (cumul)
Biomes.SpecCap = { Food = 0.3, Materials = 0.3, Energy = 0.3, Research = 0.3, CraftSpeed = 0.2 }

-- ===== Progression d'exploration (independante du niveau de pecheur) =====
Biomes.MaxLevel = 15
function Biomes.xpToNext(level)
	return math.floor(100 + 60 * level ^ 1.3)
end
Biomes.DiscoverXP = 100
-- Recompenses de niveau : ameliorations de nage (Swim) et appats, jamais beaucoup de coquillages
Biomes.LevelRewards = {
	[2] = { Swim = 1, Consumables = { Golden = 1 } },
	[3] = { Consumables = { Soothing = 2 } },
	[4] = { Swim = 1 },
	[5] = { Consumables = { Rainbow = 1, Golden = 2 } },
	[6] = { Swim = 1 },
	[8] = { Swim = 1, Consumables = { Magnet = 2 } },
	[10] = { Swim = 1, Consumables = { Rainbow = 2 } },
	[12] = { Consumables = { Golden = 4, Magnet = 2 } },
	[15] = { Swim = 1, Consumables = { Rainbow = 3 } },
}
-- Nage : vitesse normale, sprint et endurance, ameliores par niveau de nage (0 a 8)
Biomes.Swim = { Speed = 30, SprintSpeed = 50, Stamina = 100, Drain = 22, Regen = 16, RegenDelay = 1,
	PerLevel = { Speed = 1, SprintSpeed = 3, Stamina = 15 }, MaxLevel = 8 }
function Biomes.swimStats(level)
	level = math.clamp(level or 0, 0, Biomes.Swim.MaxLevel)
	local s, k = Biomes.Swim, Biomes.Swim.PerLevel
	return { Speed = s.Speed + k.Speed * level, SprintSpeed = s.SprintSpeed + k.SprintSpeed * level, Stamina = s.Stamina + k.Stamina * level, Level = level }
end

-- Objectifs : les memes pour chaque region (chiffres ajustables). Reward : XP d'exploration + petits cadeaux.
Biomes.ObjectiveOrder = { "Discover", "Captures", "Mutation", "Perfect", "AllSpecies", "Secret" }
Biomes.Objectives = {
	Discover = { Text = "Découvrir la région", XP = 0, Reward = {} },
	Captures = { Text = "Capturer 10 humains ici", Count = 10, XP = 120, Reward = { Golden = 1 } },
	Mutation = { Text = "Trouver la mutation de la région", XP = 150, Reward = { Rainbow = 1 } },
	Perfect = { Text = "Réussir 3 captures parfaites ici", Count = 3, XP = 120, Reward = { Soothing = 2 } },
	AllSpecies = { Text = "Découvrir tous les profils de la région", XP = 150, Reward = { Magnet = 1 } },
	Secret = { Text = "Capturer l'humain secret", XP = 200, Reward = {} },
}
-- La plage n'a pas de mutation exclusive : son objectif de mutation accepte n'importe quelle mutation
Biomes.CompletionReward = { XP = 300, Swim = 1, Coins = 50 }

Biomes.AchievementOrder = { "FirstVoyage", "Traveler", "Abyss", "SecretHunter", "Legend", "Collector", "Marathon" }
Biomes.Achievements = {
	FirstVoyage = { Label = "Premier voyage", Text = "Découvrir 2 régions", XP = 80 },
	Traveler = { Label = "Grand voyageur", Text = "Découvrir les 5 régions", XP = 300 },
	Abyss = { Label = "Explorateur des abysses", Text = "Nager jusqu'au fond de l'océan", XP = 60 },
	SecretHunter = { Label = "Chasseur de secrets", Text = "Capturer un humain secret", XP = 150 },
	Legend = { Label = "Légende des mers", Text = "Capturer les 5 humains secrets", XP = 600 },
	Collector = { Label = "Collectionneur", Text = "Compléter 25 % du HumanDex", XP = 200 },
	Marathon = { Label = "Marathonien", Text = "Nager 5 000 mètres", XP = 150 },
}

-- ===== Fonctions utiles (serveur et client) =====
function Biomes.species(id)
	-- metier de base, specialisation ou secret
	return Biomes.Specs[id] or Biomes.Secrets[id]
end

-- Identifiant d'espece d'une fiche ou de traits
function Biomes.speciesOf(f)
	return f.Secret or f.Spec or f.Job
end

function Biomes.regionOfSpecies(id)
	local def = Biomes.species(id)
	return def and def.Region or "Start"
end

-- Point de peche le plus proche (region, index) si la position est a la surface dans un rayon de peche
function Biomes.spotAt(pos)
	if pos.Y < Biomes.Surface - Biomes.SpotDepth then return nil end
	local best, bestD, bestI
	for _, id in ipairs(Biomes.Order) do
		for i, sp in ipairs(Biomes.Regions[id].Spots) do
			local d = Vector2.new(pos.X - sp.X, pos.Z - sp.Z).Magnitude
			if d <= Biomes.SpotRadius and (not bestD or d < bestD) then best, bestD, bestI = id, d, i end
		end
	end
	return best, bestI
end

-- Region dont la bande habitee contient (ou est la plus proche de) ce point
function Biomes.clampToWalk(regionId, pos)
	local w = Biomes.Regions[regionId].Walk
	return Vector3.new(math.clamp(pos.X, w.MinX + 0.5, w.MaxX - 0.5), Biomes.LandTop, math.clamp(pos.Z, w.MinZ + 0.5, w.MaxZ - 0.5))
end

function Biomes.walkCenter(regionId)
	local w = Biomes.Regions[regionId].Walk
	return Vector3.new((w.MinX + w.MaxX) / 2, Biomes.LandTop, (w.MinZ + w.MaxZ) / 2)
end

-- Distance horizontale d'un point au rectangle de terre d'une region (0 = dessus)
function Biomes.distanceToRegion(regionId, pos)
	local r = Biomes.Regions[regionId]
	local dx = math.max(0, math.abs(pos.X - r.Center.X) - r.Size.X / 2)
	local dz = math.max(0, math.abs(pos.Z - r.Center.Z) - r.Size.Z / 2)
	return math.sqrt(dx * dx + dz * dz)
end

-- Profils du HumanDex : chaque espece x mutations communes (+ mutation de sa region). Secrets : un seul profil.
Biomes.CommonMutations = { "None", "Golden", "Giant", "Rainbow" }
function Biomes.allSpecies(jobOrder)
	local list = {}
	for _, j in ipairs(jobOrder) do table.insert(list, j) end
	for _, s in ipairs(Biomes.SpecOrder) do table.insert(list, s) end
	for _, s in ipairs(Biomes.SecretOrder) do table.insert(list, s) end
	return list
end
function Biomes.profileMutations(speciesId)
	if Biomes.Secrets[speciesId] then return { "None" } end
	local list = table.clone(Biomes.CommonMutations)
	local spec = Biomes.Specs[speciesId]
	local region = spec and Biomes.Regions[spec.Region]
	if region and region.Mutation then table.insert(list, region.Mutation) end
	return list
end

return Biomes
