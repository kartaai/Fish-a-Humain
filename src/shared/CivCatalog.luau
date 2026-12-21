-- Fish a Human! P4 · catalogue de la civilisation (donnees publiques, chiffres ajustables).
-- Ages, ressources, travail des habitants, batiments, technologies, recettes d'appats et evenements.
local Civ = {}

Civ.ResourceOrder = { "Food", "Materials", "Energy", "Research" }
Civ.Resources = {
	Food = { Label = "Nourriture", Short = "Nour." },
	Materials = { Label = "Matériaux", Short = "Mat." },
	Energy = { Label = "Énergie", Short = "Éner." },
	Research = { Label = "Recherche", Short = "Rech." },
	Coins = { Label = "Coquillages", Short = "🐚" },
}

-- Ages : stockage maximal par ressource et conditions pour atteindre l'age suivant
Civ.Ages = {
	{ Id = 1, Label = "Village", Storage = 600 },
	{
		Id = 2, Label = "Ville industrielle", Storage = 3000,
		Need = { Cost = { Food = 250, Materials = 250, Research = 80, Coins = 400 }, Workers = 8, Techs = { "Agriculture", "Construction" } },
	},
	{
		Id = 3, Label = "Civilisation futuriste", Storage = 15000,
		Need = { Cost = { Food = 1200, Materials = 1200, Energy = 600, Research = 700, Coins = 2500 }, Workers = 18, Techs = { "EnergyTech", "Industrial", "BaitCraft" } },
	},
}

-- Travail : chaque metier produit une ressource ; sa specialite ajoute un petit effet propre
Civ.BasePerMinute = 1.5 -- unites par habitant installe et par minute, avant efficacite
Civ.Work = {
	Farmer = { Resource = "Food", Base = 1.2, Spec = "Récolte : nourriture +20 %" },
	Cook = { Resource = "Food", Base = 1, Spec = "Cuisine : fabrication d'appâts −5 % de durée chacun (max −30 %)", CraftSpeed = 0.05 },
	Architect = { Resource = "Materials", Base = 1, Spec = "Plans : bâtiments −3 % chacun (max −15 %)", BuildDiscount = 0.03 },
	Worker = { Resource = "Materials", Base = 1, Spec = "Force : +0,3 énergie/min chacun", Energy = 0.3 },
	Optician = { Resource = "Research", Base = 0.8, Spec = "Visée : appât remarqué +1 m chacun (max +6)", Notice = 1 },
	Scientist = { Resource = "Research", Base = 1, Spec = "Science : recherche pure" },
}
-- Efficacite = rarete x mutation x aptitude x experience. Les ecarts restent moderes :
-- un commun experimente (niveau 6, x1,4) vaut un legendaire debutant (x1,5).
Civ.RarityEff = {}
for _,r in ipairs(require(script.Parent.RarityCatalog).List) do Civ.RarityEff[r.Id]=r.Mult end
Civ.MutationEff = {}
for _,m in ipairs(require(script.Parent.Catalog).Mutations) do Civ.MutationEff[m.Id]=m.Mult end
Civ.WorkLevelMax = 10
Civ.WorkLevelBonus = 0.08 -- par niveau au-dela du premier
-- Niveau atteint apres 15 x (L-1)^2 minutes de travail (15 min -> 2, 1 h -> 3, 2 h 15 -> 4...)
function Civ.workLevel(seconds)
	return math.min(Civ.WorkLevelMax, 1 + math.floor(math.sqrt((seconds or 0) / 60 / 15)))
end
function Civ.workLevelSeconds(level)
	return 15 * 60 * (level - 1) ^ 2
end

