-- Fish a Human! P3 · progression du pecheur : experience, niveaux, paliers, statistiques et missions.
-- Toutes les fonctions modifient le profil cote serveur et renvoient des messages a afficher.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))

local Progression = {}
local rng = Random.new()

function Progression.newStats()
	return {
		Captures = 0, Perfect = 0, Breaks = 0, Escapes = 0, Refusals = 0,
		BestStars = 0, BestMult = 0, FastestCatch = 0, PerfectStreak = 0, BestPerfectStreak = 0,
		Mutations = 0, ByJob = {},
	}
end

-- Metiers dont l'appat de base est debloque (unlocked(bait) -> bool fourni par la ville)
function Progression.unlockedJobs(isUnlocked)
	local jobs = {}
	for _, job in ipairs(Config.JobOrder) do
		if isUnlocked(Config.Jobs[job].Bait) then jobs[job] = true end
	end
	return jobs
end

-- Experience et niveaux. Renvoie la liste des messages de palier.
function Progression.addXP(profile, amount)
	local f = profile.Fisher
	local out = {}
	f.XP += math.max(0, math.floor(amount))
	while f.Level < FC.MaxLevel and f.XP >= FC.xpToNext(f.Level) do
		f.XP -= FC.xpToNext(f.Level)
		f.Level += 1
		local coins = FC.LevelCoins * f.Level
		profile.Coins += coins
		local gifts = {}
		for id, n in pairs(FC.LevelRewards[f.Level] or {}) do
			profile.Consumables[id] = (profile.Consumables[id] or 0) + n
			table.insert(gifts, n .. " " .. FC.Consumables[id].Label)
		end
		local unlocks = {}
		for _, id in ipairs(FC.RodOrder) do
			if FC.Rods[id].Level == f.Level then table.insert(unlocks, FC.Rods[id].Label) end
		end
		for _, id in ipairs(FC.ConsumableOrder) do
			if FC.Consumables[id].Level == f.Level then table.insert(unlocks, FC.Consumables[id].Label) end
		end
		local text = ("Niveau %d ! +%d coquillages"):format(f.Level, coins)
		if #gifts > 0 then text ..= " · cadeau : " .. table.concat(gifts, ", ") end
		if #unlocks > 0 then text ..= " · en boutique : " .. table.concat(unlocks, ", ") end
		table.insert(out, text)
	end
	if f.Level >= FC.MaxLevel then f.XP = 0 end
	return out
end

-- XP d'une capture
function Progression.captureXP(stars, mutation, gradeMult, isNewDex)
	local xp = 15 + 10 * (stars - 1) + (mutation ~= "None" and 15 or 0)
	return math.floor(xp * gradeMult + (isNewDex and 10 or 0))
end

-- Statistiques apres une capture
function Progression.recordCapture(profile, fiche, stars, mult, perfect, seconds)
	local s = profile.Stats
	s.Captures += 1
	s.ByJob[fiche.Job] = (s.ByJob[fiche.Job] or 0) + 1
	s.BestStars = math.max(s.BestStars, stars)
	s.BestMult = math.max(s.BestMult, math.floor(mult * 100) / 100)
	if fiche.Mutation ~= "None" then s.Mutations += 1 end
	if s.FastestCatch == 0 or seconds < s.FastestCatch then s.FastestCatch = math.floor(seconds * 10) / 10 end
	if perfect then
		s.Perfect += 1
		s.PerfectStreak += 1
		s.BestPerfectStreak = math.max(s.BestPerfectStreak, s.PerfectStreak)
	else
		s.PerfectStreak = 0
	end
end

-- ===== Missions =====
local function describe(m)
	if m.Kind == "CatchJob" then
		return ("Capturer %d %s"):format(m.Count, Config.Jobs[m.Target].Label .. (m.Count > 1 and "s" or ""))
	elseif m.Kind == "CatchCount" then
		return ("Capturer %d humains"):format(m.Count)
	elseif m.Kind == "Perfect" then
		return ("Réussir %d prise%s parfaite%s"):format(m.Count, m.Count > 1 and "s" or "", m.Count > 1 and "s" or "")
	elseif m.Kind == "Mutation" then
		return "Capturer un humain muté"
	elseif m.Kind == "UseBait" then
		return ("Capturer %d humains avec %s"):format(m.Count, Config.Baits[m.Target].Label)
	elseif m.Kind == "Rarity" then
		return ("Capturer un humain %s ou mieux"):format(string.rep("★", m.Target))
	end
	return m.Kind
