-- Fish a Human! P2 · sauvegarde des profils (T03).
-- DataStore quand il est disponible (jeu publie, acces API) ; sinon memoire du serveur, signalee comme non persistante.
-- Regles : profil versionne, chargement impossible distinct d'un nouveau joueur, jamais d'ecriture apres un chargement en erreur,
-- verrou de session pour eviter deux serveurs qui ecrivent le meme profil.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Progression = require(script.Parent:WaitForChild("Progression"))
local Exploration = require(script.Parent:WaitForChild("Exploration"))

local ProfileStore = {}
ProfileStore.Version = 7
ProfileStore.LockSeconds = 120
local STORE_NAME = RunService:IsStudio() and "FAH_Profiles_Test" or "FAH_Profiles_v1" -- donnees de test isolees
local serverId = game.JobId ~= "" and game.JobId or ("studio-" .. HttpService:GenerateGUID(false))

local memory = {} -- repli : profils gardes en memoire tant que le serveur vit
local store
local mode = "memory"
do
	local ok, result = pcall(function()
		local s = DataStoreService:GetDataStore(STORE_NAME)
		s:GetAsync("__probe") -- echoue si la place n'est pas publiee ou si l'acces API est coupe
		return s
	end)
	if ok then
		store, mode = result, "datastore"
	else
		warn("[FAH] DataStore indisponible, sauvegarde en memoire seulement : " .. tostring(result))
	end
end
ProfileStore.Mode = mode

