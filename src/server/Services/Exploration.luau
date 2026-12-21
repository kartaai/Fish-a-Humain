-- Fish a Human! P5 · progression d'exploration (independante du niveau de pecheur) :
-- decouvertes, XP et niveaux d'exploration, objectifs regionaux, completion, succes, ameliorations de nage,
-- conditions de peche par region, conditions d'apparition des secrets et statistiques du HumanDex.
-- Toutes les fonctions modifient le profil cote serveur et renvoient les messages a afficher.
-- Chaque recompense est liee a un drapeau enregistre : elle n'est jamais creditee deux fois.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local Biomes = require(shared:WaitForChild("Biomes"))

local Exploration = {}

function Exploration.newExplore()
	return {
		XP = 0, Level = 1, Swim = 0, Distance = 0,
		Animals={},Places={},LegacyAccess={},
		Discovered = {}, -- [region] = os.time()
		Regions = {}, -- [region] = { Captures, Perfect, Mutation, Done = { [objectif] = true }, Completed }
		Achievements = {}, -- [id] = os.time()
		Mutations = {}, -- [mutation] = true (deja capturee au moins une fois)
		SecretRewards = {}, -- [secret] = true (recompense de premiere capture donnee)
	}
end

local function regionState(e, id)
	local r = e.Regions[id]
	if not r then
		r = { Captures = 0, Perfect = 0, Mutation = false, Done = {} }
		e.Regions[id] = r
	end
	r.Done = r.Done or {}
	return r
end

function Exploration.ensure(profile)
	profile.Explore = profile.Explore or Exploration.newExplore()
	local e, fresh = profile.Explore, Exploration.newExplore()
	for k, v in pairs(fresh) do
		if e[k] == nil then e[k] = v end
	end
	for _, id in ipairs(Biomes.Order) do regionState(e, id) end
	profile.DexStats = profile.DexStats or {}
end

local function giveItems(profile, items, out)
	local parts = {}
	for id, n in pairs(items or {}) do
		if FC.Consumables[id] then
			profile.Consumables[id] = (profile.Consumables[id] or 0) + n
			table.insert(parts, n .. " " .. FC.Consumables[id].Label)
		end
	end
	if #parts > 0 and out then table.insert(out, "Cadeau : " .. table.concat(parts, ", ")) end
	return parts
end

local function addSwim(profile, n, out)
	local e = profile.Explore
	local before = e.Swim
	e.Swim = math.min(Biomes.Swim.MaxLevel, e.Swim + (n or 0))
	if e.Swim > before and out then
		local s = Biomes.swimStats(e.Swim)
		table.insert(out, ("Nage améliorée (niveau %d) : sprint %d, endurance %d."):format(e.Swim, s.SprintSpeed, s.Stamina))
	end
end

-- XP d'exploration et niveaux (paliers : nage, appats)
function Exploration.addXP(profile, amount, out)
	out = out or {}
	local e = profile.Explore
	e.XP += math.max(0, math.floor(amount))
	while e.Level < Biomes.MaxLevel and e.XP >= Biomes.xpToNext(e.Level) do
		e.XP -= Biomes.xpToNext(e.Level)
		e.Level += 1
		table.insert(out, ("Explorateur niveau %d !"):format(e.Level))
		local r = Biomes.LevelRewards[e.Level]
		if r then
			giveItems(profile, r.Consumables, out)
			addSwim(profile, r.Swim, out)
		end
	end
	if e.Level >= Biomes.MaxLevel then e.XP = 0 end
	return out
end

-- ===== Conditions =====
function Exploration.conditionsText(regionId)
	local r = Biomes.Regions[regionId]
	local parts = { "pêcheur niveau " .. r.Level }
	if r.Age > 1 then table.insert(parts, Biomes.AgeLabels[r.Age]:lower() .. " requise") end
	if r.Prior then table.insert(parts,r.Quota.." prises • "..Biomes.Regions[r.Prior].Short) end
	if r.Residents then table.insert(parts,r.Residents.." habitants installés") end
	return table.concat(parts, " · ")
