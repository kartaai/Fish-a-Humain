-- Fish a Human! · ile tropicale de depart, modelisee dans Blender (sources/ile/build_ile.py) et importee dans Studio.
-- Remplace l'ancienne plage rectangulaire. Construit au lancement :
--  * le sol en Terrain a partir de la carte de hauteurs Blender (plage, village, terrasses, colline, fondations sous l'eau),
--  * le decor statique (MeshParts importes, sans collision, couleurs et materiaux du manifeste),
--  * les volumes de collision (boites invisibles : batiments, rochers, troncs, muret),
--  * les elements animes (palmiers, parasols, stores, telescope, enseignes, portes) clones depuis leurs prototypes a squelette.
-- Les modeles importes vivent dans ReplicatedStorage.FishAHuman.Assets (IleStatique, IleAnime) ; copie dans sources/.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local StartIsland = {}

local function data()
	return require(script.Parent:WaitForChild("IleData"))
end

-- Repere Blender local -> monde Roblox
function StartIsland.toWorld(v)
	local D = data()
	return Vector3.new(D.Origin[1] + v[1], v[3], -v[2])
end

local function cframeOf(pos, rz)
	return CFrame.new(StartIsland.toWorld(pos)) * CFrame.Angles(0, rz or 0, 0)
end

-- L'importateur 3D de Studio tourne les FBX de Blender d'un demi-tour (X = -x, Z = +y) : on le compense
local FLIP = CFrame.Angles(0, math.pi, 0)

-- Plage emergee en Sandstone (couleur propre a l'ile) : le Sand reste la couleur sombre du fond marin (Ambiance)
local TERRAIN_MAT = { S = Enum.Material.Sandstone, W = Enum.Material.Sand, G = Enum.Material.Grass, R = Enum.Material.Rock, P = Enum.Material.Pavement }

local function buildTerrain(O)
	local D = data()
	local hm = D.Heightmap
	local terrain = workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Sandstone, Color3.fromRGB(226, 192, 134))
	terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(104, 178, 58))
	terrain:SetMaterialColor(Enum.Material.Pavement, Color3.fromRGB(222, 196, 156))
	local s = hm.Step
	for xi = 0, hm.NX - 1 do
		for yi = 0, hm.NY - 1 do
			local i = xi * hm.NY + yi + 1
			local h = hm.H[i]
			if h > O.Floor + 1 then
				local code = string.sub(hm.M, i, i)
				-- centre de voxel (grille Terrain de 4) : un bloc a cheval sur deux voxels ne remplace pas l'eau
				local raw = StartIsland.toWorld({ hm.X0 + xi * s, hm.Y0 + yi * s, 0 })
				local pos = Vector3.new(math.floor(raw.X / 4) * 4 + 2, 0, math.floor(raw.Z / 4) * 4 + 2)
				local top = math.min(4, h - O.Floor)
				local rockH = h - top - O.Floor
				if rockH > 0 then
					terrain:FillBlock(CFrame.new(pos.X, O.Floor + rockH / 2, pos.Z), Vector3.new(s, rockH, s), Enum.Material.Rock)
				end
				terrain:FillBlock(CFrame.new(pos.X, h - top / 2, pos.Z), Vector3.new(s, top, s), TERRAIN_MAT[code] or Enum.Material.Grass)
			end
		end
		if xi % 4 == 0 then task.wait() end
	end
end

local function buildStatic(parent, assets)
	local D = data()
	local src = assets:FindFirstChild("IleStatique")
	if not src then
		warn("[FAH] Ile : modele IleStatique introuvable dans Assets")
		return
	end
	local model = src:Clone()
	model.Name = "Static"
	local n = 0
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			local def = D.Static[p.Name]
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			if def then
				p.Color = Color3.fromRGB(def.Color[1], def.Color[2], def.Color[3])
				p.Material = Enum.Material[def.Material] or Enum.Material.SmoothPlastic
				if def.Material == "Glass" then p.Transparency = 0.35 end
				p.CFrame = CFrame.new(StartIsland.toWorld(def.Center)) * FLIP
				n += 1
			end
		end
	end
	model.Parent = parent
	return n
end

