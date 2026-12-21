-- Fish a Human! P3 · catalogue de peche avancee (cannes, appats, consommables, niveaux, missions).
-- Donnees publiques et ajustables ; les regles qui les utilisent vivent cote serveur (FishingRules, Progression).
local FishingCatalog = {}

-- Statistiques de 1 a 10. Puissance : reduit la traction des humains. Precision : elargit la zone verte.
-- Vitesse : remontee plus rapide. Chance : peut ameliorer la rarete a la capture. Resistance : retarde la casse et la fuite.
FishingCatalog.RodOrder = { "Wood", "Reinforced", "Pro", "Carbon", "Precision", "Abyss", "Legend", "CrystalRod", "Liana", "Ion" }
FishingCatalog.Rods = {
	CrystalRod={Label="Canne boréale",Region="Ice",Price=1490,Level=10,Power=7,Precision=9,Speed=7,Luck=6,Resistance=9},
	Liana={Label="Tresse de lianes",Region="Jungle",Price=5100,Level=20,Power=9,Precision=9,Speed=10,Luck=8,Resistance=9},
	Ion={Label="Canne ionique",Region="Metropolis",Price=12400,Level=35,Power=10,Precision=10,Speed=10,Luck=10,Resistance=10},
	Wood = { Label = "Canne en bois", Price = 0, Level = 1, Power = 2, Precision = 2, Speed = 2, Luck = 1, Resistance = 2 },
	Reinforced = { Label = "Canne renforcée", Price = 60, Level = 1, Power = 4, Precision = 3, Speed = 4, Luck = 1, Resistance = 4 },
	Pro = { Label = "Canne de pro", Price = 250, Level = 3, Power = 5, Precision = 5, Speed = 6, Luck = 3, Resistance = 5 },
	Carbon = { Label = "Canne en carbone", Price = 700, Level = 6, Power = 7, Precision = 6, Speed = 6, Luck = 4, Resistance = 7 },
	Precision = { Label = "Canne de précision", Price = 1200, Level = 9, Power = 5, Precision = 9, Speed = 7, Luck = 5, Resistance = 6 },
	Abyss = { Label = "Canne abyssale", Price = 2500, Level = 13, Power = 9, Precision = 7, Speed = 8, Luck = 6, Resistance = 9 },
	Legend = { Label = "Canne légendaire", Price = 6000, Level = 20, Power = 10, Precision = 9, Speed = 10, Luck = 10, Resistance = 10 },
}
FishingCatalog.StatOrder = { "Power", "Precision", "Speed", "Luck", "Resistance" }
FishingCatalog.StatLabels = { Power = "Puissance", Precision = "Précision", Speed = "Vitesse", Luck = "Chance", Resistance = "Résistance" }

-- Appats de base (ceux de Config.Baits, memes conditions de deblocage).
-- Attraction : multiplicateur de portee par metier (0 = ignore). Likes : preference par personnalite.
-- RarityBonus : priorité d’attraction des raretés.
FishingCatalog.BaitStats = {
	Pizza = { Attraction = { Farmer = 1, Cook = 0.35 }, Likes = { Calm = 1.2, Curious = 1.1, Wary = 0.9 }, RarityBonus = 0 },
	Pan = { Attraction = { Cook = 1, Farmer = 0.35 }, Likes = { Strong = 1.2, Calm = 1.05 }, RarityBonus = 0 },
	Plans = { Attraction = { Architect = 1, Worker = 0.35 }, Likes = { Curious = 1.25, Calm = 0.9 }, RarityBonus = 0.02 },
	Hammer = { Attraction = { Worker = 1, Architect = 0.35 }, Likes = { Strong = 1.25, Wary = 0.9 }, RarityBonus = 0.02 },
	Glasses = { Attraction = { Optician = 1, Scientist = 0.35 }, Likes = { Wary = 1.3, Strong = 0.9 }, RarityBonus = 0.04 },
	Flask = { Attraction = { Scientist = 1, Optician = 0.35 }, Likes = { Curious = 1.3, Calm = 0.95 }, RarityBonus = 0.04 },
}