end

-- La peche dans une region : niveau de pecheur et age de la civilisation
function Exploration.canFish(profile, regionId)
	local r = Biomes.Regions[regionId]
	if not r then return false, "Région inconnue." end
	if profile.Explore.LegacyAccess and profile.Explore.LegacyAccess[regionId] then return true end
	local missing = {}
	if r.Prior and regionState(profile.Explore,r.Prior).Captures<r.Quota then
		table.insert(missing,r.Quota.." prises • "..Biomes.Regions[r.Prior].Label)
	end
	if r.Residents then
		local count=0
		for _,id in pairs(profile.Slots) do if profile.Humans[id] then count+=1 end end
		if count<r.Residents then table.insert(missing,r.Residents.." habitants installés") end
	end
	if profile.Fisher.Level < r.Level then table.insert(missing, ("pêcheur niveau %d (tu es niveau %d)"):format(r.Level, profile.Fisher.Level)) end
	local age = profile.Civ and profile.Civ.Age or 1
	if age < r.Age then table.insert(missing, Biomes.AgeLabels[r.Age]:lower() .. " (âge " .. r.Age .. ")") end
	if #missing > 0 then return false, r.Label .. " : pêche verrouillée, il faut " .. table.concat(missing, " et ") .. "." end
	return true
end

-- Voyage rapide : region decouverte physiquement ET pechable
function Exploration.canTravel(profile, regionId)
	if regionId == "Start" then return true end
	if not profile.Explore.Discovered[regionId] then return false, "Découvre d'abord cette région en nageant jusqu'à elle." end
	return Exploration.canFish(profile, regionId)
end

local function regionSpeciesFound(profile, regionId)
	for _, sp in ipairs(Biomes.Regions[regionId].Species) do
		local d = profile.DexStats[sp]
		if regionId~="Start" and Config.Jobs[sp] then
			if not (regionState(profile.Explore,regionId).Jobs or {})[sp] then return false end
		elseif not d or (d.Count or 0) <= 0 then return false end
	end
	return true
end

function Exploration.secretReady(profile, secretId)
	local def = Biomes.Secrets[secretId]
	local c, e = def.Condition, profile.Explore
	if c.Captures then return regionState(e, c.Captures.Region).Captures >= c.Captures.Count end
	if c.Perfect then return regionState(e, c.Perfect.Region).Perfect >= c.Perfect.Count end
	if c.Mutation then return e.Mutations[c.Mutation] == true end
	if c.RegionSpecies then return regionSpeciesFound(profile, c.RegionSpecies) end
	if c.Tech then return profile.Civ and profile.Civ.Techs[c.Tech] == true end
	return false
end

-- Indices progressifs : 1 = toujours, 2 = region decouverte, 3 = condition remplie
function Exploration.secretHintLevel(profile, secretId)
	local def = Biomes.Secrets[secretId]
	if (profile.DexStats[secretId] and profile.DexStats[secretId].Count or 0) > 0 then return 3 end
	if Exploration.secretReady(profile, secretId) then return 3 end
	if profile.Explore.Discovered[def.Region] then return 2 end
	return 1
end

-- ===== HumanDex =====
function Exploration.dexTotals(profile)
	local total, found = 0, 0
	for _, sp in ipairs(Biomes.allSpecies(Config.JobOrder)) do
		for _, m in ipairs(Biomes.profileMutations(sp)) do
			total += 1
			if profile.Dex[sp .. "|" .. m] then found += 1 end
		end
	end
	return found, total
end

