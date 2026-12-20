-- Fish a Human! · ambiance du monde sous-marin (demande de l'equipe du 20/12/2026) : eclairage, terrariums habilles,
-- allees lumineuses de la commune, recifs de corail, algues, anemones, colonnes de bulles. Tout est genere par code
-- (formes simples Roblox, aucun maillage importe) et ne touche pas au gameplay : aucune piece de decor n'a de collision,
-- les verres des terrariums gardent la leur. Graine fixe : le decor est identique a chaque lancement.
local Lighting = game:GetService("Lighting")

local Ambiance = {}

local rng = Random.new(20261220)

local function part(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function light(p, color, range, brightness, kind)
	local l = Instance.new(kind or "PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, brightness, false
	l.Parent = p
	return l
end

-- Cylindre debout (l'axe des cylindres Roblox est X)
local function disc(parent, name, diameter, height, pos, color, material)
	return part(parent, name, Vector3.new(height, diameter, diameter), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), color, material, Enum.PartType.Cylinder)
end

-- Barre de a vers b
local function bar(parent, name, a, b, thick, color, material)
	local len = (b - a).Magnitude
	return part(parent, name, Vector3.new(thick, thick, len), CFrame.lookAt((a + b) / 2, b), color, material)
end

local GOLD, BRASS = Color3.fromRGB(214, 170, 92), Color3.fromRGB(150, 112, 60)
local CYAN, TEAL = Color3.fromRGB(90, 235, 255), Color3.fromRGB(40, 200, 190)
local CORALS = { Color3.fromRGB(255, 95, 150), Color3.fromRGB(255, 140, 60), Color3.fromRGB(190, 90, 255), Color3.fromRGB(255, 220, 90), Color3.fromRGB(80, 230, 200) }

-- ===== Eclairage : bleu profond, halos, rayons =====
function Ambiance.lighting()
	for _, n in ipairs({ "FAH_Atmosphere", "FAH_Bloom", "FAH_Color", "FAH_Rays", "FAH_Depth" }) do
		local old = Lighting:FindFirstChild(n)
		if old then old:Destroy() end
	end
	Lighting.Ambient = Color3.fromRGB(40, 70, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 120, 170)
	Lighting.Brightness = 2.2
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.6, 0.8
	local atm = Instance.new("Atmosphere")
	atm.Name, atm.Density, atm.Offset, atm.Color, atm.Decay, atm.Glare, atm.Haze = "FAH_Atmosphere", 0.38, 0.1, Color3.fromRGB(80, 160, 210), Color3.fromRGB(20, 60, 110), 0.4, 1.8
	atm.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "FAH_Bloom", 0.9, 30, 0.85
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name, cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness = "FAH_Color", Color3.fromRGB(215, 240, 255), 0.18, 0.08, 0.02
	cc.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Name, rays.Intensity, rays.Spread = "FAH_Rays", 0.12, 0.6
	rays.Parent = Lighting
end

-- ===== Terrarium : socle de pierre, cerclage laiton, nervures, lanterne au sommet =====
function Ambiance.terrarium(parent, i, c, R, glass)
	local f = Instance.new("Model")
	f.Name = "TerrariumDecor" .. i
	-- verre plus net : vrai materiau Glass, legere reflexion
	if glass then
		glass.Material, glass.Transparency, glass.Reflectance, glass.Color = Enum.Material.Glass, 0.72, 0.12, Color3.fromRGB(200, 240, 255)
	end
	local center = c + Vector3.new(0, 4, 0)
	-- socle a gradins
	disc(f, "Plinth", R * 2 + 16, 3, c + Vector3.new(0, -2.2, 0), Color3.fromRGB(70, 82, 92), Enum.Material.Slate)
	disc(f, "Step", R * 2 + 9, 2, c + Vector3.new(0, -0.2, 0), Color3.fromRGB(110, 120, 128), Enum.Material.Marble)
	local trim = disc(f, "GlowTrim", R * 2 + 10, 0.5, c + Vector3.new(0, 0.9, 0), CYAN, Enum.Material.Neon)
	trim.Transparency = 0.15
	-- anneaux de laiton (equateur du verre au ras du socle et a mi-hauteur)
	local function ring(y, thick, color, segs)
		local r = math.sqrt(math.max(1, R * R - (y - center.Y) ^ 2)) + 0.4
		local prev
		for k = 0, segs do
			local a = k / segs * math.pi * 2
			local pnt = Vector3.new(center.X + math.cos(a) * r, y, center.Z + math.sin(a) * r)
			if prev then bar(f, "Ring", prev, pnt, thick, color, Enum.Material.Metal) end
			prev = pnt
		end
	end
	ring(c.Y + 1.2, 1.6, GOLD, 32)
	ring(center.Y + R * 0.45, 0.9, BRASS, 28)
	-- nervures (meridiens) du socle jusqu'au sommet
	for m = 0, 7 do
		local a = m / 8 * math.pi * 2
		local prev
		for k = 0, 9 do
			local t = -0.05 + k / 9 * (math.pi / 2 + 0.05) -- de l'equateur au pole
			local pnt = center + Vector3.new(math.cos(a) * math.cos(t) * (R + 0.4), math.sin(t) * (R + 0.4), math.sin(a) * math.cos(t) * (R + 0.4))
			if prev then bar(f, "Rib", prev, pnt, 0.8, BRASS, Enum.Material.Metal) end
			prev = pnt
		end
	end
	-- lanterne au sommet
	local topY = center.Y + R + 0.4
	disc(f, "Crown", 10, 1.5, Vector3.new(c.X, topY + 0.6, c.Z), GOLD, Enum.Material.Metal)
	local orb = part(f, "Lantern", Vector3.new(4, 4, 4), CFrame.new(c.X, topY + 3.4, c.Z), Color3.fromRGB(255, 230, 160), Enum.Material.Neon, Enum.PartType.Ball)
	light(orb, Color3.fromRGB(255, 220, 150), 40, 2)
	part(f, "Spire", Vector3.new(0.6, 5, 0.6), CFrame.new(c.X, topY + 7.5, c.Z), GOLD, Enum.Material.Metal)
	-- projecteurs au pied du verre, tournes vers la ville
	for m = 0, 3 do
		local a = (m + 0.5) / 4 * math.pi * 2
		local pos = Vector3.new(c.X + math.cos(a) * (R + 3), c.Y + 1.6, c.Z + math.sin(a) * (R + 3))
		local lamp = part(f, "Spot", Vector3.new(1.6, 1.6, 1.6), CFrame.lookAt(pos, center + Vector3.new(0, R * 0.6, 0)), CYAN, Enum.Material.Neon)
		local s = light(lamp, Color3.fromRGB(150, 230, 255), 60, 3, "SpotLight")
		s.Angle, s.Face = 50, Enum.NormalId.Front
	end
	f.Parent = parent
	return f
end

-- ===== Allees de la commune : dalles et lanternes =====
local function path(parent, a, b, every)
	local dir = (b - a)
	local n = math.floor(dir.Magnitude / 7)
	for k = 0, n do
		local p = a + dir * (k / math.max(n, 1))
		local w = 7 + rng:NextNumber(-0.8, 0.8)
		disc(parent, "Paver", w, 0.6, p + Vector3.new(rng:NextNumber(-0.6, 0.6), 0.3, rng:NextNumber(-0.6, 0.6)), Color3.fromRGB(150 + rng:NextInteger(-10, 10), 160, 165), Enum.Material.Slate)
		if k % every == 0 then
			local side = (k / every) % 2 == 0 and 1 or -1
			local perp = Vector3.new(-dir.Unit.Z, 0, dir.Unit.X) * 5.5 * side
			local post = part(parent, "LampPost", Vector3.new(0.6, 5, 0.6), CFrame.new(p + perp + Vector3.new(0, 2.5, 0)), BRASS, Enum.Material.Metal)
			local bulb = part(parent, "LampGlow", Vector3.new(1.8, 1.8, 1.8), CFrame.new(p + perp + Vector3.new(0, 5.6, 0)), CYAN, Enum.Material.Neon, Enum.PartType.Ball)
			light(bulb, Color3.fromRGB(120, 230, 255), 22, 1.6)
			post.Name = "LampPost"
		end
	end
end

-- ===== Recifs =====
local function coralCluster(parent, pos, withLight)
	local m = Instance.new("Model")
	m.Name = "Reef"
	local col = CORALS[rng:NextInteger(1, #CORALS)]
	-- rocher porteur
	part(m, "Rock", Vector3.new(rng:NextNumber(6, 12), rng:NextNumber(3, 6), rng:NextNumber(6, 12)),
		CFrame.new(pos + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.2, 0.2)), Color3.fromRGB(80, 90, 100), Enum.Material.Rock)
	local kind = rng:NextInteger(1, 4)
	if kind == 1 then
		-- corail branchu
		for b = 1, rng:NextInteger(3, 6) do
			local base = pos + Vector3.new(rng:NextNumber(-3, 3), 3, rng:NextNumber(-3, 3))
			local tip = base + Vector3.new(rng:NextNumber(-2.5, 2.5), rng:NextNumber(4, 9), rng:NextNumber(-2.5, 2.5))
			bar(m, "Branch", base, tip, 0.9, col, Enum.Material.SmoothPlastic)
			part(m, "Tip", Vector3.new(1.4, 1.4, 1.4), CFrame.new(tip), col:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Material.Neon, Enum.PartType.Ball)
		end
	elseif kind == 2 then
		-- corail cerveau et petites boules
		part(m, "Brain", Vector3.new(6, 4.5, 6), CFrame.new(pos + Vector3.new(0, 4.5, 0)), col, Enum.Material.Pebble, Enum.PartType.Ball)
		for b = 1, 4 do
			part(m, "Bud", Vector3.new(2, 2, 2), CFrame.new(pos + Vector3.new(rng:NextNumber(-4, 4), 3.5, rng:NextNumber(-4, 4))), CORALS[rng:NextInteger(1, #CORALS)], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		end
	elseif kind == 3 then
		-- anemone lumineuse
		local stem = pos + Vector3.new(0, 3.5, 0)
		for b = 1, 9 do
			local a = b / 9 * math.pi * 2
			bar(m, "Tentacle", stem, stem + Vector3.new(math.cos(a) * 2.2, rng:NextNumber(2.5, 4), math.sin(a) * 2.2), 0.45, col:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Neon)
		end
		part(m, "Heart", Vector3.new(2.2, 2.2, 2.2), CFrame.new(stem + Vector3.new(0, 0.6, 0)), col, Enum.Material.Neon, Enum.PartType.Ball)
		withLight = true
	else
		-- corail en eventail
		for b = 1, 5 do
			local a = (b - 3) * 0.32
			local base = pos + Vector3.new(0, 3, 0)
			bar(m, "Fan", base, base + Vector3.new(math.sin(a) * 6, math.cos(a) * 7, 0), 0.5, col, Enum.Material.SmoothPlastic)
		end
		part(m, "FanVeil", Vector3.new(9, 7, 0.2), CFrame.new(pos + Vector3.new(0, 7, 0)), col, Enum.Material.Glass).Transparency = 0.45
	end
	-- algues autour
	for k = 1, rng:NextInteger(1, 4) do
		local base = pos + Vector3.new(rng:NextNumber(-7, 7), 0, rng:NextNumber(-7, 7))
		local h = rng:NextNumber(10, 26)
		part(m, "Kelp", Vector3.new(0.8, h, 0.8), CFrame.new(base + Vector3.new(0, h / 2, 0)) * CFrame.Angles(rng:NextNumber(-0.12, 0.12), 0, rng:NextNumber(-0.12, 0.12)),
			Color3.fromRGB(40, 140 + rng:NextInteger(0, 60), 70), Enum.Material.Grass)
	end
	if withLight then
		local glow = m:FindFirstChild("Heart") or m:FindFirstChild("Tip") or m:FindFirstChild("Brain") or m:FindFirstChild("Rock")
		light(glow, col, 24, 1.8)
	end
	m.Parent = parent
end

-- Colonne de bulles qui monte d'une cheminee
local function bubbles(parent, pos)
	local vent = part(parent, "Vent", Vector3.new(4, 3, 4), CFrame.new(pos + Vector3.new(0, 1.5, 0)), Color3.fromRGB(60, 65, 75), Enum.Material.Basalt, Enum.PartType.Ball)
	local e = Instance.new("ParticleEmitter")
	e.Rate, e.Lifetime, e.Speed = 6, NumberRange.new(6, 9), NumberRange.new(8, 14)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.2) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightEmission, e.SpreadAngle, e.EmissionDirection = ColorSequence.new(Color3.fromRGB(220, 250, 255)), 0.6, Vector2.new(8, 8), Enum.NormalId.Top
	e.Acceleration = Vector3.new(0, 2, 0)
	e.Parent = vent
end

-- Plancton lumineux en suspension au-dessus de la commune
local function plankton(parent, center, size)
	local box = part(parent, "Plankton", size, CFrame.new(center), Color3.new(1, 1, 1))
	box.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Shape, e.ShapeInOut = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeInOut.Outward
	e.Rate, e.Lifetime, e.Speed = 40, NumberRange.new(8, 14), NumberRange.new(0.5, 1.5)
	e.Size = NumberSequence.new(0.25)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.3), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightEmission = ColorSequence.new(Color3.fromRGB(160, 255, 240)), 1
	e.Parent = box
end

-- ===== Construction complete =====
-- plots : centres des terrariums ; R : rayon ; glasses[i] : verre du terrarium i ; O : Config.Ocean ;
-- regions : Biomes.Regions (zones emergees a eviter)
function Ambiance.build(world, plots, R, glasses, O, regions)
	Ambiance.lighting()
	local root = Instance.new("Folder")
	root.Name = "Ambiance"
	root.Parent = world
	for i, c in ipairs(plots) do
		Ambiance.terrarium(root, i, c, R, glasses[i])
		if i % 3 == 0 then task.wait() end
	end
	-- allees : entre les rangees et les colonnes de terrariums
	local paths = Instance.new("Folder")
	paths.Name = "Paths"
	paths.Parent = root
	local xs, zs = {}, {}
	for _, c in ipairs(plots) do xs[c.X], zs[c.Z] = true, true end
	local lx, lz = {}, {}
	for x in pairs(xs) do table.insert(lx, x) end
	for z in pairs(zs) do table.insert(lz, z) end
	table.sort(lx)
	table.sort(lz)
	local y = O.Floor
	local minX, maxX, minZ, maxZ = lx[1] - R - 20, lx[#lx] + R + 20, lz[1] - R - 20, lz[#lz] + R + 20
	for k = 1, #lz - 1 do path(paths, Vector3.new(minX, y, (lz[k] + lz[k + 1]) / 2), Vector3.new(maxX, y, (lz[k] + lz[k + 1]) / 2), 4) end
	for k = 1, #lx - 1 do path(paths, Vector3.new((lx[k] + lx[k + 1]) / 2, y, minZ), Vector3.new((lx[k] + lx[k + 1]) / 2, y, maxZ), 4) end
	task.wait()
	-- recifs : dense autour de la commune, plus clairseme ailleurs ; jamais sur un terrarium, une allee ou une ile
	local reefs = Instance.new("Folder")
	reefs.Name = "Reefs"
	reefs.Parent = root
	local function blocked(p)
		for _, c in ipairs(plots) do
			if (Vector3.new(p.X, 0, p.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude < R + 16 then return true end
		end
		for k = 1, #lz - 1 do if math.abs(p.Z - (lz[k] + lz[k + 1]) / 2) < 9 and p.X > minX - 5 and p.X < maxX + 5 then return true end end
		for k = 1, #lx - 1 do if math.abs(p.X - (lx[k] + lx[k + 1]) / 2) < 9 and p.Z > minZ - 5 and p.Z < maxZ + 5 then return true end end
		for _, r in pairs(regions or {}) do
			if r.Center and r.Size and math.abs(p.X - r.Center.X) < r.Size.X / 2 + 12 and math.abs(p.Z - r.Center.Z) < r.Size.Z / 2 + 12 then return true end
		end
		return false
	end
	local placed, tries = 0, 0
	while placed < 170 and tries < 2000 do
		tries += 1
		local near = placed < 110
		local p = near and Vector3.new(rng:NextNumber(minX - 60, maxX + 60), y, rng:NextNumber(minZ - 60, maxZ + 60))
			or Vector3.new(rng:NextNumber(O.MinX + 10, O.MaxX - 10), y, rng:NextNumber(O.MinZ + 10, O.MaxZ - 10))
		if not blocked(p) then
			placed += 1
			coralCluster(reefs, p, placed % 3 == 0)
			if placed % 12 == 0 then bubbles(reefs, p + Vector3.new(8, 0, 0)) end
			if placed % 20 == 0 then task.wait() end
		end
	end
	plankton(root, Vector3.new((minX + maxX) / 2, y + 60, (minZ + maxZ) / 2), Vector3.new(maxX - minX, 80, maxZ - minZ))
	return root
end

return Ambiance
