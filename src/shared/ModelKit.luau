-- Fish a Human! P5.4 · construit les modeles Maisons V3 et la canne a partir de HouseModels (genere depuis Blender).
-- Gabarits construits une seule fois puis clones ; la geometrie statique est fusionnee par materiau (UnionAsync, serveur).
local HM = require(script.Parent:WaitForChild("HouseModels"))

local Kit = {}
local SHAPES = { C = Enum.PartType.Cylinder, S = Enum.PartType.Ball }
local rad = math.rad

-- Construit les pieces dans un Model ; les petits accessoires vont dans un sous-modele "Details" (masque au loin).
function Kit.build(parts, name)
	local model = Instance.new("Model")
	model.Name = name
	local details = Instance.new("Model")
	details.Name = "Details"
	details.Parent = model
	for _, q in ipairs(parts) do
		local p = q[1] == "W" and Instance.new("WedgePart") or Instance.new("Part")
		if SHAPES[q[1]] then p.Shape = SHAPES[q[1]] end
		p.Name = q[15]
		p.Size = Vector3.new(q[2], q[3], q[4])
		p.CFrame = CFrame.new(q[5], q[6], q[7]) * CFrame.Angles(rad(q[8]), rad(q[9]), rad(q[10]))
		p.Color = HM.Palette[q[11]]
		p.Material = Enum.Material[HM.Materials[q[12]]]
		p.Transparency = q[14]
		p.Anchored, p.CanCollide, p.CanTouch = true, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if q[13] == 1 then
			p.CanQuery, p.CastShadow = false, false
			p.Parent = details
		else
			p.Parent = model
		end
	end
	model.WorldPivot = CFrame.identity
	return model
end

local templates, folder = {}, nil

-- Fusionne les pieces opaques d'un meme materiau (les couleurs d'origine sont gardees : UsePartColor = false)
local function merge(model)
	local groups = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") and p.Transparency == 0 and p.Material ~= Enum.Material.Neon then
			groups[p.Material] = groups[p.Material] or {}
			table.insert(groups[p.Material], p)
		end
	end
	for mat, list in pairs(groups) do
		if #list >= 2 then
			local ok, union = pcall(function()
				return list[1]:UnionAsync({ table.unpack(list, 2) }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
			end)
			if ok and union then
				union.Name, union.UsePartColor = "Body_" .. mat.Name, false
				union.Anchored, union.CanCollide, union.CanTouch = true, false, false
				union.Parent = model
				for _, p in ipairs(list) do p:Destroy() end
			end
		end
	end
end

-- Gabarit d'une maison (metier, age) : construit tout de suite, fusionne en arriere-plan (une seule fois par gabarit)
function Kit.houseTemplate(job, age)
	local key = job .. "_" .. age
	local t = templates[key]
	if t then return t end
	local ages = HM.Houses[job]
	if not ages then return nil end
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "FAH_HouseTemplates"
		folder.Parent = game:GetService("ServerStorage")
	end
	t = Kit.build(ages[math.clamp(age, 1, 3)], key)
	t.Parent = folder
	templates[key] = t
	task.spawn(function()
		local copy = t:Clone()
		copy.Parent = folder
		merge(copy)
		templates[key] = copy
		t:Destroy()
	end)
	return t
end

Kit.Rod = HM.Rod
return Kit