end
Progression.describe = describe

-- Genere une mission parmi ce qui est reellement disponible (appats debloques, metiers atteignables)
function Progression.newMission(profile, isUnlocked)
	local jobs, baits = {}, {}
	for _, job in ipairs(Config.JobOrder) do
		if isUnlocked(Config.Jobs[job].Bait) then
			table.insert(jobs, job)
			table.insert(baits, Config.Jobs[job].Bait)
		end
	end
	local active = {}
	for _, m in ipairs(profile.Missions) do active[m.Kind .. "|" .. tostring(m.Target)] = true end
	local level = profile.Fisher.Level
	local pool = {}
	local function add(kind, target, count, weight)
		if not active[kind .. "|" .. tostring(target)] then table.insert(pool, { kind = kind, target = target, count = count, weight = weight }) end
	end
	for _, job in ipairs(jobs) do add("CatchJob", job, rng:NextInteger(1, level >= 5 and 3 or 2), 3) end
	add("CatchCount", nil, rng:NextInteger(3, 3 + math.min(5, math.floor(level / 3))), 3)
	if profile.Stats.Captures >= 1 then add("Perfect", nil, level >= 8 and 2 or 1, 2) end
	if profile.Stats.Captures >= 3 then add("Mutation", nil, 1, 1) end
	if #baits >= 2 then
		local b = baits[rng:NextInteger(1, #baits)]
		add("UseBait", b, 2, 2)
	end
	if level >= 4 then add("Rarity", level >= 12 and 3 or 2, 1, 1) end
	local total = 0
	for _, e in ipairs(pool) do total += e.weight end
	if total == 0 then return nil end
	local roll = rng:NextNumber() * total
	local pick = pool[#pool]
	for _, e in ipairs(pool) do
		roll -= e.weight
		if roll <= 0 then pick = e break end
	end
	local k = FC.MissionKinds[pick.kind]
	local scale = 1 + 0.1 * (level - 1)
	profile.MissionSeq += 1
	local m = {
		Id = profile.MissionSeq, Kind = pick.kind, Target = pick.target, Count = pick.count, Progress = 0,
		Coins = math.floor(k.Coins * pick.count * scale), XP = math.floor(k.XP * pick.count * scale),
	}
	m.Text = describe(m)
	return m
end

function Progression.fillMissions(profile, isUnlocked)
	while #profile.Missions < FC.MissionSlots do
		local m = Progression.newMission(profile, isUnlocked)
		if not m then break end
		table.insert(profile.Missions, m)
	end
end

-- Fait avancer les missions apres une capture ; renvoie messages et missions terminees (deja payees).
-- event = { Job, Bait (base ou consommable), Perfect, Mutation, Stars }
function Progression.onCapture(profile, event, isUnlocked)
	local out = {}
	for i = #profile.Missions, 1, -1 do
		local m = profile.Missions[i]
		local hit = (m.Kind == "CatchJob" and event.Job == m.Target)
			or m.Kind == "CatchCount"
			or (m.Kind == "Perfect" and event.Perfect)
			or (m.Kind == "Mutation" and event.Mutation ~= "None")
			or (m.Kind == "UseBait" and event.Bait == m.Target)
			or (m.Kind == "Rarity" and event.Stars >= m.Target)
		if hit then
			m.Progress = math.min(m.Count, m.Progress + 1)
			if m.Progress >= m.Count then
				table.remove(profile.Missions, i)
				profile.Coins += m.Coins
				table.insert(out, ("Mission réussie : %s · +%d coquillages, +%d XP"):format(m.Text, m.Coins, m.XP))
				for _, t in ipairs(Progression.addXP(profile, m.XP)) do table.insert(out, t) end
			end
		end
	end
	Progression.fillMissions(profile, isUnlocked)
	return out
end

function Progression.reroll(profile, missionId, isUnlocked)
	for i, m in ipairs(profile.Missions) do
		if m.Id == missionId then
			table.remove(profile.Missions, i)
			local fresh = Progression.newMission(profile, isUnlocked)
			if fresh then table.insert(profile.Missions, i, fresh) end
			return true
		end
	end
	return false
end

return Progression