local SIZE_INDEX = { Petit = 1, Moyen = 2, Grand = 3 }
function Exploration.recordDex(profile, fiche, mult)
	local sp = Biomes.speciesOf(fiche)
	local d = profile.DexStats[sp] or { Count = 0, BestMult = 0, BestSize = 0, BestStars = 0, Rarities = {} }
	profile.DexStats[sp] = d
	d.Count += 1
	d.BestMult = math.max(d.BestMult, math.floor(mult * 100) / 100)
	d.BestSize = math.max(d.BestSize, SIZE_INDEX[fiche.Size] or 0)
	local r = Catalog.find(Catalog.Rarities, fiche.Rarity)
	d.BestStars = math.max(d.BestStars, r and r.Stars or 1)
	d.Rarities = d.Rarities or {}
	d.Rarities[fiche.Rarity] = true
	d.Mutations = d.Mutations or {}
	d.Mutations[fiche.Mutation or "None"] = true
end

-- ===== Succes et objectifs =====
local function achieve(profile, id, out)
	local e = profile.Explore
	if e.Achievements[id] then return end
	e.Achievements[id] = os.time()
	local def = Biomes.Achievements[id]
	table.insert(out, ("Succès débloqué : %s (+%d XP d'exploration)"):format(def.Label, def.XP))
	Exploration.addXP(profile, def.XP, out)
end

function Exploration.checkAchievements(profile, out)
	out = out or {}
	local e = profile.Explore
	local discovered, secrets = 0, 0
	for _ in pairs(e.Discovered) do discovered += 1 end
	for _, id in ipairs(Biomes.SecretOrder) do
		if profile.DexStats[id] and (profile.DexStats[id].Count or 0) > 0 then secrets += 1 end
	end
	if discovered >= 2 then achieve(profile, "FirstVoyage", out) end
	if discovered >= #Biomes.Order then achieve(profile, "Traveler", out) end
	if secrets >= 1 then achieve(profile, "SecretHunter", out) end
	if secrets >= #Biomes.SecretOrder then achieve(profile, "Legend", out) end
	local found, total = Exploration.dexTotals(profile)
	if found / total >= 0.25 then achieve(profile, "Collector", out) end
	if e.Distance >= 5000 then achieve(profile, "Marathon", out) end
	return out
end

local function objectiveDone(profile, regionId, oid)
	local e = profile.Explore
	local st = regionState(e, regionId)
	if oid == "Discover" then return e.Discovered[regionId] ~= nil end
	if oid == "Captures" then return st.Captures >= Biomes.Objectives.Captures.Count end
	if oid == "Mutation" then return st.Mutation == true end
	if oid == "Perfect" then return st.Perfect >= Biomes.Objectives.Perfect.Count end
	if oid == "AllSpecies" then return regionSpeciesFound(profile, regionId) end
	if oid == "Secret" then
		for _, sid in ipairs(Biomes.SecretOrder) do
			local def = Biomes.Secrets[sid]
			if def.Region == regionId then return profile.DexStats[sid] ~= nil and (profile.DexStats[sid].Count or 0) > 0 end
		end
	end
	return false
end

function Exploration.completion(profile, regionId)
	local n = 0
	for _, oid in ipairs(Biomes.ObjectiveOrder) do
		if objectiveDone(profile, regionId, oid) then n += 1 end
	end
	return n, #Biomes.ObjectiveOrder
end

-- Verifie et paie les objectifs atteints d'une region (une seule fois chacun), puis la completion a 100 %
function Exploration.checkObjectives(profile, regionId, out)
	out = out or {}
	local st = regionState(profile.Explore, regionId)
	local label = Biomes.Regions[regionId].Label
	for _, oid in ipairs(Biomes.ObjectiveOrder) do
		if not st.Done[oid] and objectiveDone(profile, regionId, oid) then
			st.Done[oid] = true
			local def = Biomes.Objectives[oid]
			if def.XP > 0 then
				table.insert(out, ("Objectif %s : %s (+%d XP d'exploration)"):format(label, def.Text, def.XP))
				Exploration.addXP(profile, def.XP, out)
			end
			giveItems(profile, def.Reward, out)
		end
	end
	local n, total = Exploration.completion(profile, regionId)
	if n >= total and not st.Completed then
		st.Completed = true
		local cr = Biomes.CompletionReward
		profile.Coins += cr.Coins
		table.insert(out, ("%s complétée à 100 %% ! +%d XP d'exploration, +%d coquillages"):format(label, cr.XP, cr.Coins))
		Exploration.addXP(profile, cr.XP, out)
		addSwim(profile, cr.Swim, out)
	end
	return out