-- Batiments. Les trois batiments P2 gardent leurs regles (paire de metiers) et gagnent des niveaux.
-- Les nouveaux demandent au moins un habitant du metier indique, installe en ville, pour fonctionner.
Civ.BuildingOrder = { "Restaurant", "Chantier", "Labo", "Farm", "Workshop", "PowerPlant", "ResearchCenter", "BaitFactory", "AdvancedFactory" }
Civ.MaxLevel = 5
Civ.LevelCostMult = 1.6
Civ.Buildings = {
	Restaurant = { Legacy = true, Age = 1, Cost = { Coins = 120, Materials = 40 }, Effect = "Revenus en coquillages +30 % par niveau" },
	Chantier = { Legacy = true, Age = 1, Cost = { Coins = 160, Materials = 60 }, Effect = "Revenus en coquillages +30 % par niveau" },
	Labo = { Legacy = true, Age = 1, Cost = { Coins = 200, Research = 40 }, Effect = "Revenus en coquillages +30 % par niveau" },
	Farm = { Label = "Ferme", Age = 1, Jobs = { "Farmer" }, Cost = { Coins = 60, Materials = 20 }, Boost = { Food = 0.3 }, Effect = "Nourriture +30 % par niveau" },
	Workshop = { Label = "Atelier", Age = 1, Jobs = { "Architect", "Worker" }, Cost = { Coins = 80, Food = 30 }, Boost = { Materials = 0.3 }, Effect = "Matériaux +30 % par niveau" },
	PowerPlant = { Label = "Centrale énergétique", Age = 2, Jobs = { "Worker" }, Cost = { Coins = 300, Materials = 200 }, Produce = { Energy = 4 }, Effect = "+4 énergie/min par niveau" },
	ResearchCenter = { Label = "Centre de recherche", Age = 2, Jobs = { "Scientist", "Optician" }, Cost = { Coins = 300, Materials = 150, Energy = 40 }, Boost = { Research = 0.3 }, Effect = "Recherche +30 % par niveau" },
	BaitFactory = { Label = "Manufacture d'appâts", Age = 2, Jobs = { "Cook" }, Cost = { Coins = 250, Materials = 150, Food = 100 }, Craft = true, Effect = "Fabrication d'appâts ; −10 % de durée par niveau, 2 fabrications dès le niveau 3" },
	AdvancedFactory = { Label = "Usine avancée", Age = 3, Jobs = { "Worker", "Scientist" }, AllJobs = true, Cost = { Coins = 1500, Materials = 800, Energy = 400, Research = 300 }, BoostAll = 0.15, Effect = "Toute la production +15 % par niveau" },
}

