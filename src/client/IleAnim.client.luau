-- Fish a Human! · animations legeres de l'ile tropicale et ciel au-dessus de l'eau (cote client, decor seul).
-- Une seule boucle pour tous les elements tagues "IleAnim" par le serveur (StartIsland) : palmes, parasols, stores,
-- telescope, enseignes, portes qui s'ouvrent quand un humain passe. Rien n'est anime au-dela de FAR studs de la camera.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local FAR, RATE = 260, 1 / 30
local items = {}

-- Os et position lus paresseusement : le modele peut arriver (replication) apres son tag
local function resolve(it)
	local m = it.model
	local bones, n = {}, 0
	for _, b in ipairs(m:GetDescendants()) do
		if b:IsA("Bone") then
			bones[b.Name] = b
			n += 1
		end
	end
	local root = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
	if n > 0 and root then
		it.bones, it.pos, it.ready = bones, root.Position, true
	end
end
local function add(m)
	if not m:IsA("Model") then return end
	local it = { model = m, kind = m:GetAttribute("IleAnim"), phase = (m:GetAttribute("Phase") or 0) * 6.283, bones = {}, pos = m:GetPivot().Position, open = 0, ready = false }
	resolve(it)
	table.insert(items, it)
end
local function remove(m)
	for i = #items, 1, -1 do
		if items[i].model == m then table.remove(items, i) end
	end
end
CollectionService:GetInstanceAddedSignal("IleAnim"):Connect(add)
CollectionService:GetInstanceRemovedSignal("IleAnim"):Connect(remove)
for _, m in ipairs(CollectionService:GetTagged("IleAnim")) do add(m) end

-- Humains (PNJ) proches des portes : liste rafraichie toutes les 0,5 s, sans parcourir le monde a chaque image
local walkers, nextScan = {}, 0
local function scanWalkers()
	table.clear(walkers)
	local world = workspace:FindFirstChild("FAH_World")
	if not world then return end
	for _, m in ipairs(world:GetChildren()) do -- les PNJ sont des enfants directs du monde
		local r = m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("HumanoidRootPart")
		if r then table.insert(walkers, r) end
	end
end

-- Ciel tropical au-dessus de l'eau, ambiance sous-marine en dessous (l'Atmosphere du serveur est faite pour la plongee)
local Lighting = game:GetService("Lighting")
local SURFACE = 8
local SKY = { Density = 0.27, Offset = 0.12, Haze = 0.6, Glare = 0.25, Color = Color3.fromRGB(196, 226, 242), Decay = Color3.fromRGB(140, 186, 220) }
local SKY_CC = { Tint = Color3.fromRGB(255, 252, 244), Saturation = 0.2, Exposure = 0.05 }
local under, underCC, mix = nil, nil, -1
local function blendSky(target, dt)
	local atm, cc = Lighting:FindFirstChild("FAH_Atmosphere"), Lighting:FindFirstChild("FAH_Color")
	if not atm then return end
	if not under then
		under = { Density = atm.Density, Offset = atm.Offset, Haze = atm.Haze, Glare = atm.Glare, Color = atm.Color, Decay = atm.Decay }
		underCC = cc and { Tint = cc.TintColor, Saturation = cc.Saturation, Exposure = Lighting.ExposureCompensation }
	end
	local nm = mix < 0 and target or mix + (target - mix) * math.min(1, dt * 3)
	if math.abs(nm - mix) < 0.002 then return end
	mix = nm
	atm.Density = under.Density + (SKY.Density - under.Density) * mix
	atm.Offset = under.Offset + (SKY.Offset - under.Offset) * mix
	atm.Haze = under.Haze + (SKY.Haze - under.Haze) * mix
	atm.Glare = under.Glare + (SKY.Glare - under.Glare) * mix
	atm.Color = under.Color:Lerp(SKY.Color, mix)
	atm.Decay = under.Decay:Lerp(SKY.Decay, mix)
	if cc and underCC then
		cc.TintColor = underCC.Tint:Lerp(SKY_CC.Tint, mix)
		cc.Saturation = underCC.Saturation + (SKY_CC.Saturation - underCC.Saturation) * mix
		Lighting.ExposureCompensation = underCC.Exposure + (SKY_CC.Exposure - underCC.Exposure) * mix
	end
end

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < RATE then return end
	local step = acc
	acc = 0
	local cam = workspace.CurrentCamera
	if not cam then return end
	local camPos = cam.CFrame.Position
	blendSky(camPos.Y > SURFACE + 0.5 and 1 or 0, step)
	local t = os.clock()
	local user=game.Players.LocalPlayer
	if user:GetAttribute("LagoonMotion")==false then return end
	local detail=math.min(FAR,100+(user:GetAttribute("LagoonQuality") or 2)*85)
	local rescan = false -- une fois par demi-seconde : humains proches des portes, elements pas encore repliques
	if t > nextScan then
		nextScan = t + 0.5
		rescan = true
		scanWalkers()
	end
	for _, it in ipairs(items) do
		if rescan then
			-- streaming : des os retires puis rendus sont de nouvelles instances
			local k = it.ready and next(it.bones)
			if k and not it.bones[k].Parent then it.ready = false end
			if not it.ready then resolve(it) end
		end
		if it.ready and (it.pos - camPos).Magnitude < detail then
			local b, p = it.bones, it.phase
			if it.kind == "Palm" then
				local sway = math.sin(t * 0.7 + p)
				if b.Trunk2 then b.Trunk2.Transform = CFrame.Angles(sway * 0.015, 0, sway * 0.02) end
				if b.Trunk3 then b.Trunk3.Transform = CFrame.Angles(sway * 0.02, 0, sway * 0.03) end
				for i = 1, 9 do
					local f = b["Frond" .. i]
					if f then f.Transform = CFrame.Angles(math.sin(t * 1.6 + p + i * 0.9) * 0.07, 0, math.sin(t * 1.1 + p + i) * 0.05) end
				end
			elseif it.kind == "Parasol" then
				if b.Canopy then b.Canopy.Transform = CFrame.Angles(math.sin(t * 1.3 + p) * 0.035, 0, math.sin(t * 0.9 + p) * 0.03) end
			elseif it.kind == "Awning" then
				if b.Flap then b.Flap.Transform = CFrame.Angles(0, 0, math.sin(t * 2.1 + p) * 0.05) end
			elseif it.kind == "Telescope" then
				if b.Tube then b.Tube.Transform = CFrame.Angles(0, math.sin(t * 0.08) * 1.2, 0) end
			elseif it.kind == "Sign" then
				if b.Board then b.Board.Transform = CFrame.Angles(math.sin(t * 1.5 + p) * 0.12, 0, 0) end
			elseif it.kind == "Door" then
				local near = it.model:GetAttribute("Open") == true
				if not near then
					for _, r in ipairs(walkers) do
						if r.Parent and (r.Position - it.pos).Magnitude < 7 then
							near = true
							break
						end
					end
				end
				it.open += ((near and 1 or 0) - it.open) * math.min(1, step * 4)
				if b.Leaf then b.Leaf.Transform = CFrame.Angles(0, it.open * 1.4, 0) end
			end
		end
	end
end)
