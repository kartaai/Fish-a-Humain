-- Fish a Human! · ambiance du monde sous-marin (demandes de l'equipe du 20/12/2026).
-- Secteurs de récifs et forêts rendus côté client. Le relief est sculpte dans le Terrain (dunes de sable, falaises qui cachent les flancs
-- des iles et les bords de l'ocean, arches et pitons rocheux) ; la vegetation et les coraux sont faits de cylindres
-- et d'ellipsoides (SpecialMesh Sphere). Surface lumineuse vue d'en dessous et rayons de lumiere.
-- Decor seul : aucune piece n'a de collision (les verres des terrariums gardent la leur), rien ne touche le gameplay.
-- Graine fixe : le decor est identique a chaque lancement.
local Lighting = game:GetService("Lighting")

local Ambiance = {}

local rng = Random.new(20261220)
local terrain = workspace.Terrain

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

-- Ellipsoide : boule deformee par un SpecialMesh
local function blob(parent, name, size, cf, color, material)
	local p = part(parent, name, size, cf, color, material)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

local function light(p, color, range, brightness, kind)
	local l = Instance.new(kind or "PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, brightness, false
	l.Parent = p
	return l
end

-- Cylindre debout (l'axe des cylindres Roblox est X)
local function tube(parent, name, a, b, thick, color, material)
	local len = (b - a).Magnitude
	return part(parent, name, Vector3.new(len, thick, thick), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), color, material, Enum.PartType.Cylinder)
end

local GLOWS = { Color3.fromRGB(120, 255, 220), Color3.fromRGB(200, 120, 255), Color3.fromRGB(255, 150, 210), Color3.fromRGB(110, 200, 255) }

-- ===== Eclairage : eau claire de jour, halos =====
function Ambiance.lighting()
	for _, n in ipairs({ "FAH_Atmosphere", "FAH_Bloom", "FAH_Color", "FAH_Rays", "FAH_Depth" }) do
		local old = Lighting:FindFirstChild(n)
		if old then old:Destroy() end
	end
	-- un seul jeu d'effets : ceux d'origine de la place se cumulaient aux notres (ecran blanc)
	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA("Atmosphere") then
			c:Destroy()
		elseif c:IsA("PostEffect") then
			c.Enabled = false
		end
	end
	Lighting.ClockTime = 12.5
	Lighting.Ambient = Color3.fromRGB(80, 125, 165)
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 180, 215)
	Lighting.Brightness = 2.2
	Lighting.ExposureCompensation = -0.2
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.8, 1
	local atm = Instance.new("Atmosphere")
	atm.Name, atm.Density, atm.Offset, atm.Color, atm.Decay, atm.Glare, atm.Haze = "FAH_Atmosphere", 0.42, 0, Color3.fromRGB(50, 140, 175), Color3.fromRGB(20, 80, 120), 0.2, 2
	atm.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "FAH_Bloom", 1, 32, 0.8
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name, cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness = "FAH_Color", Color3.fromRGB(220, 245, 255), 0.22, 0.06, 0.03
	cc.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Name, rays.Intensity, rays.Spread = "FAH_Rays", 0.15, 0.7
	rays.Parent = Lighting
	terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(165, 150, 115))
	terrain:SetMaterialColor(Enum.Material.Rock, Color3.fromRGB(95, 110, 120))
	terrain:SetMaterialColor(Enum.Material.Basalt, Color3.fromRGB(60, 68, 80))
	terrain:SetMaterialColor(Enum.Material.Limestone, Color3.fromRGB(170, 165, 150))
end

local function treeCoral(parent, base, height)
	local m = Instance.new("Model")
	m.Name = "TreeCoral"
	local glow = GLOWS[rng:NextInteger(1, #GLOWS)]
	local capColor = glow:Lerp(Color3.fromRGB(40, 40, 70), 0.55)
	local top = base + Vector3.new(rng:NextNumber(-3, 3), height, rng:NextNumber(-3, 3))
	tube(m, "Trunk", base, top, rng:NextNumber(3, 5), Color3.fromRGB(110, 95, 120), Enum.Material.SmoothPlastic)
	local w = rng:NextNumber(18, 30)
	blob(m, "Cap", Vector3.new(w, w * 0.28, w), CFrame.new(top + Vector3.new(0, 1.5, 0)), capColor, Enum.Material.SmoothPlastic)
	local under = blob(m, "Gills", Vector3.new(w * 0.85, w * 0.12, w * 0.85), CFrame.new(top), glow, Enum.Material.Neon)
	light(under, glow, 34, 2.2)
	for k = 1, 5 do
		blob(m, "Spot", Vector3.new(2.5, 1, 2.5), CFrame.new(top + Vector3.new(rng:NextNumber(-w / 3, w / 3), 1.5 + w * 0.12, rng:NextNumber(-w / 3, w / 3))), glow, Enum.Material.Neon)
	end
	m.Parent = parent
end

-- Petit recif : rocher arrondi, corail, anemone, algues
local function crystals(parent, pos)
	local glow = GLOWS[rng:NextInteger(1, #GLOWS)]
	for k = 1, rng:NextInteger(3, 5) do
		local h = rng:NextNumber(4, 10)
		local cf = CFrame.new(pos) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6.28), rng:NextNumber(-0.5, 0.5)) * CFrame.new(0, h / 2, 0)
		blob(parent, "Crystal", Vector3.new(1.6, h, 1.6), cf, glow, Enum.Material.Neon)
	end
	light(part(parent, "CrystalGlow", Vector3.new(1, 1, 1), CFrame.new(pos + Vector3.new(0, 3, 0)), glow, Enum.Material.Neon, Enum.PartType.Ball), glow, 26, 2)
end

-- Colonne de bulles
local function bubbles(parent, pos)
	local vent = blob(parent, "Vent", Vector3.new(5, 3, 5), CFrame.new(pos + Vector3.new(0, 1.2, 0)), Color3.fromRGB(60, 65, 75), Enum.Material.Basalt)
	local e = Instance.new("ParticleEmitter")
	e.Rate, e.Lifetime, e.Speed = 7, NumberRange.new(7, 11), NumberRange.new(9, 15)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightEmission, e.SpreadAngle, e.EmissionDirection = ColorSequence.new(Color3.fromRGB(220, 250, 255)), 0.6, Vector2.new(8, 8), Enum.NormalId.Top
	e.Acceleration = Vector3.new(0, 2, 0)
	e.Parent = vent
end

-- Particules en suspension dans un volume
local function drift(parent, center, size, rate, color, sizeN)
	local box = part(parent, "Drift", size, CFrame.new(center), Color3.new(1, 1, 1))
	box.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Shape, e.ShapeInOut = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeInOut.Outward
	e.Rate, e.Lifetime, e.Speed = rate, NumberRange.new(10, 16), NumberRange.new(0.3, 1.2)
	e.Size = NumberSequence.new(sizeN)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightEmission = ColorSequence.new(color), 1
	e.Parent = box
end

-- ===== Construction complete =====
-- plots : centres des terrariums ; R : rayon ; glasses[i] : verre du terrarium i ; O : Config.Ocean ;
-- regions : Biomes.Regions (iles a contourner)
function Ambiance.build(world, plots, R, O, regions)
	Ambiance.lighting()
	local root = Instance.new("Folder")
	root.Name = "Ambiance"
	root.Parent = world
	local y = O.Floor

	local function nearPlot(p, margin)
		for _, c in ipairs(plots) do
			if (Vector3.new(p.X, 0, p.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude < R + margin then return true end
			-- P5.3 : couloir d'acces au sas (vers +X) toujours degage : aucun recif, rocher, dune ni falaise devant la porte
			if p.X > c.X + R - 10 and p.X < c.X + R + 140 + margin and math.abs(p.Z - c.Z) < 24 + margin then return true end
		end
		return false
	end
	local function inRegion(p, margin)
		for _, r in pairs(regions or {}) do
			if r.Center and r.Size and math.abs(p.X - r.Center.X) < r.Size.X / 2 + margin and math.abs(p.Z - r.Center.Z) < r.Size.Z / 2 + margin then return true end
		end
		return false
	end
	local function free(p, margin)
		return not nearPlot(p, margin) and not inRegion(p, margin)
	end

	-- P5.3 : l'habillage des terrariums vient du modele Blender (Services/Terrarium)

	-- 1) Fond de sable vivant : le sol plat devient des dunes (Terrain), hors terrariums
	local seabed = world:FindFirstChild("Seabed", true)
	if seabed and seabed:IsA("BasePart") then seabed.Material, seabed.Color = Enum.Material.Sand, Color3.fromRGB(150, 138, 105) end
	for x = O.MinX, O.MaxX - 1, 40 do
		for z = O.MinZ, O.MaxZ - 1, 40 do
			local p = Vector3.new(x + 20, y, z + 20)
			if not nearPlot(p, 34) then terrain:FillBlock(CFrame.new(p + Vector3.new(0, -3, 0)), Vector3.new(40, 6, 40), Enum.Material.Sand) end
		end
		task.wait()
	end
	for k = 1, 380 do
		local p = Vector3.new(rng:NextNumber(O.MinX, O.MaxX), y, rng:NextNumber(O.MinZ, O.MaxZ))
		local r = rng:NextNumber(10, 26)
		if free(p, r + 14) then terrain:FillBall(p + Vector3.new(0, -r * 0.65, 0), r, k % 7 == 0 and Enum.Material.Rock or Enum.Material.Sand) end
		if k % 40 == 0 then task.wait() end
	end

	-- 2) Falaises : cachent les flancs droits des iles et les bords de l'ocean (sommet sous la surface, la nage reste libre)
	local cliffTop = O.Surface - 26
	local function cliffLine(a, b, outward, full)
		local len = (b - a).Magnitude
		local n = math.ceil(len / 16)
		for k = 0, n do
			local p = a + (b - a) * (k / n)
			-- sommet irregulier : creux, epaulements et pics, jamais une ligne droite
			local top = y + (cliffTop - y) * math.clamp(0.45 + 0.3 * math.sin(k * 0.37 + a.X * 0.01) + 0.25 * math.sin(k * 1.3 + a.Z * 0.02) + rng:NextNumber(-0.15, 0.15), 0.25, 1)
			if full then top = cliffTop end
			for h = y, top, 18 do
				local r = rng:NextNumber(14, 22) * (1 - (h - y) / (cliffTop - y) * 0.35)
				local q = p + outward * rng:NextNumber(-4, 8) + Vector3.new(0, h - y + rng:NextNumber(-3, 3), 0)
				if not nearPlot(q, r + 6) then
					terrain:FillBall(Vector3.new(q.X, y + (h - y), q.Z), r, (k + math.floor(h)) % 5 == 0 and Enum.Material.Basalt or Enum.Material.Rock)
				end
			end
			if k % 6 == 0 then task.wait() end
		end
	end
	for _, r in pairs(regions or {}) do
		if r.Center and r.Size and not r.Island then -- l'ile tropicale a ses propres talus naturels
			local c, hx, hz = r.Center, r.Size.X / 2, r.Size.Z / 2
			cliffLine(Vector3.new(c.X - hx, 0, c.Z - hz), Vector3.new(c.X + hx, 0, c.Z - hz), Vector3.new(0, 0, -1), true)
			cliffLine(Vector3.new(c.X - hx, 0, c.Z + hz), Vector3.new(c.X + hx, 0, c.Z + hz), Vector3.new(0, 0, 1), true)
			cliffLine(Vector3.new(c.X - hx, 0, c.Z - hz), Vector3.new(c.X - hx, 0, c.Z + hz), Vector3.new(-1, 0, 0), true)
			cliffLine(Vector3.new(c.X + hx, 0, c.Z - hz), Vector3.new(c.X + hx, 0, c.Z + hz), Vector3.new(1, 0, 0), true)
		end
	end
	cliffLine(Vector3.new(O.MinX, 0, O.MinZ), Vector3.new(O.MaxX, 0, O.MinZ), Vector3.new(0, 0, -1), false)
	cliffLine(Vector3.new(O.MinX, 0, O.MaxZ), Vector3.new(O.MaxX, 0, O.MaxZ), Vector3.new(0, 0, 1), false)
	cliffLine(Vector3.new(O.MinX, 0, O.MinZ), Vector3.new(O.MinX, 0, O.MaxZ), Vector3.new(-1, 0, 0), false)
	cliffLine(Vector3.new(O.MaxX, 0, O.MinZ), Vector3.new(O.MaxX, 0, O.MaxZ), Vector3.new(1, 0, 0), false)

	-- 3) Arches et pitons rocheux, avec cristaux lumineux
	local rocks = Instance.new("Folder")
	rocks.Name = "Rocks"
	rocks.Parent = root
	local made, tries = 0, 0
	while made < 9 and tries < 300 do
		tries += 1
		local p = Vector3.new(rng:NextNumber(O.MinX + 60, O.MaxX - 60), y, rng:NextNumber(O.MinZ + 60, O.MaxZ - 60))
		local span = rng:NextNumber(30, 50)
		if free(p, span + 20) then
			made += 1
			local a = rng:NextNumber(0, math.pi)
			local axis = Vector3.new(math.cos(a), 0, math.sin(a))
			for k = 0, 16 do
				local t = k / 16 * math.pi
				local q = p + axis * math.cos(t) * span + Vector3.new(0, math.sin(t) * span * 0.9, 0)
				terrain:FillBall(q, 7 + math.abs(math.cos(t)) * 4, k % 3 == 0 and Enum.Material.Limestone or Enum.Material.Rock)
			end
			crystals(rocks, p + axis * span + Vector3.new(0, 2, 0))
			task.wait()
		end
	end
	made, tries = 0, 0
	while made < 14 and tries < 400 do
		tries += 1
		local p = Vector3.new(rng:NextNumber(O.MinX + 40, O.MaxX - 40), y, rng:NextNumber(O.MinZ + 40, O.MaxZ - 40))
		if free(p, 34) then
			made += 1
			local h = rng:NextNumber(40, 100)
			local drift3 = Vector3.new(rng:NextNumber(-0.15, 0.15), 1, rng:NextNumber(-0.15, 0.15))
			for k = 0, math.floor(h / 8) do
				local r = 13 * (1 - k * 8 / h * 0.75)
				terrain:FillBall(p + drift3 * (k * 8), r, k % 4 == 0 and Enum.Material.Basalt or Enum.Material.Rock)
			end
			crystals(rocks, p + drift3 * (h * 0.5) + Vector3.new(9, 0, 0))
			task.wait()
		end
	end

	-- 4) Forets d'algues geantes et coraux-champignons
	local flora = Instance.new("Folder")
	flora.Name = "Flora"
	flora.Parent = root
	-- Positions par secteur, rendues en maillages instanciés côté client.
	local sectors = {}
	local function scatter(p, kind, height)
		local key = ("%d:%d"):format(math.floor(p.X/128), math.floor(p.Z/128))
		sectors[key] = sectors[key] or {}
		table.insert(sectors[key], {math.round(p.X), math.round(p.Z), kind, math.round(height)})
	end
	local forests = {}
	for k = 1, 7 do
		local p
		for _ = 1, 50 do
			p = Vector3.new(rng:NextNumber(O.MinX + 50, O.MaxX - 50), y, rng:NextNumber(O.MinZ + 50, O.MaxZ - 50))
			if free(p, 40) then break end
		end
		table.insert(forests, p)
	end
	for _, f in ipairs(forests) do
		for k = 1, 16 do
			local p = f + Vector3.new(rng:NextNumber(-45, 45), 0, rng:NextNumber(-45, 45))
			if free(p, 6) then scatter(p, 0, rng:NextNumber(50, math.min(150, O.Surface - y - 20))) end
		end
		task.wait()
	end
	made, tries = 0, 0
	while made < 26 and tries < 400 do
		tries += 1
		local p = Vector3.new(rng:NextNumber(O.MinX + 30, O.MaxX - 30), y, rng:NextNumber(O.MinZ + 30, O.MaxZ - 30))
		if free(p, 22) then
			made += 1
			treeCoral(flora, p, rng:NextNumber(18, 45))
			if made % 5 == 0 then task.wait() end
		end
	end

	-- 5) Recifs, bulles
	local reefs = Instance.new("Folder")
	reefs.Name = "Reefs"
	reefs.Parent = root
	local placed = 0
	tries = 0
	while placed < 240 and tries < 4000 do
		tries += 1
		-- P5.3 : une moitie des recifs en couronne autour des terrariums disperses, le reste dans tout l'ocean
		local p
		if placed < 120 then
			local c = plots[placed % #plots + 1]
			local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(R + 40, R + 150)
			p = Vector3.new(c.X + math.cos(a) * d, y, c.Z + math.sin(a) * d)
		else
			p = Vector3.new(rng:NextNumber(O.MinX + 20, O.MaxX - 20), y, rng:NextNumber(O.MinZ + 20, O.MaxZ - 20))
		end
		if free(p, 14) then
			placed += 1
			scatter(p, placed%4+1, 84+placed%37)
			if placed % 14 == 0 then bubbles(reefs, p + Vector3.new(9, 0, 0)) end
			if placed % 25 == 0 then task.wait() end
		end
	end

	for key, points in pairs(sectors) do
		reefs:SetAttribute(key:gsub(":", "_"):gsub("-", "m"):gsub("^","S"), game.HttpService:JSONEncode(points))
	end
	-- 6) Lumiere d'en haut : surface claire vue d'en dessous, rayons, plancton
	local sky = Instance.new("Folder")
	sky.Name = "Surface"
	sky.Parent = root
	local cx, cz, sx, sz = (O.MinX + O.MaxX) / 2, (O.MinZ + O.MaxZ) / 2, O.MaxX - O.MinX, O.MaxZ - O.MinZ
	-- la Baseplate par defaut de Studio (hors dossiers du jeu) fait un plafond noir sous la surface :
	-- on la masque au lancement, sans modifier le fichier de la place
	local bp = workspace:FindFirstChild("Baseplate")
	if bp and bp:IsA("BasePart") and bp.Position.Y > O.Floor then
		bp.Transparency, bp.CanCollide, bp.CanQuery, bp.CanTouch = 1, false, false, false
		for _, t in ipairs(bp:GetDescendants()) do
			if t:IsA("Decal") or t:IsA("Texture") then t.Transparency = 1 end
		end
	end
	local glow = part(sky, "SurfaceGlow", Vector3.new(math.min(sx, 2048), 0.4, math.min(sz, 2048)), CFrame.new(cx, O.Surface - 2.5, cz), Color3.fromRGB(170, 235, 255), Enum.Material.Neon)
	glow.Transparency = 0.9
	-- rayons de lumiere : faisceaux (Beam) qui s'estompent en descendant
	for k = 1, 30 do
		local p = Vector3.new(rng:NextNumber(O.MinX + 30, O.MaxX - 30), O.Surface - 2, rng:NextNumber(O.MinZ + 30, O.MaxZ - 30))
		local len = rng:NextNumber(110, 170)
		local dir = Vector3.new(0.25 + rng:NextNumber(-0.1, 0.1), -1, 0.12 + rng:NextNumber(-0.1, 0.1)).Unit
		local holder = part(sky, "LightShaft", Vector3.new(1, 1, 1), CFrame.new(p), Color3.new(1, 1, 1))
		holder.Transparency = 1
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Parent, a1.Parent = holder, holder
		a1.Position = dir * len
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a0, a1
		beam.Width0, beam.Width1 = rng:NextNumber(14, 26), rng:NextNumber(30, 50)
		beam.FaceCamera, beam.LightEmission, beam.LightInfluence = true, 1, 0
		beam.Color = ColorSequence.new(Color3.fromRGB(200, 245, 255))
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(0.6, 0.88), NumberSequenceKeypoint.new(1, 1) })
		beam.Parent = holder
	end
	for _, c in ipairs(plots) do -- plancton lumineux au-dessus de chaque terrarium
		drift(sky, Vector3.new(c.X, y + 110, c.Z), Vector3.new(220, 80, 220), 5, Color3.fromRGB(160, 255, 240), 0.25)
	end
	drift(sky, Vector3.new(cx, y + 90, cz), Vector3.new(math.min(sx, 2048), 160, math.min(sz, 2048)), 60, Color3.fromRGB(230, 250, 255), 0.18)
	return root
end

return Ambiance