-- Technologies : 14 reparties sur les trois ages, chacune avec un effet concret
Civ.TechOrder = {
	"Agriculture", "Construction", "Apprenticeship", "Optics", "Preservation",
	"EnergyTech", "BaitCraft", "Mechanization", "BraidedLine", "Industrial",
	"Futurist", "Sonar", "Automata", "Duplication",
}
Civ.Techs = {
	Agriculture = { Label = "Agriculture améliorée", Age = 1, Cost = { Research = 20, Food = 30 }, Effect = "Nourriture +20 %", Boost = { Food = 0.2 } },
	Construction = { Label = "Construction efficace", Age = 1, Cost = { Research = 25, Materials = 30 }, Effect = "Bâtiments −10 %", BuildDiscount = 0.1 },
	Apprenticeship = { Label = "Apprentissage", Age = 1, Cost = { Research = 30, Food = 20 }, Effect = "Expérience des habitants ×1,5", WorkXP = 0.5 },
	Optics = { Label = "Recherche optique", Age = 1, Cost = { Research = 40, Materials = 20 }, Effect = "Pêche : appât remarqué de 6 m plus loin", Notice = 6 },
	Preservation = { Label = "Conserverie", Age = 1, Cost = { Research = 35, Food = 40 }, Effect = "Stockage +50 %", Storage = 0.5 },
	EnergyTech = { Label = "Production énergétique", Age = 2, Cost = { Research = 120, Materials = 100 }, Effect = "Énergie +25 %", Boost = { Energy = 0.25 } },
	BaitCraft = { Label = "Fabrication d'appâts", Age = 2, Cost = { Research = 100, Food = 80 }, Effect = "Recettes : ver arc-en-ciel et appât aimanté" },
	Mechanization = { Label = "Mécanisation", Age = 2, Cost = { Research = 150, Materials = 150 }, Effect = "Matériaux +25 %", Boost = { Materials = 0.25 } },
	BraidedLine = { Label = "Ligne tressée", Age = 2, Cost = { Research = 140, Materials = 120 }, Effect = "Pêche : +0,5 s avant casse ou fuite", LineTime = 0.5 },
	Industrial = { Label = "Optimisation industrielle", Age = 2, Cost = { Research = 200, Energy = 80 }, Effect = "Toute la production +10 %, fabrication −20 %", BoostAll = 0.1, CraftSpeed = 0.2 },
	Futurist = { Label = "Technologies futuristes", Age = 3, Cost = { Research = 600, Energy = 300 }, Effect = "Toute la production +25 %", BoostAll = 0.25 },
	Sonar = { Label = "Sonar", Age = 3, Cost = { Research = 500, Energy = 200 }, Effect = "Pêche : +5 % de chance d'améliorer la rareté", Luck = 0.05 },
	Automata = { Label = "Automates", Age = 3, Cost = { Research = 700, Energy = 400, Materials = 400 }, Effect = "Habitants +10 % d'efficacité, expérience ×2", Efficiency = 0.1, WorkXP = 1 },
	Duplication = { Label = "Duplication", Age = 3, Cost = { Research = 800, Energy = 500 }, Effect = "Chaque fabrication donne un appât de plus", CraftBonus = 1 },
}

-- Recettes : produisent les consommables de P3 (memes regles d'utilisation et de consommation)
Civ.RecipeOrder = { "Soothing", "Golden", "Rainbow", "Magnet" }
Civ.Recipes = {
	Soothing = { Item = "Soothing", Count = 2, Seconds = 60, Cost = { Food = 40 }, Factory = 1 },
	Golden = { Item = "Golden", Count = 2, Seconds = 90, Cost = { Food = 30, Materials = 30 }, Factory = 1 },
	Rainbow = { Item = "Rainbow", Count = 1, Seconds = 180, Cost = { Research = 60, Energy = 30 }, Factory = 2, Tech = "BaitCraft" },
	Magnet = { Item = "Magnet", Count = 2, Seconds = 150, Cost = { Materials = 60, Energy = 40 }, Factory = 2, Tech = "BaitCraft" },
}

-- Evenements : seulement en jeu, temporaires, jamais destructeurs (aucune ressource retiree)
Civ.EventEvery = { 480, 840 } -- secondes entre deux evenements (tirage)
Civ.FirstEventDelay = 240
Civ.EventOrder = { "Harvest", "Breakdown", "Discovery", "Shortage", "Productivity" }
Civ.Events = {
	Harvest = { Label = "Récolte exceptionnelle", Weight = 25, Seconds = 180, Mult = { Food = 2 }, Text = "nourriture ×2 pendant 3 min" },
	Breakdown = { Label = "Panne de production", Weight = 20, Seconds = 150, Breakdown = true, RepairCost = { Materials = 20 }, Text = "un bâtiment s'arrête 2 min 30 (réparable)" },
	Discovery = { Label = "Découverte scientifique", Weight = 20, Instant = { Research = 25 }, Text = "+25 recherche par âge" },
	Shortage = { Label = "Pénurie temporaire", Weight = 15, Seconds = 120, Mult = { Materials = 0.5 }, Text = "matériaux ×0,5 pendant 2 min" },
	Productivity = { Label = "Bonus de productivité", Weight = 20, Seconds = 180, MultAll = 1.3, Text = "toute la production ×1,3 pendant 3 min" },
}

Civ.TickSeconds = 15
Civ.OfflineMaxSeconds = 8 * 3600

return Civ
