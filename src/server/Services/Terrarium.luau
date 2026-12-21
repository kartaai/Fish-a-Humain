-- Fish a Human! P5.3 · terrariums construits depuis le modele Blender (shared/TerrariumData, genere par
-- sources/terrarium/build_terrarium.py) : dome, socle metallique, sol, place, chemins, dalles, entree des bulles, relief Terrain.
-- Pieces Roblox simples (aucun maillage a envoyer) ; seuls le dome, le socle et le sol ont des collisions.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("TerrariumData"))

local Terrarium = {}
Terrarium.Data = Data

local SHAPES = { Block = "Part", Ball = "Part", Cylinder = "Part", Wedge = "WedgePart" }
local PART_TYPE = { Block = Enum.PartType.Block, Ball = Enum.PartType.Ball, Cylinder = Enum.PartType.Cylinder }
local TERRAIN_MAT = { G = Enum.Material.Grass, S = Enum.Material.Sand, R = Enum.Material.Rock }

local function cframeOf(p, origin)
	local r, pos = p.Rot, p.Pos
	return CFrame.new(origin.X + pos[1], origin.Y + pos[2], origin.Z + pos[3],
		r[1][1], r[2][1], r[3][1], r[1][2], r[2][2], r[3][2], r[1][3], r[2][3], r[3][3])
end

-- Construit le terrarium i au centre c (sol interieur) dans parent ; renvoie le dome (verre)
function Terrarium.build(parent, i, c)
	local model = Instance.new("Model")
	model.Name = "Terrarium_" .. i
	local dome
	for _, p in ipairs(Data.Parts) do
		local part = Instance.new(SHAPES[p.Shape])
		if PART_TYPE[p.Shape] then part.Shape = PART_TYPE[p.Shape] end
		part.Name = p.Name
		part.Size = Vector3.new(p.Size[1], p.Size[2], p.Size[3])
		part.CFrame = cframeOf(p, c)
		part.Color = Color3.fromRGB(p.Color[1], p.Color[2], p.Color[3])
		part.Material = Enum.Material[p.Material]
		part.Transparency = p.Transparency
		part.Anchored, part.CanCollide, part.CanTouch = true, p.Collide, false
		part.CanQuery = p.Collide
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if p.Transparency > 0 or p.Material == "Neon" then part.CastShadow = false end
		if p.Light then
			local l = Instance.new(p.Light.Kind)
			l.Color, l.Range, l.Brightness, l.Shadows = part.Color, p.Light.Range, p.Light.Brightness, false
			l.Parent = part
		end
		if p.Name == "Dome" then
			part.Name = "Terrarium" .. i -- nom historique (ambiance, recherches par nom)
			part.Reflectance = 0.04
			dome = part
		end
		part.Parent = model
	end
	model.Parent = parent
	return dome, model
end

-- Interieur sans eau, puis relief en Terrain (buttes, pied du dome, talus de sable autour du socle)
function Terrarium.terrain(terrain, c)
	terrain:FillBall(c + Vector3.new(0, 4, 0), Data.Radius - 1, Enum.Material.Air)
	for _, h in ipairs(Data.Hills or {}) do -- collines (calottes de sphere sous le sol)
		terrain:FillBall(c + Vector3.new(h[1], h[2], h[3]), h[4], Enum.Material.Grass)
	end
	local step = Data.Relief.Step
	for k, cell in ipairs(Data.Relief.Cells) do
		local h = cell[3]
		local bottom = -2
		if h > bottom + 0.5 then
			terrain:FillBlock(CFrame.new(c.X + cell[1], c.Y + (bottom + h) / 2, c.Z + cell[2]), Vector3.new(step, h - bottom, step), TERRAIN_MAT[cell[4]] or Enum.Material.Grass)
		end
		if k % 120 == 0 then task.wait() end
	end
end

-- Repere de l'entree des bulles, en monde
function Terrarium.gate(c)
	local g = Data.Layout.Gate
	local function v(t) return c + Vector3.new(t[1], t[2], t[3]) end
	return v(g.Outside), v(g.Door), v(g.Inside)
end

return Terrarium