local function buildPhysics(parent)
	local D = data()
	local f = Instance.new("Folder")
	f.Name = "Physics"
	for _, def in ipairs(D.Physics) do
		local p = Instance.new("Part")
		p.Name = def[1]
		p.Size = Vector3.new(def[3][1], def[3][3], def[3][2])
		p.CFrame = cframeOf(def[2], def[4])
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, true, false, false, false
		p.Transparency = 1
		p.Parent = f
	end
	f.Parent = parent
end

local function colorOf(key)
	local c = data().Colors[key]
	return c and Color3.fromRGB(c[1][1], c[1][2], c[1][3]) or Color3.new(1, 1, 1)
end

-- Elements animes : clone du prototype a squelette, place, mis a l'echelle ; l'animation est faite par le client
local function buildAnimated(parent, assets)
	local D = data()
	local src = assets:FindFirstChild("IleAnime")
	local f = Instance.new("Folder")
	f.Name = "Animated"
	f.Parent = parent
	if not src then
		warn("[FAH] Ile : modele IleAnime introuvable dans Assets")
		return 0
	end
	local n = 0
	for i, d in ipairs(D.Instances) do
		local proto = src:FindFirstChild(d.Kind)
		if proto then
			local m = proto:Clone()
			m.Name = d.Kind
			m:SetAttribute("IleAnim", d.Kind)
			m:SetAttribute("Phase", (i * 0.6180339) % 1)
			local scale = d.Scale or 1
			if d.Kind == "Awning" then scale = 1 end
			if scale ~= 1 then m:ScaleTo(scale) end
			for _, p in ipairs(m:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
					local key = string.match(p.Name, "^[^_]+_(.+)$")
					if d.Colors and (key == "Red" or key == "Teal") then key = d.Colors[1] end
					if d.Colors and (key == "White" or key == "TealLight") then key = d.Colors[2] or key end
					if d.Kind == "Door" and key == "Teal" and d.Color then key = d.Color end
					if key then
						p.Color = colorOf(key)
						local mat = D.Colors[key] and D.Colors[key][2]
						p.Material = (mat and Enum.Material[mat]) or Enum.Material.SmoothPlastic
					end
					if d.Kind == "Awning" and d.Width then
						p.Size = Vector3.new(p.Size.X, p.Size.Y, p.Size.Z * d.Width)
					end
				end
			end
			local lean = d.Lean and CFrame.Angles(0, 0, d.Lean * 0.6) or CFrame.new()
			m:PivotTo(cframeOf(d.Pos, d.Rz) * lean * FLIP)
			if d.Open then m:SetAttribute("Open", true) end
			m.Parent = f
			CollectionService:AddTag(m, "IleAnim")
			n += 1
		end
		if i % 10 == 0 then task.wait() end
	end
	return n
end

-- Point de destination devant chaque lieu de metier (repere local Blender), pour les deplacements des PNJ
StartIsland.Homes = {
	Cook = { -48, 38, 10 }, Optician = { -44, -49.5, 12 }, Architect = { 8, 13, 12 }, Worker = { 8, -19, 12 },
	Farmer = { 41, 56, 16 }, Scientist = { 36, -50, 16 },
}
StartIsland.Plaza = { { -14, 11, 12 }, { -14, -11, 12 }, { 0, 0, 12 }, { 26, 2, 12 }, { -20, 36, 12 }, { -20, -36, 12 }, { 10, 40, 12 }, { 10, -36, 12 } }

function StartIsland.homeOf(job)
	local h = StartIsland.Homes[job]
	return h and StartIsland.toWorld(h)
end
function StartIsland.randomVillagePoint()
	return StartIsland.toWorld(StartIsland.Plaza[math.random(1, #StartIsland.Plaza)])
end

function StartIsland.build(parent, O)
	local assets = ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Assets")
	local folder = Instance.new("Folder")
	folder.Name = "StartIsland"
	folder.Parent = parent
	buildTerrain(O)
	buildPhysics(folder)
	local ns = buildStatic(folder, assets)
	local na = buildAnimated(folder, assets)
	folder:SetAttribute("Static", ns or 0)
	folder:SetAttribute("Animated", na or 0)
	return folder
end

return StartIsland