-- Appats speciaux consommables : un exemplaire est consomme a la morsure (un echec d'approche ne coute rien).
-- Ils n'attirent que les metiers dont l'appat de base est deja debloque.
FishingCatalog.ConsumableOrder = { "Golden", "Soothing", "Rainbow", "Magnet", "Krill", "Guava", "Pulse" }
FishingCatalog.Consumables = {
	Krill={Label="Krill givré",Price=35,Level=10,AllJobs=1,Region="Ice",Hint="Banquise • apaise la résistance"},
	Guava={Label="Goyave solaire",Price=52,Level=20,AllJobs=1,Region="Jungle",Hint="Jungle • morsure immédiate"},
	Pulse={Label="Leurre photonique",Price=74,Level=35,AllJobs=1,Region="Metropolis",Hint="Métropole • attraction rare renforcée"},
	Golden = { Label = "Appât doré", Price = 25, Level = 2, AllJobs = 1, RarityBonus = 0.15, Hint = "attire tous les métiers débloqués, +15 % de chance d’attraction rare" },
	Soothing = { Label = "Appât apaisant", Price = 20, Level = 3, AllJobs = 0.9, Calm = true, Hint = "l'humain mord sans se méfier, tire et s'emballe moins" },
	Rainbow = { Label = "Ver arc-en-ciel", Price = 40, Level = 4, AllJobs = 0.8, MutationChance = 0.25, Hint = "25 % de chance d'ajouter une mutation" },
	Magnet = { Label = "Appât aimanté", Price = 30, Level = 6, AllJobs = 1.6, InstantBite = true, Hint = "portée ×1,6, morsure immédiate" },
}

-- Progression du pecheur
FishingCatalog.MaxLevel = 50
function FishingCatalog.xpToNext(level)
	return math.floor(40 + 25 * level ^ 1.35)
end
-- Recompenses de palier : tous les niveaux donnent des coquillages, certains des consommables.
FishingCatalog.LevelRewards = {
	[2] = { Golden = 2 },
	[3] = { Soothing = 3 },
	[4] = { Rainbow = 2 },
	[5] = { Golden = 3, Soothing = 2 },
	[6] = { Magnet = 2 },
	[10] = { Golden = 5, Rainbow = 3, Magnet = 3 },
	[15] = { Golden = 5, Rainbow = 5, Magnet = 5, Soothing = 5 },
	[20] = { Golden = 10, Rainbow = 10, Magnet = 5, Soothing = 5 },
}
FishingCatalog.LevelCoins = 15 -- x niveau atteint

-- Mini-jeu : notes de performance (part du temps dans la zone verte)
FishingCatalog.Grades = {
	{ Id = "S", Label = "PARFAIT", MinZone = 0.7, Perfect = true, Mult = 1.6 },
	{ Id = "A", Label = "Excellent", MinZone = 0.6, Mult = 1.3 },
	{ Id = "B", Label = "Bien", MinZone = 0.4, Mult = 1.1 },
	{ Id = "C", Label = "Juste", MinZone = 0, Mult = 1 },
}

-- Missions : 3 actives, generees parmi les fonctionnalites deja disponibles.
FishingCatalog.MissionSlots = 3
FishingCatalog.MissionRerollPrice = 10
FishingCatalog.MissionKinds = {
	CatchJob = { Coins = 12, XP = 25 }, -- par prise demandee
	CatchCount = { Coins = 6, XP = 12 },
	Perfect = { Coins = 25, XP = 45 },
	Mutation = { Coins = 60, XP = 80 },
	UseBait = { Coins = 10, XP = 18 },
	Rarity = { Coins = 30, XP = 50 },
}

return FishingCatalog