function ProfileStore.newProfile()
	return {
		Version = ProfileStore.Version,
		Collection={}, Variants={}, Records={}, Showcase={}, Public=false, Announce=true,
		Coins = 0,
		Humans = {}, -- [Id] = fiche
		Slots = {}, -- [index] = Id (place occupee dans la ville)
		Districts = 1,
		OwnedRods = { Wood = true }, -- P3 : cannes possedees
		EquippedRod = "Wood",
		Consumables = {}, -- [id] = nombre
		Fisher = { Level = 1, XP = 0 },
		Stats = Progression.newStats(),
		Missions = {},
		MissionSeq = 0,
		Decor = {}, -- liste d'identifiants de decor, dans l'ordre des emplacements
		Dex = {}, -- [Job|Mutation] = os.time() de la decouverte
		Opened = {}, -- [batiment] = true apres la premiere ouverture (bonus unique, deblocage d'appats)
		Captures = 0,
		Spent = 0,
		PlaySeconds = 0,
		FirstPurchaseSeconds = nil,
		LastSeen = os.time(),
		LastRate = 0, -- revenu par seconde au dernier enregistrement (revenus hors ligne)
		-- P4 : Civ (age, ressources, batiments, technologies, fabrications, evenements) est cree par Civilization.ensure
		Explore = Exploration.newExplore(), -- P5 : exploration (decouvertes, objectifs, succes, nage)
		DexStats = {}, -- P5 : [espece] = { Count, BestMult, BestSize, BestStars, Rarities, Mutations }
	}
end

-- Migrations : ajouter ici une etape par version, documentee avant deploiement.
local function migrate(p)
	if type(p) ~= "table" then return nil end
	p.Version = p.Version or 1
	local fresh = ProfileStore.newProfile()
	if p.Version < 2 then
		-- v1 (P2) -> v2 (P3) : la canne numerotee devient un inventaire de cannes ; l'historique de captures
		-- est converti en experience (20 par capture, paliers et cadeaux compris). Rien n'est remis a zero.
		local ids = { "Wood", "Reinforced", "Pro" }
		local r = math.clamp(tonumber(p.Rod) or 1, 1, #ids)
		p.OwnedRods, p.EquippedRod, p.Rod = {}, ids[r], nil
		for i = 1, r do p.OwnedRods[ids[i]] = true end
		p.Consumables = p.Consumables or {}
		p.Stats = Progression.newStats()
		p.Stats.Captures = tonumber(p.Captures) or 0
		p.Fisher = { Level = 1, XP = 0 }
		p.Coins = tonumber(p.Coins) or 0
		Progression.addXP(p, 20 * p.Stats.Captures)
		p.Version = 2
	end
	if p.Version < 3 then
		-- v2 (P3) -> v3 (P4) : ajout de la civilisation (age 1, ressources a zero, LastTick = maintenant :
		-- aucune production retroactive). Ville, habitants, captures et equipement restent intacts.
		p.Version = 3
	end
	if p.Version < 4 then
		-- v3 (P4) -> v4 (P5) : exploration a zero (aucune decouverte, XP et recompenses a gagner une seule fois).
		-- Les anciennes cles du HumanDex ("Farmer|Golden") restent valables telles quelles. Les statistiques du
		-- HumanDex sont reconstruites a partir de l'historique : nombre de captures par metier, meilleure rarete
		-- connue, et habitants encore possedes (taille, multiplicateur). Les fiches anciennes recoivent Region = "Start".
		local dexStats = {}
		local sizes = { Petit = 1, Moyen = 2, Grand = 3 }
		local rarityByStars = { "Common", "Rare", "Epic", "Legendary" }
		for key, stars in pairs(p.Dex or {}) do
			local job, mut = string.match(key, "^(.-)|(.+)$")
			if job then
				local d = dexStats[job] or { Count = 0, BestMult = 0, BestSize = 0, BestStars = 0, Rarities = {}, Mutations = {} }
				dexStats[job] = d
				local s = tonumber(stars) or 1
				d.BestStars = math.max(d.BestStars, s)
				d.Rarities[rarityByStars[math.clamp(s, 1, 4)]] = true
				d.Mutations[mut] = true
			end
		end
		for job, n in pairs((p.Stats and p.Stats.ByJob) or {}) do
			if dexStats[job] then dexStats[job].Count = math.max(dexStats[job].Count, tonumber(n) or 0) end
		end
		for _, f in pairs(p.Humans or {}) do
			f.Region = f.Region or "Start"
			local d = dexStats[f.Job]
			if d then
				d.Count = math.max(d.Count, 1)
				d.BestSize = math.max(d.BestSize, sizes[f.Size] or 0)
			end
		end
		p.DexStats = dexStats
		p.Explore = Exploration.newExplore()
		p.Version = 4
	end
	if p.Version<5 then
		local Factory=require(script.Parent.HumanFactory)
		local Prestige=require(script.Parent.PrestigeService)
		local ranks=require(game.ReplicatedStorage.FishAHuman.RarityCatalog)
		local legacy={"Common","Rare","Epic","Legendary"}
		local function convert(stars)
			local old=tonumber(stars) or 0
			return old==0 and 0 or ranks.ById[legacy[math.clamp(old,1,4)]].Stars
		end
		p.Collection,p.Records,p.Showcase={},{},{}
		for id,f in pairs(p.Humans or {}) do
			f.Id=f.Id or id
			if not ranks.ById[f.Rarity] then
				f.Rarity=legacy[math.clamp(tonumber(f.Stars or f.Rarity) or 1,1,4)]
			end
			f.Mutation=f.Mutation or "None"
			Factory.identify(f)
			Prestige.record(p,f,Factory.multiplier(f))
			local entry=p.Collection[Prestige.key(f)]
			if entry and f.CaughtAt and (not entry.Date or entry.Date>f.CaughtAt) then
				entry.Date=f.CaughtAt
				entry.SkinId,entry.FirstName=f.SkinId,f.FirstName
			end
		end
		local cfg=require(game.ReplicatedStorage.FishAHuman.Config)
		for key,old in pairs(p.Dex or {}) do
			local job,mut=key:match("^([^|]+)|(.+)$")
			local stars=convert(old)
			p.Dex[key]=stars
			if cfg.Jobs[job] and stars>0 then
				local label=ranks.List[stars].Id
				local f={Job=job,Mutation=mut,Rarity=label}
				local k=Prestige.key(f)
				-- Older saves retained only the best rank per pair, not exact dates or counts.
				if k and not p.Collection[k] then
					f.Count=1 f.Legacy=true
					p.Collection[k]=f
				end
			end
		end
		if p.Stats then p.Stats.BestStars=convert(p.Stats.BestStars) end
		for _,stats in pairs(p.DexStats or {}) do stats.BestStars=convert(stats.BestStars) end
		p.Version=5
	end
	if p.Version<6 then
		Exploration.ensure(p)
		for id,n in pairs({Ice=3,Jungle=7,Metropolis=12}) do
			local st=p.Explore.Regions[id]
			if st.Captures>0 or ((p.Fisher and p.Fisher.Level or 1)>=n and (id~="Metropolis" or (p.Civ and p.Civ.Age or 1)>=2)) then
				p.Explore.LegacyAccess[id]=true
			end
		end
		p.Version=6
	end
	if p.Version<7 then
		-- Variantes par biome reconstruites depuis les habitants presents et les fiches de l'album
		local Prestige=require(script.Parent.PrestigeService)
		local Factory=require(script.Parent.HumanFactory)
		p.Variants={}
		for _,f in pairs(p.Humans or {}) do
			if f.Job and f.Rarity and f.Mutation then Prestige.variant(p,f,Factory.multiplier(f)) end
		end
		for _,f in pairs(p.Collection or {}) do
			local k=(f.Region or "Start").."|"..f.Job
			local v=p.Variants[k]
			if not v or not v.Found[f.Rarity.."|"..f.Mutation] then Prestige.variant(p,f,Factory.multiplier(f)) end
		end
		p.Version=7
	end
	for k, v in pairs(fresh) do
		if p[k] == nil then p[k] = v end
	end
	for k, v in pairs(fresh.Stats) do
		if p.Stats[k] == nil then p.Stats[k] = v end
	end
	return p
end

ProfileStore.migrate=migrate

local function keyFor(userId)
	return "u_" .. tostring(userId)
end

-- Retourne profile, status. status : "new", "loaded", "error" (ne pas jouer avec ce profil en ecriture), "locked".
function ProfileStore.load(userId)
	local key = keyFor(userId)
	if mode == "memory" then
		local saved = memory[key]
		if saved then return migrate(HttpService:JSONDecode(saved)), "loaded" end
		return ProfileStore.newProfile(), "new"
	end
	local data, status
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				if old and old.Lock and old.Lock.Server ~= serverId and os.time() - (old.Lock.Time or 0) < ProfileStore.LockSeconds then
					status = "locked"
					return nil -- annule l'ecriture
				end
				old = old or { Profile = nil }
				old.Lock = { Server = serverId, Time = os.time() }
				data = old.Profile
				status = data and "loaded" or "new"
				return old
			end)
		end)
		if ok and status ~= "locked" then break end
		if not ok then
			status = "error"
			warn("[FAH] chargement du profil " .. key .. " impossible (essai " .. attempt .. ") : " .. tostring(err))
		end
		task.wait(attempt * 2)
	end
	if status == "loaded" then return migrate(data), status end
	if status == "new" then return ProfileStore.newProfile(), status end
	return nil, status
end

-- release = true au depart du joueur (libere le verrou)
function ProfileStore.save(userId, profile, release)
	local key = keyFor(userId)
	if mode == "memory" then
		memory[key] = HttpService:JSONEncode(profile)
		return true
	end
	local ok, err = pcall(function()
		store:UpdateAsync(key, function(old)
			old = old or {}
			if old.Lock and old.Lock.Server ~= serverId and os.time() - (old.Lock.Time or 0) < ProfileStore.LockSeconds then
				return nil -- un autre serveur possede le profil : ne pas l'ecraser
			end
			old.Profile = profile
			old.Lock = (not release) and { Server = serverId, Time = os.time() } or nil
			return old
		end)
	end)
	if not ok then warn("[FAH] sauvegarde du profil " .. key .. " impossible : " .. tostring(err)) end
	return ok
end

-- Test Studio uniquement : efface un profil de la memoire
-- Test Studio uniquement : ecrit un profil brut (ex. ancien format) dans la memoire
function ProfileStore.writeRaw(userId, data)
	memory[keyFor(userId)] = HttpService:JSONEncode(data)
end

function ProfileStore.wipeMemory(userId)
	memory[keyFor(userId)] = nil
end

return ProfileStore
