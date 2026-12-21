-- Fish a Human! P2-P4 · ville sous cloche (C01-C03) : regles (places, batiments, revenus) et description publique.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local CC = require(shared:WaitForChild("CivCatalog"))
local HumanFactory = require(script.Parent:WaitForChild("HumanFactory"))
local Production=require(script.Parent.Production)
local Prestige=require(script.Parent.PrestigeService)
local City = {}

-- ===== Regles (pures, testables) =====

-- Liste des places debloquees : { pos = Vector3 relatif a la parcelle, house = taille, district = index }
function City.slots(profile)
	local list = {}
	for d = 1, math.min(profile.Districts, #Catalog.Districts) do
		local def = Catalog.Districts[d]
		for k, p in ipairs(def.Slots) do
			table.insert(list, { pos = p, house = def.House, district = d, yaw = def.Yaws and def.Yaws[k] or 0 })
		end
	end
	return list
end

function City.slotCount(profile)
	return #City.slots(profile)
end

-- Id installe -> index de place
function City.installedIndex(profile)
	local map = {}
	for k, id in pairs(profile.Slots) do
		if profile.Humans[id] then map[id] = tonumber(k) end
	end
	return map
end

function City.counts(profile)
	local installed, total = 0, 0
	for _ in pairs(profile.Humans) do total += 1 end
	for k, id in pairs(profile.Slots) do
		if profile.Humans[id] and tonumber(k) <= City.slotCount(profile) then installed += 1 end
	end
	return installed, total - installed
end

function City.freeSlot(profile)
	for i = 1, City.slotCount(profile) do
		local id = profile.Slots[tostring(i)]
		if not id or not profile.Humans[id] then return i end
	end
	return nil
end

-- Batiments : pour chaque metier requis, l'habitant installe au meilleur multiplicateur.
-- Les metiers des batiments sont disjoints : une meme personne ne produit jamais dans deux batiments.
function City.buildings(profile)
	local best = {}
	for id, k in pairs(City.installedIndex(profile)) do
		local f = profile.Humans[id]
		local m = Production.efficiency(profile,f)
		if k and (not best[f.Job] or m > best[f.Job].mult) then best[f.Job] = { fiche = f, mult = m } end
	end
	local out = {}
	for _, def in ipairs(Catalog.Buildings) do
		local workers, missing, multSum = {}, {}, 0
		for _, job in ipairs(def.Jobs) do
			if best[job] then
				workers[job] = best[job].fiche
				multSum += best[job].mult
			else
				table.insert(missing, job)
			end
		end
		table.insert(out, { def = def, workers = workers, missing = missing, active = #missing == 0, mult = math.min(Production.TeamCap,multSum / #def.Jobs) })
	end
	return out
end

function City.isActive(profile, buildingId)
	for _, b in ipairs(City.buildings(profile)) do
		if b.def.Id == buildingId then return b.active end
	end
	return false
end

-- Revenu en coquillages par seconde
function City.ratePerSecond(profile)
	local perMinute = 0
	for id in pairs(City.installedIndex(profile)) do
		perMinute += Production.individual(profile,profile.Humans[id],Catalog.Economy.BasePerMinute)
	end
	for _, b in ipairs(City.buildings(profile)) do
		if b.active then
			-- P4 : niveau du batiment (+30 % par niveau au-dela du premier)
			local lvl = profile.Civ and profile.Civ.Levels and profile.Civ.Levels[b.def.Id] or 1
			perMinute += b.def.PerMinute * b.mult * (1 + 0.3 * (lvl - 1))
		end
	end
	return perMinute / 60
end

function City.districtPrice(profile)
	local nextDef = Catalog.Districts[profile.Districts + 1]
	if not nextDef then return nil end
	local discount = 0
	for _, b in ipairs(City.buildings(profile)) do
		if b.active and b.def.DistrictDiscount then discount = math.max(discount, b.def.DistrictDiscount) end
	end
	return math.floor(nextDef.Price * (1 - discount)), nextDef
end

function City.noticeBonus(profile)
	local bonus = 0
	for _, b in ipairs(City.buildings(profile)) do
		if b.active and b.def.NoticeBonus then bonus += b.def.NoticeBonus end
	end
	return bonus
end

function City.baitUnlocked(profile, bait)
	local def = Config.Baits[bait]
	return def ~= nil and (def.Unlock == nil or profile.Opened[def.Unlock] == true)
end

-- ===== Description de la ville =====


function City.slotWorld(plotPos,profile,index)
	local s=City.slots(profile)[index]
	return s and plotPos+s.pos or plotPos, s and s.house or 6
end

-- Replicate a public description only. Cash, inventory and decision logic stay private.
function City.render(session)
	local p,folder=session.profile,session.cityFolder
	local homes,levels={},{}
	for id,k in pairs(City.installedIndex(p)) do
		local f=p.Humans[id]
		table.insert(homes,{k,f.Job,f.Mutation,id,f.Rarity,f.SkinId,f.FirstName,f.Region or "Start"})
	end
	table.sort(homes,function(a,b) return a[1]<b[1] end)
	for _,bid in ipairs(CC.BuildingOrder) do levels[bid]=p.Civ and p.Civ.Levels[bid] or 0 end
	for _,b in ipairs(City.buildings(p)) do
		local key=b.def.Id
		levels[key]=(b.active or (p.Opened and p.Opened[key])) and math.max(1,levels[key]) or 0
	end
	local state=game.HttpService:JSONEncode({homes=homes,age=p.Civ and p.Civ.Age or 1,
		owner=session.ownerName,display=p.Public and Prestige.display(p) or {},levels=levels,decor=p.Decor,districts=p.Districts})
	if state~=session.lastCity then
		session.lastCity=state
		folder:SetAttribute("CityState",state)
	end
end
return City
