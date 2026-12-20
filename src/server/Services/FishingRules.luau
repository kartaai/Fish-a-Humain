-- Fish a Human! P3 · regles de peche (pures, testables) : canne, appat, comportement des humains, notes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local Biomes = require(shared:WaitForChild("Biomes"))

local Rules = {}
Rules.MaxPull = 0.3 -- traction maximale : relacher fait toujours baisser la tension d'au moins 0,15/s
Rules.MaxPullSurge = 0.65 -- traction + acceleration : en relachant, la tension monte au plus de 0,2/s pendant 1,2 s
Rules.Reel, Rules.Relax = 0.55, 0.45

-- Effets chiffres d'une canne
function Rules.rodEffects(rodId)
	local r = FC.Rods[rodId] or FC.Rods.Wood
	local width = 0.24 + 0.015 * r.Precision
	return {
		PullMult = 1 - 0.05 * r.Power,
		ZoneMin = 0.55 - width / 2,
		ZoneMax = 0.55 + width / 2,
		SpeedMult = 0.85 + 0.06 * r.Speed,
		UpgradeChance = 0.01 * r.Luck,
		BreakTime = 1 + 0.2 * r.Resistance,
		SlackTime = 2 + 0.25 * r.Resistance,
	}
end

-- Appat effectif : base (verrouillage verifie par l'appelant) ou consommable
-- unlockedJobs : [job] = true pour les metiers dont l'appat de base est debloque
function Rules.baitProfile(baseBait, specialId, unlockedJobs)
	if specialId then
		local c = FC.Consumables[specialId]
		local attraction = {}
		for job in pairs(unlockedJobs) do attraction[job] = c.AllJobs end
		return { Id = specialId, Special = true, Attraction = attraction, Likes = {}, RarityBonus = c.RarityBonus or 0, Def = c }
	end
	local s = FC.BaitStats[baseBait]
	return { Id = baseBait, Special = false, Attraction = s.Attraction, Likes = s.Likes, RarityBonus = s.RarityBonus, Def = s }
end

-- Portee a laquelle un humain remarque l'appat (0 = ignore)
function Rules.noticeRange(traits, bait, cityBonus)
	local a = bait.Attraction[traits.Job] or 0
	if traits.Secret then
		-- un secret n'est attire que par son appat (base ou special)
		local def = Biomes.Secrets[traits.Secret]
		a = (def and bait.Id == def.Bait) and 1.2 or 0
	elseif traits.Spec and not bait.Special then
		local spec = Biomes.Specs[traits.Spec]
		a = spec and spec.Baits[bait.Id] or 0
	end
	if a <= 0 then return 0 end
	local pers = Catalog.find(Catalog.Personalities, traits.Personality) or {}
	local like = bait.Likes[traits.Personality] or 1
	local spec = traits.Spec and Biomes.Specs[traits.Spec]
	return Config.NoticeRange * a * like + (pers.Notice or 0) + (cityBonus or 0) + (spec and spec.Fight.Notice or 0)
end

local PERS = {
	Calm = { Pull = 0, SurgeEvery = 12, Bite = 1, Refuse = 0 },
	Curious = { Pull = 0.03, SurgeEvery = 7, Bite = 0.2, Refuse = 0 },
	Strong = { Pull = 0.14, SurgeEvery = 6, Bite = 1.5, Refuse = 0.05, SurgeForce = 0.2 },
	Wary = { Pull = 0.04, SurgeEvery = 3.5, Bite = 2.5, Refuse = 0.3 },
}
local SIZE = { Petit = { Pull = -0.02, Need = 0.85 }, Moyen = { Pull = 0, Need = 1 }, Grand = { Pull = 0.04, Need = 1.2 } }
local MUT = { None = {}, Golden = { Pull = 0.02, Surge = 0.8 }, Giant = { Pull = 0.05, Need = 1.25 }, Rainbow = { Pull = 0.03, Surge = 0.7 },
	Frost = { Need = 1.2, Surge = 1.1 }, Wild = { Pull = 0.02, Surge = 0.65 }, Cyber = { Pull = 0.02, Surge = 0.85 }, Magma = { Pull = 0.05, Surge = 0.75 } }

-- Profil de combat d'un humain selon ses traits, la canne et l'appat
-- Modificateurs de combat : region + specialisation (+ secret). Les effets se cumulent sans depasser les plafonds de traction.
function Rules.fightMods(traits, regionId)
	local m = { Need = 1, Pull = 0, SurgeMult = 1, SurgeForce = 0, Refuse = 0, Bite = 0, ResistTime = 3, ResistSteps = { 0.35, 0.7 }, Patience = 1, WalkSpeed = 8 }
	local function add(f)
		if not f then return end
		m.Need *= f.Need or 1
		m.Pull += f.Pull or 0
		m.SurgeMult *= f.SurgeMult or 1
		m.SurgeForce += f.SurgeForce or 0
		m.Refuse += f.Refuse or 0
		m.Bite += f.Bite or 0
		if f.ResistTime then m.ResistTime = f.ResistTime end
		if f.ResistSteps then m.ResistSteps = f.ResistSteps end
		if f.Patience then m.Patience *= f.Patience end
		if f.WalkSpeed then m.WalkSpeed = f.WalkSpeed end
	end
	local region = Biomes.Regions[regionId or "Start"]
	add(region and region.Fight)
	local spec = traits.Spec and Biomes.Specs[traits.Spec]
	add(spec and spec.Fight)
	if traits.Secret then add(Biomes.SecretFight) end
	return m
end

function Rules.difficulty(traits, rodId, bait, regionId)
	local rod = Rules.rodEffects(rodId)
	local fm = Rules.fightMods(traits, regionId)
	local p = PERS[traits.Personality] or PERS.Calm
	local stars = (Catalog.find(Catalog.Rarities, traits.Rarity) or { Stars = 1 }).Stars
	local size = SIZE[traits.Size] or SIZE.Moyen
	local mut = MUT[traits.Mutation] or {}
	local calm = bait.Def.Calm == true
	local pull = (0.06 + p.Pull + 0.025 * (stars - 1) + size.Pull + (mut.Pull or 0) + fm.Pull) * rod.PullMult
	local surgeEvery = math.max(2.2, (p.SurgeEvery - 0.7 * (stars - 1)) * (mut.Surge or 1) * fm.SurgeMult)
	local surgeForce = 0.5 + (p.SurgeForce or 0) + 0.05 * (stars - 1) + fm.SurgeForce
	if calm then
		pull, surgeEvery, surgeForce = pull * 0.6, surgeEvery * 2, surgeForce * 0.5
	end
	local likes = bait.Likes[traits.Personality] or 1
	local refuse = calm and 0 or math.min(0.6, math.max(0, (p.Refuse + 0.05 * (stars - 1)) * (likes > 1 and 0 or 1) * (2 - likes)) + fm.Refuse)
	return {
		Pull = math.max(0, pull),
		SurgeEvery = surgeEvery,
		SurgeForce = surgeForce,
		SurgeWarn = 0.9, -- avertissement lisible avant chaque acceleration
		SurgeLength = 1.2,
		Need = size.Need * (mut.Need or 1) * (1 + 0.08 * (stars - 1)) * fm.Need,
		Bite = bait.Def.InstantBite and 0 or (p.Bite + fm.Bite),
		ResistTime = fm.ResistTime,
		ResistSteps = fm.ResistSteps,
		Patience = fm.Patience,
		Refuse = refuse,
		Stars = stars,
		Rod = rod,
	}
end

-- Note de performance. zoneRatio : part du temps dans la zone ; clean : jamais en rouge ni trop lache.
function Rules.grade(zoneRatio, clean)
	for _, g in ipairs(FC.Grades) do
		if zoneRatio >= g.MinZone and (not g.Perfect or clean) then return g end
	end
	return FC.Grades[#FC.Grades]
end

-- Amelioration eventuelle de la rarete a la capture (chance de canne + appat)
function Rules.rollUpgrade(rarityId, chance, rng)
	if (rng or Random.new()):NextNumber() >= chance then return rarityId end
	for i, r in ipairs(Catalog.Rarities) do
		if r.Id == rarityId and Catalog.Rarities[i + 1] then return Catalog.Rarities[i + 1].Id end
	end
	return rarityId
end

function Rules.rollMutation(rng)
	local list, total = {}, 0
	for _, m in ipairs(Catalog.Mutations) do
		if m.Id ~= "None" and not m.Region then
			table.insert(list, m)
			total += m.Weight
		end
	end
	local roll = (rng or Random.new()):NextNumber() * total
	for _, m in ipairs(list) do
		roll -= m.Weight
		if roll <= 0 then return m.Id end
	end
	return list[#list].Id
end

return Rules