end

-- Premiere visite physique d'une region : enregistree une seule fois (XP une seule fois)
function Exploration.discover(profile, regionId)
	local e = profile.Explore
	if e.Discovered[regionId] then return nil end
	e.Discovered[regionId] = os.time()
	local out = {}
	local ok, why = Exploration.canFish(profile, regionId)
	table.insert(out, ("Région découverte : %s ! +%d XP d'exploration"):format(Biomes.Regions[regionId].Label, Biomes.DiscoverXP))
	Exploration.addXP(profile, Biomes.DiscoverXP, out)
	table.insert(out, ok and ("Pêche ouverte ici · " .. Biomes.Regions[regionId].Text) or why)
	Exploration.checkObjectives(profile, regionId, out)
	Exploration.checkAchievements(profile, out)
	return out
end

-- Carnet : premiere observation d'un animal ou d'un lieu. Position du poisson verifiee ici, cote serveur.
local JOURNAL={
	Animals={{4,{Soothing=1}},{8,{Golden=2}},{12,{Rainbow=1}},{16,{Golden=3}},{20,{Magnet=1}},{24,{Rainbow=3,Magnet=1}}},
	Places={{3,{Soothing=1}},{7,{Golden=2}},{12,{Magnet=1}},{18,{Rainbow=2}},{24,{Golden=4}},{30,{Rainbow=3,Magnet=2}}},
}
local Atlas=require(shared:WaitForChild("Atlas"))
local function count(t) local n=0 for _ in pairs(t) do n+=1 end return n end
function Exploration.sight(profile,kind,index,pos)
	local e=profile.Explore
	if type(index)~="number" or index%1~=0 then return nil end
	local name,book,xp
	if kind=="place" then
		local site=Atlas.sites[index]
		if not site or (site.p-pos).Magnitude>(site.r or 18)*site.s+46 then return nil end
		name,book,xp=site.name,e.Places,30
	elseif kind=="animal" then
		if not Atlas.animals[index] or not Atlas.lives(index,pos) then return nil end
		name,book,xp=Atlas.animals[index],e.Animals,18
	else return nil end
	local key=kind=="place" and name or tostring(index)
	if book[key] then return nil end
	book[key]=os.time()
	local out={(kind=="place" and "Lieu découvert : " or "Nouvelle espèce : ")..name.."  •  +"..xp.." XP d’exploration"}
	Exploration.addXP(profile,xp,out)
	local n=count(book)
	for _,step in ipairs(JOURNAL[kind=="place" and "Places" or "Animals"]) do
		if step[1]==n then table.insert(out,"Carnet : "..n.." pages remplies !") giveItems(profile,step[2],out) end
	end
	return out,name
end

-- Apres une capture : statistiques de region, HumanDex, objectifs, secret, succes
function Exploration.onCapture(profile, regionId, fiche, mult, perfect)
	local out = {}
	local e = profile.Explore
	local st = regionState(e, regionId)
	st.Captures += 1
	st.Jobs=st.Jobs or {}
	st.Jobs[fiche.Job]=true
	if not st.Best or st.Best.Mult<mult then
		st.Best={Job=fiche.Job,Rarity=fiche.Rarity,Mutation=fiche.Mutation,Mult=mult,SkinId=fiche.SkinId,Region=regionId,FirstName=fiche.FirstName}
	end
	local lure=Biomes.Regions[regionId].Lure
	if lure and st.Captures>=3 and not st.LocalPrize then
		st.LocalPrize=true
		table.insert(out,"Mission accomplie • Trois prises locales")
		giveItems(profile,{[lure]=4},out)
		Exploration.addXP(profile,135,out)
	end
	if perfect then st.Perfect += 1 end
	local region = Biomes.Regions[regionId]
	if fiche.Mutation and fiche.Mutation ~= "None" then
		e.Mutations[fiche.Mutation] = true
		if (region.Mutation == nil) or fiche.Mutation == region.Mutation then st.Mutation = true end
	end
	Exploration.recordDex(profile, fiche, mult)
	if fiche.Secret and not e.SecretRewards[fiche.Secret] then
		e.SecretRewards[fiche.Secret] = true
		local def = Biomes.Secrets[fiche.Secret]
		table.insert(out, ("Humain secret capturé : %s ! Aptitude : %s."):format(def.Label, def.Ability))
		giveItems(profile, def.Reward.Consumables, out)
		Exploration.addXP(profile, def.Reward.ExploreXP or 0, out)
		addSwim(profile, def.Reward.Swim, out)
	end
	Exploration.checkObjectives(profile, regionId, out)
	Exploration.checkAchievements(profile, out)
	return out
