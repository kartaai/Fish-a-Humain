-- Fish a Human! P2-P4 · ville sous cloche (C01-C03) : regles (places, batiments, revenus) et rendu provisoire en blocs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local CC = require(shared:WaitForChild("CivCatalog"))
local HumanFactory = require(script.Parent:WaitForChild("HumanFactory"))
local NpcFactory = require(script.Parent:WaitForChild("NpcFactory"))

local City = {}

-- ===== Regles (pures, testables) =====

-- Liste des places debloquees : { pos = Vector3 relatif a la parcelle, house = taille, district = index }
function City.slots(profile)
	local list = {}
	for d = 1, math.min(profile.Districts, #Catalog.Districts) do
		local def = Catalog.Districts[d]
		for _, p in ipairs(def.Slots) do
			table.insert(list, { pos = p, house = def.House, district = d })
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
		local m = HumanFactory.multiplier(f)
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
		table.insert(out, { def = def, workers = workers, missing = missing, active = #missing == 0, mult = multSum / #def.Jobs })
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
		perMinute += Catalog.Economy.BasePerMinute * HumanFactory.multiplier(profile.Humans[id])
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

-- ===== Rendu provisoire (blocs) =====

local function block(parent, name, size, cf, color, transparency, shape)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Color = name, true, size, cf, color
	p.Transparency = transparency or 0
	p.CanCollide, p.CanTouch = false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
City.block = block

local function label(part, text, offset, color)
	local g = Instance.new("BillboardGui")
	g.Size, g.StudsOffset, g.AlwaysOnTop, g.Adornee = UDim2.fromOffset(240, 44), offset or Vector3.new(0, 5, 0), true, part
	g.MaxDistance = 260
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.TextScaled, l.Text = UDim2.fromScale(1, 1), 1, true, text
	l.TextColor3, l.Font, l.TextStrokeTransparency = color or Color3.new(1, 1, 1), Enum.Font.FredokaOne, 0.3
	l.Parent = g
	g.Parent = part
	return g
end

-- Position monde d'une place (sol de la maison)
function City.slotWorld(plotPos, profile, index)
	local s = City.slots(profile)[index]
	return s and plotPos + s.pos or plotPos, s and s.house or 6
end

-- Reconstruit la partie statique et place les habitants (modeles conserves par Id).
-- session : { plotPos, cityFolder, models = {}, profile, ownerName }
function City.render(session)
	local profile, c = session.profile, session.plotPos
	local folder = session.cityFolder
	local static = folder:FindFirstChild("Static")
	if static then static:Destroy() end
	static = Instance.new("Folder")
	static.Name = "Static"
	static.Parent = folder
	local humans = folder:FindFirstChild("Humans")
	if not humans then
		humans = Instance.new("Folder")
		humans.Name = "Humans"
		humans.Parent = folder
	end

	-- Le terrarium (verre, socle, air interieur) est permanent et construit par le serveur pour les 12 parcelles ;
	-- ici seulement le nom du proprietaire
	local sign = block(static, "OwnerSign", Vector3.new(1, 1, 1), CFrame.new(c + Vector3.new(0, 30, 0)), Color3.new(1, 1, 1), 1)
	label(sign, "Ville de " .. (session.ownerName or "?"), Vector3.new(0, 0, 0), Color3.fromRGB(255, 230, 120))

	-- Quartiers : sol pour les debloques, fantome + prix pour les suivants
	for d, def in ipairs(Catalog.Districts) do
		local minV, maxV = Vector3.new(math.huge, 0, math.huge), Vector3.new(-math.huge, 0, -math.huge)
		for _, p in ipairs(def.Slots) do
			minV = Vector3.new(math.min(minV.X, p.X - def.House / 2 - 1), 0, math.min(minV.Z, p.Z - def.House / 2 - 1))
			maxV = Vector3.new(math.max(maxV.X, p.X + def.House / 2 + 1), 0, math.max(maxV.Z, p.Z + def.House / 2 + 1))
		end
		local size = maxV - minV
		local center = c + (minV + maxV) / 2
		if d <= profile.Districts then
			block(static, "District" .. d, Vector3.new(size.X, 0.4, size.Z), CFrame.new(center + Vector3.new(0, 0.2, 0)), d == 1 and Color3.fromRGB(120, 190, 100) or Color3.fromRGB(110, 175, 120))
		else
			local ghost = block(static, "Locked" .. d, Vector3.new(size.X, 0.3, size.Z), CFrame.new(center + Vector3.new(0, 0.15, 0)), Color3.fromRGB(200, 200, 220), 0.7)
			if d == profile.Districts + 1 then
				local price = City.districtPrice(profile)
				label(ghost, def.Label .. " · " .. tostring(price) .. " coquillages", Vector3.new(0, 3, 0), Color3.fromRGB(200, 230, 255))
			end
		end
	end

	-- Maisons : occupees ou libres
	local index = City.installedIndex(profile)
	local byIndex = {}
	for id, k in pairs(index) do byIndex[k] = id end
	for i, s in ipairs(City.slots(profile)) do
		local p = c + s.pos
		if byIndex[i] then
			block(static, "House" .. i, Vector3.new(s.house, s.house * 0.6, s.house), CFrame.new(p + Vector3.new(0, s.house * 0.3 + 0.4, 0)), Color3.fromRGB(235, 200, 150))
			block(static, "Roof" .. i, Vector3.new(s.house + 1, 1, s.house + 1), CFrame.new(p + Vector3.new(0, s.house * 0.6 + 0.9, 0)), Color3.fromRGB(190, 70, 60))
		else
			block(static, "Free" .. i, Vector3.new(s.house - 1, 0.2, s.house - 1), CFrame.new(p + Vector3.new(0, 0.5, 0)), Color3.fromRGB(245, 245, 245), 0.4)
		end
	end

	-- Batiments : actifs en couleur, incomplets en fantome avec le metier manquant et l'indice d'appat
	for _, b in ipairs(City.buildings(profile)) do
		local def = b.def
		local p = c + def.Offset
		local body = block(static, def.Id, Vector3.new(11, 6, 8), CFrame.new(p + Vector3.new(0, 3.4, 0)), def.Color, b.active and 0 or 0.75)
		block(static, def.Id .. "Roof", Vector3.new(12, 1, 9), CFrame.new(p + Vector3.new(0, 6.9, 0)), Color3.fromRGB(250, 220, 90), b.active and 0 or 0.75)
		local text
		if b.active then
			text = def.Label:upper() .. " · actif"
		else
			local parts = {}
			for _, job in ipairs(b.missing) do
				local jd = Config.Jobs[job]
				table.insert(parts, jd.Label .. " (appât : " .. Config.Baits[jd.Bait].Label .. ")")
			end
			text = def.Label .. " · manque " .. table.concat(parts, ", ")
		end
		label(body, text, Vector3.new(0, 6, 0), b.active and Color3.new(1, 1, 1) or Color3.fromRGB(210, 210, 230))
	end

	-- P4 : batiments de la civilisation construits, sur un anneau a l'interieur du terrarium (nom et niveau affiches)
	local ring = { 15, 60, 120, 165, 180, 345 }
	local k = 0
	for _, bid in ipairs(CC.BuildingOrder) do
		local def = CC.Buildings[bid]
		if not def.Legacy then
			k += 1
			local lvl = profile.Civ and profile.Civ.Levels and profile.Civ.Levels[bid] or 0
			local angle = math.rad(ring[k] or 0)
			local p = c + Vector3.new(math.cos(angle) * 46, 0, math.sin(angle) * 46)
			if lvl > 0 then
				local h = 3 + lvl
				local body = block(static, "Civ_" .. bid, Vector3.new(6, h, 6), CFrame.new(p + Vector3.new(0, h / 2 + 0.4, 0)), Color3.fromRGB(120, 170, 220))
				block(static, "Civ_" .. bid .. "Roof", Vector3.new(7, 0.8, 7), CFrame.new(p + Vector3.new(0, h + 0.8, 0)), Color3.fromRGB(70, 110, 170))
				label(body, ("%s · niv %d"):format(def.Label, lvl), Vector3.new(0, h / 2 + 3, 0), Color3.fromRGB(190, 230, 255))
			end
		end
	end

	-- Decorations
	for i, decorId in ipairs(profile.Decor) do
		local def = Catalog.Decorations[decorId]
		local spot = Catalog.DecorSpots[i]
		if def and spot then
			local shape = decorId == "Fountain" and Enum.PartType.Cylinder or nil
			local cf = CFrame.new(c + spot + Vector3.new(0, def.Size.Y / 2 + 0.4, 0))
			if shape then cf = cf * CFrame.Angles(0, 0, math.pi / 2) end
			block(static, "Decor_" .. decorId, shape and Vector3.new(def.Size.Y, def.Size.X, def.Size.Z) or def.Size, cf, def.Color, 0, shape)
		end
	end

	-- Habitants : un modele par Id installe, devant sa maison ; les autres sont retires
	session.models = session.models or {}
	for id, model in pairs(session.models) do
		if not index[id] then
			model:Destroy()
			session.models[id] = nil
		end
	end
	for id, k in pairs(index) do
		local s = City.slots(profile)[k]
		if s then
			local model = session.models[id]
			if not model or not model.Parent then
				local npc = NpcFactory.build(profile.Humans[id])
				model = npc.model
				for _, d in ipairs(model:GetDescendants()) do
					if d:IsA("BasePart") then
						d.Anchored, d.CanCollide = true, false
					end
				end
				model.Name = id
				model.Parent = humans
				session.models[id] = model
			end
			model:PivotTo(CFrame.new(c + s.pos + Vector3.new(0, 3.4, s.house / 2 + 1.6)))
		end
	end
end

return City
