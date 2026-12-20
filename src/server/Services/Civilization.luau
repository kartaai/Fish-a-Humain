-- Fish a Human! P4 · civilisation : ages, travail des habitants, ressources, batiments, technologies,
-- fabrication d'appats et evenements. Tout est calcule ici, cote serveur.
-- Production agregee : un debit par ressource, applique par horodatage (LastTick), jamais par habitant et par image.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Catalog = require(shared:WaitForChild("Catalog"))
local CC = require(shared:WaitForChild("CivCatalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local City = require(script.Parent:WaitForChild("City"))
local Biomes = require(shared:WaitForChild("Biomes"))

local Civilization = {}

-- P5 : bonus des specialisations et des secrets installes (cumul plafonne par Biomes.SpecCap).
-- Un habitant commun experimente reste utile : ces bonus multiplient la production de toute la ville
-- mais ne remplacent pas le travail de base, qui depend de la rarete, de l'experience et de l'aptitude.
function Civilization.specBonus(profile)
	local sum = {}
	for id in pairs(City.installedIndex(profile)) do
		local f = profile.Humans[id]
		local def = f and Biomes.species(f.Secret or f.Spec or "")
		if def and def.Civ then
			for k, v in pairs(def.Civ) do sum[k] = (sum[k] or 0) + v end
		end
	end
	for k, v in pairs(sum) do sum[k] = math.min(Biomes.SpecCap[k] or 0.3, v) end
	return sum
end

-- ===== Donnees =====
function Civilization.newCiv(now)
	return {
		Age = 1,
		Res = { Food = 0, Materials = 0, Energy = 0, Research = 0 },
		Levels = {}, -- niveau par batiment ; les batiments P2 sont au niveau 1 par defaut
		Techs = {},
		Crafts = {}, -- { Recipe, Ends, Count }
		Events = {}, -- { Id, Ends, Building? }
		NextEventAt = 0,
		LastTick = now or os.time(),
	}
end

-- Complete un profil (nouveau ou migre) sans rien effacer
function Civilization.ensure(profile, now)
	local c = profile.Civ
	if type(c) ~= "table" then
		profile.Civ = Civilization.newCiv(now)
		return profile.Civ
	end
	local d = Civilization.newCiv(now)
	for k, v in pairs(d) do
		if c[k] == nil then c[k] = v end
	end
	for _, r in ipairs(CC.ResourceOrder) do c.Res[r] = tonumber(c.Res[r]) or 0 end
	c.Age = math.clamp(tonumber(c.Age) or 1, 1, #CC.Ages)
	return c
end

local function techSum(profile, field)
	local t = 0
	for id in pairs(profile.Civ.Techs) do
		local def = CC.Techs[id]
		if def and def[field] then t += def[field] end
	end
	return t
end
Civilization.techSum = techSum

function Civilization.level(profile, bid)
	local def = CC.Buildings[bid]
	local l = profile.Civ.Levels[bid]
	if l == nil then return def and def.Legacy and 1 or 0 end
	return l
end

-- Habitants installes (ceux qui travaillent)
function Civilization.workers(profile)
	local list, byJob = {}, {}
	for id in pairs(City.installedIndex(profile)) do
		local f = profile.Humans[id]
		table.insert(list, f)
		byJob[f.Job] = (byJob[f.Job] or 0) + 1
	end
	return list, byJob
end

function Civilization.efficiency(profile, fiche)
	local apt = Catalog.find(Catalog.Aptitudes, fiche.Aptitude)
	local lvl = CC.workLevel(fiche.WorkSeconds)
	return (CC.RarityEff[fiche.Rarity] or 1) * (CC.MutationEff[fiche.Mutation] or 1) * (apt and apt.Mult or 1)
		* (1 + CC.WorkLevelBonus * (lvl - 1)) * (1 + techSum(profile, "Efficiency"))
end

local function activeEvents(profile, now)
	local list = {}
	for _, e in ipairs(profile.Civ.Events) do
		if e.Ends > now then table.insert(list, e) end
	end
	return list
end

function Civilization.isBroken(profile, bid, now)
	for _, e in ipairs(activeEvents(profile, now or os.time())) do
		if e.Building == bid then return true end
	end
	return false
end

-- Un batiment fonctionne s'il est construit, a ses habitants et n'est pas en panne
function Civilization.staffed(profile, bid, byJob)
	local def = CC.Buildings[bid]
	if def.Legacy then return City.isActive(profile, bid) end
	if not byJob then byJob = select(2, Civilization.workers(profile)) end
	local missing = {}
	for _, job in ipairs(def.Jobs) do
		if not byJob[job] then table.insert(missing, job) end
	end
	if def.AllJobs then return #missing == 0, missing end
	return #missing < #def.Jobs, missing
end

function Civilization.working(profile, bid, byJob, now)
	return Civilization.level(profile, bid) > 0 and (Civilization.staffed(profile, bid, byJob)) and not Civilization.isBroken(profile, bid, now)
end

function Civilization.storage(profile)
	return math.floor(CC.Ages[profile.Civ.Age].Storage * (1 + techSum(profile, "Storage")))
end

-- Debits par minute. withEvents : en jeu seulement (les absences ne subissent ni bonus ni malus d'evenement).
function Civilization.rates(profile, now, withEvents)
	now = now or os.time()
	local workers, byJob = Civilization.workers(profile)
	local base = { Food = 0, Materials = 0, Energy = 0, Research = 0 }
	for _, f in ipairs(workers) do
		local w = CC.Work[f.Job]
		if w then
			base[w.Resource] += CC.BasePerMinute * w.Base * Civilization.efficiency(profile, f)
			if w.Energy then base.Energy += w.Energy end
		end
	end
	local mult = { Food = 1, Materials = 1, Energy = 1, Research = 1 }
	local all = 1 + techSum(profile, "BoostAll")
	for id, def in pairs(CC.Techs) do
		if profile.Civ.Techs[id] and def.Boost then
			for r, v in pairs(def.Boost) do mult[r] += v end
		end
	end
	for r, v in pairs(Civilization.specBonus(profile)) do
		if mult[r] then mult[r] += v end
	end
	for _, bid in ipairs(CC.BuildingOrder) do
		local def = CC.Buildings[bid]
		if not def.Legacy and Civilization.working(profile, bid, byJob, now) then
			local lvl = Civilization.level(profile, bid)
			if def.Boost then
				for r, v in pairs(def.Boost) do mult[r] += v * lvl end
			end
			if def.Produce then
				for r, v in pairs(def.Produce) do base[r] += v * lvl end
			end
			if def.BoostAll then all += def.BoostAll * lvl end
		end
	end
	if withEvents then
		for _, e in ipairs(activeEvents(profile, now)) do
			local def = CC.Events[e.Id]
			if def.Mult then
				for r, v in pairs(def.Mult) do mult[r] *= v end
			end
			if def.MultAll then all *= def.MultAll end
		end
	end
	local out = {}
	for r, v in pairs(base) do out[r] = v * mult[r] * all end
	return out, byJob, #workers
end

-- Applique la production ecoulee depuis LastTick (plafond 8 h), une seule fois : LastTick avance aussitot.
-- Retourne les gains reels (apres plafond de stockage) et la duree prise en compte.
function Civilization.settle(profile, now, online)
	local c = profile.Civ
	now = now or os.time()
	local dt = math.clamp(now - (c.LastTick or now), 0, CC.OfflineMaxSeconds)
	c.LastTick = now
	if dt <= 0 then return {}, 0 end
	local r = Civilization.rates(profile, now, online)
	local cap = Civilization.storage(profile)
	local gains = {}
	for res, perMin in pairs(r) do
		local before = c.Res[res]
		c.Res[res] = math.min(cap, before + perMin * dt / 60)
		gains[res] = math.max(0, c.Res[res] - before)
	end
	-- Experience : chaque habitant installe progresse du temps travaille (une addition par habitant, 30 au plus)
	local xpMult = 1 + techSum(profile, "WorkXP")
	for id in pairs(City.installedIndex(profile)) do
		local f = profile.Humans[id]
		f.WorkSeconds = (f.WorkSeconds or 0) + dt * xpMult
	end
	-- Evenements termines retires
	local keep = {}
	for _, e in ipairs(c.Events) do
		if e.Ends > now then table.insert(keep, e) end
	end
	c.Events = keep
	return gains, dt
end

-- ===== Couts et paiements =====
local function scaled(cost, factor)
	local out = {}
	for k, v in pairs(cost) do out[k] = math.ceil(v * factor) end
	return out
end

function Civilization.canPay(profile, cost)
	for k, v in pairs(cost) do
		local have = k == "Coins" and profile.Coins or profile.Civ.Res[k] or 0
		if have < v then return false, k, v, have end
	end
	return true
end

function Civilization.pay(profile, cost)
	local ok = Civilization.canPay(profile, cost)
	if not ok then return false end
	for k, v in pairs(cost) do
		if k == "Coins" then
			profile.Coins -= v
			profile.Spent = (profile.Spent or 0) + v
		else
			profile.Civ.Res[k] -= v
		end
	end
	return true
end

function Civilization.costText(cost)
	local parts = {}
	for _, k in ipairs({ "Coins", "Food", "Materials", "Energy", "Research" }) do
		if cost[k] then table.insert(parts, cost[k] .. " " .. CC.Resources[k].Short) end
	end
	return table.concat(parts, " · ")
end

local function missingText(profile, cost)
	local ok, k, need, have = Civilization.canPay(profile, cost)
	if ok then return nil end
	return ("%s insuffisant (%d / %d)."):format(CC.Resources[k].Label, math.floor(have), need)
end

function Civilization.buildDiscount(profile)
	local _, byJob = Civilization.workers(profile)
	return math.min(0.15, (byJob.Architect or 0) * CC.Work.Architect.BuildDiscount) + techSum(profile, "BuildDiscount")
end

-- Cout du prochain niveau (nil si niveau maximal)
function Civilization.buildCost(profile, bid)
	local def = CC.Buildings[bid]
	local lvl = Civilization.level(profile, bid)
	if lvl >= CC.MaxLevel then return nil end
	local steps = def.Legacy and (lvl - 1) or lvl
	return scaled(def.Cost, CC.LevelCostMult ^ steps * (1 - Civilization.buildDiscount(profile)))
end

-- ===== Actions (renvoient ok, message) =====
function Civilization.build(profile, bid)
	local def = CC.Buildings[bid]
	if not def then return false end
	if profile.Civ.Age < def.Age then return false, ("Disponible à l'âge %d (%s)."):format(def.Age, CC.Ages[def.Age].Label) end
	if def.Legacy and not (profile.Opened[bid] or City.isActive(profile, bid)) then return false, "Ouvre d'abord ce bâtiment avec ses deux métiers." end
	local cost = Civilization.buildCost(profile, bid)
	if not cost then return false, "Niveau maximal atteint." end
	local miss = missingText(profile, cost)
	if miss then return false, miss end
	Civilization.pay(profile, cost)
	local lvl = Civilization.level(profile, bid) + 1
	profile.Civ.Levels[bid] = lvl
	local label = def.Label or Catalog.building(bid).Label
	local staffed = Civilization.staffed(profile, bid)
	return true, ("%s niveau %d.%s"):format(label, lvl, staffed and "" or " Installe un habitant du bon métier pour qu'il fonctionne.")
end

function Civilization.research(profile, tid)
	local def = CC.Techs[tid]
	if not def then return false end
	if profile.Civ.Techs[tid] then return false, "Technologie déjà découverte." end
	if profile.Civ.Age < def.Age then return false, ("Disponible à l'âge %d (%s)."):format(def.Age, CC.Ages[def.Age].Label) end
	local miss = missingText(profile, def.Cost)
	if miss then return false, miss end
	Civilization.pay(profile, def.Cost)
	profile.Civ.Techs[tid] = true
	return true, def.Label .. " découverte : " .. def.Effect .. "."
end

-- Conditions de l'age suivant, detaillees pour l'interface
function Civilization.ageStatus(profile)
	local nextDef = CC.Ages[profile.Civ.Age + 1]
	if not nextDef then return nil end
	local _, _, workers = Civilization.rates(profile)
	local techs = {}
	local techsOk = true
	for _, t in ipairs(nextDef.Need.Techs) do
		local have = profile.Civ.Techs[t] == true
		techsOk = techsOk and have
		table.insert(techs, { Id = t, Label = CC.Techs[t].Label, Done = have })
	end
	return {
		Age = nextDef.Id, Label = nextDef.Label, Cost = nextDef.Need.Cost, CostOk = Civilization.canPay(profile, nextDef.Need.Cost),
		Workers = workers, WorkersNeed = nextDef.Need.Workers, Techs = techs, TechsOk = techsOk,
	}
end

function Civilization.advance(profile)
	local st = Civilization.ageStatus(profile)
	if not st then return false, "Ta civilisation est déjà à l'âge final." end
	if st.Workers < st.WorkersNeed then return false, ("Il faut %d habitants actifs (tu en as %d)."):format(st.WorkersNeed, st.Workers) end
	if not st.TechsOk then
		local miss = {}
		for _, t in ipairs(st.Techs) do
			if not t.Done then table.insert(miss, t.Label) end
		end
		return false, "Technologies manquantes : " .. table.concat(miss, ", ") .. "."
	end
	local miss = missingText(profile, st.Cost)
	if miss then return false, miss end
	Civilization.pay(profile, st.Cost)
	profile.Civ.Age = st.Age
	return true, ("Nouvel âge : %s ! Nouveaux bâtiments et technologies disponibles."):format(st.Label)
end

-- ===== Fabrication d'appats =====
function Civilization.craftSlots(profile)
	local lvl = Civilization.level(profile, "BaitFactory")
	if lvl <= 0 then return 0 end
	return lvl >= 3 and 2 or 1
end

function Civilization.craftSeconds(profile, rid)
	local def = CC.Recipes[rid]
	local _, byJob = Civilization.workers(profile)
	local cut = 0.1 * (Civilization.level(profile, "BaitFactory") - 1)
		+ math.min(0.3, (byJob.Cook or 0) * CC.Work.Cook.CraftSpeed) + techSum(profile, "CraftSpeed")
		+ (Civilization.specBonus(profile).CraftSpeed or 0)
	return math.max(15, math.floor(def.Seconds * (1 - math.min(0.7, cut))))
end

function Civilization.recipeLock(profile, rid, fisherLevel)
	local def = CC.Recipes[rid]
	if not def then return "Recette inconnue." end
	if Civilization.level(profile, "BaitFactory") < def.Factory then return ("Manufacture d'appâts niveau %d requise."):format(def.Factory) end
	if def.Tech and not profile.Civ.Techs[def.Tech] then return "Technologie requise : " .. CC.Techs[def.Tech].Label .. "." end
	local item = FC.Consumables[def.Item]
	if fisherLevel < item.Level then return ("Niveau de pêcheur %d requis pour cet appât."):format(item.Level) end
	return nil
end

function Civilization.craft(profile, rid, fisherLevel, now)
	local lock = Civilization.recipeLock(profile, rid, fisherLevel)
	if lock then return false, lock end
	local _, byJob = Civilization.workers(profile)
	if not Civilization.working(profile, "BaitFactory", byJob, now) then return false, "La manufacture ne fonctionne pas (cuisinier installé requis, pas de panne)." end
	if #profile.Civ.Crafts >= Civilization.craftSlots(profile) then return false, "Toutes les fabrications sont occupées." end
	local def = CC.Recipes[rid]
	local miss = missingText(profile, def.Cost)
	if miss then return false, miss end
	Civilization.pay(profile, def.Cost)
	local count = def.Count + techSum(profile, "CraftBonus")
	local secs = Civilization.craftSeconds(profile, rid)
	table.insert(profile.Civ.Crafts, { Recipe = rid, Ends = now + secs, Count = count })
	return true, ("Fabrication lancée : %d %s dans %d s."):format(count, FC.Consumables[def.Item].Label, secs)
end

-- Recupere les fabrications terminees dans l'inventaire de P3
function Civilization.collect(profile, now)
	local keep, got = {}, {}
	for _, job in ipairs(profile.Civ.Crafts) do
		if job.Ends <= now then
			local item = CC.Recipes[job.Recipe].Item
			profile.Consumables[item] = (profile.Consumables[item] or 0) + job.Count
			table.insert(got, job.Count .. " " .. FC.Consumables[item].Label)
		else
			table.insert(keep, job)
		end
	end
	profile.Civ.Crafts = keep
	return got
end

-- ===== Evenements (en jeu seulement) =====
local function pickEvent(rng)
	local total = 0
	for _, id in ipairs(CC.EventOrder) do total += CC.Events[id].Weight end
	local roll = rng:NextNumber() * total
	for _, id in ipairs(CC.EventOrder) do
		roll -= CC.Events[id].Weight
		if roll <= 0 then return id end
	end
	return CC.EventOrder[1]
end

-- Declenche un evenement si l'heure est venue ; force = Id impose (tests). Retourne le message ou nil.
function Civilization.maybeEvent(profile, now, rng, force)
	local c = profile.Civ
	rng = rng or Random.new()
	if not force then
		if c.NextEventAt == 0 then
			c.NextEventAt = now + CC.FirstEventDelay
			return nil
		end
		if now < c.NextEventAt then return nil end
		local _, _, workers = Civilization.rates(profile, now)
		c.NextEventAt = now + rng:NextInteger(CC.EventEvery[1], CC.EventEvery[2])
		if workers == 0 then return nil end
	end
	local id = force or pickEvent(rng)
	local def = CC.Events[id]
	if def.Instant then
		local cap = Civilization.storage(profile)
		local parts = {}
		for r, v in pairs(def.Instant) do
			local amount = v * c.Age
			c.Res[r] = math.min(cap, c.Res[r] + amount)
			table.insert(parts, "+" .. amount .. " " .. CC.Resources[r].Label:lower())
		end
		return ("%s : %s."):format(def.Label, table.concat(parts, ", "))
	end
	local ev = { Id = id, Ends = now + def.Seconds }
	if def.Breakdown then
		local _, byJob = Civilization.workers(profile)
		local candidates = {}
		for _, bid in ipairs(CC.BuildingOrder) do
			if not CC.Buildings[bid].Legacy and Civilization.working(profile, bid, byJob, now) then table.insert(candidates, bid) end
		end
		if #candidates == 0 then return nil end -- rien a mettre en panne : evenement annule
		ev.Building = candidates[rng:NextInteger(1, #candidates)]
		table.insert(c.Events, ev)
		return ("%s : %s arrêté(e) %d s. Réparation : %s"):format(def.Label, CC.Buildings[ev.Building].Label, def.Seconds, Civilization.costText(def.RepairCost))
	end
	table.insert(c.Events, ev)
	return ("%s : %s."):format(def.Label, def.Text)
end

function Civilization.repair(profile, now)
	for i, e in ipairs(profile.Civ.Events) do
		if e.Building and e.Ends > now then
			local cost = CC.Events[e.Id].RepairCost
			local miss = missingText(profile, cost)
			if miss then return false, miss end
			Civilization.pay(profile, cost)
			table.remove(profile.Civ.Events, i)
			return true, CC.Buildings[e.Building].Label .. " réparé(e)."
		end
	end
	return false, "Aucune panne en cours."
end

-- ===== Effets sur la peche =====
function Civilization.noticeBonus(profile)
	local _, byJob = Civilization.workers(profile)
	return techSum(profile, "Notice") + math.min(6, (byJob.Optician or 0) * CC.Work.Optician.Notice)
end
function Civilization.lineTime(profile) return techSum(profile, "LineTime") end
function Civilization.luck(profile) return techSum(profile, "Luck") end

-- ===== Resume pour l'interface =====
function Civilization.summary(profile, now)
	now = now or os.time()
	local c = profile.Civ
	local rates, byJob, workers = Civilization.rates(profile, now, true)
	local res = {}
	for _, r in ipairs(CC.ResourceOrder) do
		table.insert(res, { Id = r, Amount = math.floor(c.Res[r]), PerMinute = math.floor(rates[r] * 10 + 0.5) / 10 })
	end
	local buildings = {}
	for _, bid in ipairs(CC.BuildingOrder) do
		local def = CC.Buildings[bid]
		local staffed, missing = Civilization.staffed(profile, bid, byJob)
		local cost = Civilization.buildCost(profile, bid)
		table.insert(buildings, {
			Id = bid, Label = def.Label or Catalog.building(bid).Label, Level = Civilization.level(profile, bid), Max = CC.MaxLevel,
			Age = def.Age, Locked = c.Age < def.Age or (def.Legacy and not (profile.Opened[bid] or staffed)), Staffed = staffed, Missing = missing,
			Broken = Civilization.isBroken(profile, bid, now), Effect = def.Effect, Cost = cost and Civilization.costText(cost) or nil,
			CanPay = cost ~= nil and Civilization.canPay(profile, cost),
		})
	end
	local techs = {}
	for _, tid in ipairs(CC.TechOrder) do
		local def = CC.Techs[tid]
		table.insert(techs, { Id = tid, Label = def.Label, Age = def.Age, Effect = def.Effect, Done = c.Techs[tid] == true,
			Locked = c.Age < def.Age, Cost = Civilization.costText(def.Cost), CanPay = Civilization.canPay(profile, def.Cost) })
	end
	local recipes = {}
	for _, rid in ipairs(CC.RecipeOrder) do
		local def = CC.Recipes[rid]
		table.insert(recipes, { Id = rid, Item = def.Item, Count = def.Count + techSum(profile, "CraftBonus"), Seconds = Civilization.craftSeconds(profile, rid),
			Cost = Civilization.costText(def.Cost), Lock = Civilization.recipeLock(profile, rid, profile.Fisher.Level), CanPay = Civilization.canPay(profile, def.Cost) })
	end
	local crafts = {}
	for _, j in ipairs(c.Crafts) do
		table.insert(crafts, { Recipe = j.Recipe, Item = CC.Recipes[j.Recipe].Item, Count = j.Count, Left = math.max(0, j.Ends - now) })
	end
	local events = {}
	for _, e in ipairs(activeEvents(profile, now)) do
		local def = CC.Events[e.Id]
		table.insert(events, { Id = e.Id, Label = def.Label, Text = def.Text, Left = e.Ends - now, Building = e.Building and CC.Buildings[e.Building].Label,
			Repair = e.Building and Civilization.costText(def.RepairCost) })
	end
	local people = {}
	for id in pairs(City.installedIndex(profile)) do
		local f = profile.Humans[id]
		local lvl = CC.workLevel(f.WorkSeconds)
		local w = CC.Work[f.Job]
		local sp = Biomes.species(f.Secret or f.Spec or "")
		local mut = Catalog.find(Catalog.Mutations, f.Mutation)
		table.insert(people, { Id = id, Job = f.Job, Rarity = f.Rarity, Mutation = f.Mutation, MutationLabel = mut and mut.Label or f.Mutation, Level = lvl,
			Name = sp and sp.Label or nil, SpecText = sp and sp.CivText or nil,
			Eff = math.floor(Civilization.efficiency(profile, f) * 100) / 100,
			Contribution = math.floor(CC.BasePerMinute * w.Base * Civilization.efficiency(profile, f) * 10) / 10, Resource = w.Resource,
			NextIn = lvl < CC.WorkLevelMax and math.max(0, math.ceil((CC.workLevelSeconds(lvl + 1) - (f.WorkSeconds or 0)) / 60)) or nil })
	end
	table.sort(people, function(a, b) return a.Contribution > b.Contribution end)
	return {
		Age = c.Age, AgeLabel = CC.Ages[c.Age].Label, MaxAge = #CC.Ages, Storage = Civilization.storage(profile), Resources = res,
		Workers = workers, Buildings = buildings, Techs = techs, Recipes = recipes, Crafts = crafts, CraftSlots = Civilization.craftSlots(profile),
		Events = events, People = people, Next = Civilization.ageStatus(profile),
		Fishing = { Notice = Civilization.noticeBonus(profile), LineTime = Civilization.lineTime(profile), Luck = Civilization.luck(profile) },
		SpecBonus = Civilization.specBonus(profile),
	}
end

return Civilization