end

-- Distance nagee (echantillonnee par le serveur) et profondeur atteinte
function Exploration.onSwim(profile, distance, depthY)
	local out = {}
	profile.Explore.Distance += distance
	if depthY and depthY <= Config.Ocean.Floor + 12 then achieve(profile, "Abyss", out) end
	if profile.Explore.Distance >= 5000 then achieve(profile, "Marathon", out) end
	return out
end

-- Resume pour le client (carte, onglet EXPLORATION, HumanDex)
function Exploration.summary(profile)
	local e = profile.Explore
	local regions = {}
	for _, id in ipairs(Biomes.Order) do
		local st = regionState(e, id)
		local ok, why = Exploration.canFish(profile, id)
		local travel = Exploration.canTravel(profile, id)
		local objectives = {}
		for _, oid in ipairs(Biomes.ObjectiveOrder) do
			local def = Biomes.Objectives[oid]
			local progress
			if oid == "Captures" then progress = math.min(st.Captures, def.Count) .. "/" .. def.Count
			elseif oid == "Perfect" then progress = math.min(st.Perfect, def.Count) .. "/" .. def.Count end
			local text = def.Text
			if oid == "Mutation" then
				local m = Biomes.Regions[id].Mutation and Catalog.find(Catalog.Mutations, Biomes.Regions[id].Mutation)
				text = m and ("Trouver la mutation " .. m.Label) or "Capturer un humain muté ici"
			end
			table.insert(objectives, { Id = oid, Text = text, Done = objectiveDone(profile, id, oid), Progress = progress })
		end
		if Biomes.Regions[id].Lure then
			table.insert(objectives,{Id="Local",Text="Trois prises locales • 4 leurres",Progress=math.min(st.Captures,3).."/3",Done=st.LocalPrize or false})
		end
		local n, total = Exploration.completion(profile, id)
		table.insert(regions, {
			Id = id, Discovered = e.Discovered[id] ~= nil, CanFish = ok, Why = why, CanTravel = travel == true,
			Conditions = Exploration.conditionsText(id), Completion = math.floor(n / total * 100), Objectives = objectives,
			Captures = st.Captures, Best=st.Best, Jobs=st.Jobs,
		})
	end
	local achievements = {}
	for _, id in ipairs(Biomes.AchievementOrder) do
		table.insert(achievements, { Id = id, Done = e.Achievements[id] ~= nil })
	end
	local secrets = {}
	for _, id in ipairs(Biomes.SecretOrder) do secrets[id] = Exploration.secretHintLevel(profile, id) end
	local found, total = Exploration.dexTotals(profile)
	return {
		Level = e.Level, XP = e.XP, Next = Biomes.xpToNext(e.Level), Max = Biomes.MaxLevel, Swim = Biomes.swimStats(e.Swim),
		Animals=e.Animals,Places=e.Places,Distance = math.floor(e.Distance), Regions = regions, Achievements = achievements, SecretHints = secrets,
		DexFound = found, DexTotal = total,
	}
end

return Exploration
