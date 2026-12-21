local currents=require(game.ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Atlas"))
-- Fish a Human! · animations du poisson riggé (PoissonBloc), jouees par code sur les os (Bone.Transform), cote client.
-- Pourquoi pas une KeyframeSequence publiee : la place n'est pas publiee, une animation doit etre envoyee sur un compte
-- Roblox et appartenir au proprietaire du jeu pour se jouer ; ici tout reste dans Git, sans envoi, et suit l'etat en direct.
-- Bone.Transform n'est pas replique : chaque client anime tous les poissons. Le sien suit les phases de peche
-- (StateRemote, MsgRemote) ; ceux des autres joueurs passent seulement de l'attente a la nage selon leur vitesse.
-- Les axes sont deduits des os (avant = Body - TailFin, dos = DorsalFin - Body) : independant des axes d'import.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Biomes = require(shared:WaitForChild("Biomes"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local StateRemote, MsgRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Msg")
local player = Players.LocalPlayer

local rigs = setmetatable({}, { __mode = "k" }) -- [modele] = rig prepare
local FAR_FISH = 220 -- au-dela, les os d'un autre poisson ne sont plus animes (invisible a cette distance)

local function find(model, name)
	for _, d in ipairs(model:GetDescendants()) do
		if d.Name == name and d:IsA("Bone") then return d end
	end
end

local BONES = { "Root", "Body", "Rear", "Peduncle", "TailFin", "DorsalFin", "PectoralFin_L", "PectoralFin_R", "Eye_L", "Eye_R" }

local function prepare(model)
	local b = {}
	for _, n in ipairs(BONES) do
		b[n] = find(model, n)
		if not b[n] then return nil end
		b[n].Transform = CFrame.identity
	end
	local F = (b.Body.WorldPosition - b.TailFin.WorldPosition).Unit
	local up = b.DorsalFin.WorldPosition - b.Body.WorldPosition
	local U = (up - F * up:Dot(F)).Unit
	local S = F:Cross(U)
	-- axes du modele exprimes dans le repere de repos de chaque os
	local axes = {}
	for n, bone in pairs(b) do
		local w = bone.WorldCFrame
		axes[n] = { F = w:VectorToObjectSpace(F), U = w:VectorToObjectSpace(U), S = w:VectorToObjectSpace(S) }
	end
	local weld = model:FindFirstChild("FishWeld", true)
	local k, mouth = model:GetAttribute("BodyToRoot"), model:GetAttribute("MouthInBody")
	return { bones = b, axes = axes, phase = math.random() * math.pi * 2, nextBlink = os.clock() + math.random(20, 50) / 10, blinkUntil = 0,
		weld = (weld and weld:IsA("Weld") and typeof(k) == "CFrame") and weld or nil, k = k, mouth = mouth,
		dir = nil, roll = 0, turn = 0, swim = 0, sprint = 0 }
end

-- Cap du poisson : a plat, tourne vers sa vitesse (tangage limite a 35 degres), roulis doux dans les virages.
-- Le HumanoidRootPart, lui, est couche et tourne par l'etat Swimming de Roblox : on ne le suit plus en rotation.
local MAX_PITCH = math.rad(42)
local function steer(rig, root, dt)
	local v = root.AssemblyLinearVelocity
	local flat = Vector3.new(v.X, 0, v.Z)
	if not rig.dir then
		local f = rig.weld and (root.CFrame * rig.weld.C0 * rig.k:Inverse()).LookVector or root.CFrame.RightVector
		f = Vector3.new(f.X, 0, f.Z)
		rig.dir = f.Magnitude > 0.01 and f.Unit or Vector3.new(1, 0, 0)
	end
	local target
	if not root.Anchored and v.Magnitude > 2 then
		local pitch = math.clamp(math.atan2(v.Y, flat.Magnitude), -MAX_PITCH, MAX_PITCH)
		local heading = flat.Magnitude > 0.5 and flat.Unit or Vector3.new(rig.dir.X, 0, rig.dir.Z).Unit
		target = heading * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
	else
		local f = Vector3.new(rig.dir.X, 0, rig.dir.Z) -- a l'arret : on garde le cap et on se remet a plat
		target = f.Magnitude > 0.01 and f.Unit or Vector3.new(1, 0, 0)
	end
	local old = rig.dir
	local a = 1 - math.exp(-dt * (5 + rig.sprint * 2))
	local d = CFrame.lookAt(Vector3.zero, old):Lerp(CFrame.lookAt(Vector3.zero, target), a).LookVector
	rig.dir = d
	-- roulis : vitesse de virage (signe du produit vectoriel), amorti
	local turn = old:Cross(d).Y / math.max(dt, 1 / 240)
	rig.turn += (math.clamp(turn, -3, 3) - rig.turn) * (1 - math.exp(-dt * 6))
	rig.roll += (math.clamp(-rig.turn * 0.19, -0.45, 0.45) - rig.roll) * (1 - math.exp(-dt * 5))
	return CFrame.lookAt(root.Position, root.Position + d) * CFrame.Angles(0, 0, rig.roll)
end

-- Etat du poisson local
local localState = "idle" -- idle | cast | tension | joy
local stateStart = os.clock()
local function setState(s)
	localState, stateStart = s, os.clock()
end
StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "approach" and localState ~= "cast" and localState ~= "tension" then
		setState("cast")
	elseif s.phase == "tension" then
		if localState ~= "tension" then setState("tension") end
	elseif s.phase == "idle" and localState == "tension" then
		setState("idle")
	end
end)
MsgRemote.OnClientEvent:Connect(function(text)
	if type(text) == "string" and string.sub(text, 1, 8) == "Capture " then setState("joy") end
end)

local rad = math.rad
local function rot(axis, deg)
	return CFrame.fromAxisAngle(axis, rad(deg))
end

-- P5.4 · canne tenue dans la nageoire pectorale droite : articulations RodRoot / RodMid / RodTip / RodCrank
-- (meme squelette que dans Blender). Cachee sous l'eau ; elle sort (fondu + depliage) quand le poisson est en
-- surface, pret a pecher, ou pendant une peche. Lancer, tension et remontee bougent la nageoire et la canne ensemble.
-- Effets d'eau locaux : petites bulles en volume, sans texture de fumee, et sillage court en surface.
local random = Random.new()
local BUBBLE_COUNT = 14
local function createAquaticEffects(model, rig)
	local body = rig.bones.Root.Parent
	if not body:IsA("BasePart") then return nil end
	-- L'avatar invisible peut conserver les VFX de son torse (fumee et lueur).
	local character = model.Parent
	local function hideAvatarEffect(effect)
		if effect:IsDescendantOf(model) or not effect:FindFirstAncestor("VFX_Att") then return end
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = false
			effect:Clear()
		elseif effect:IsA("Smoke") then
			effect.Enabled = false
		end
	end
	for _, effect in ipairs(character:GetDescendants()) do hideAvatarEffect(effect) end
	local avatarEffectsConnection = character.DescendantAdded:Connect(hideAvatarEffect)
	for _, effect in ipairs(model:GetDescendants()) do
		if effect:IsA("Smoke") or effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = false
			if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then effect:Clear() end
		end
	end

	local folder = Instance.new("Folder")
	folder.Name = "FishWaterFX"
	folder.Parent = workspace
	local effect = { folder = folder, bubbles = {}, budget = 0, cursor = 0 }
	for i = 1, BUBBLE_COUNT do
		local bubble = Instance.new("Part")
		bubble.Name = "AirBubble"
		bubble.Shape = Enum.PartType.Ball
		bubble.Material = Enum.Material.SmoothPlastic
		bubble.Color = Color3.fromRGB(191, 234, 249)
		bubble.Reflectance = 0.12
		bubble.Anchored, bubble.CanCollide, bubble.CanQuery, bubble.CanTouch, bubble.CastShadow = true, false, false, false, false
		bubble.Transparency = 1
		bubble.Parent = folder
		effect.bubbles[i] = { part = bubble, age = 1, life = 0 }
	end

	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "WakeLeft", "WakeRight"
	a0.Parent, a1.Parent = body, body
	local wake = Instance.new("Trail")
	wake.Name = "SurfaceWake"
	wake.Attachment0, wake.Attachment1 = a0, a1
	wake.Color = ColorSequence.new(Color3.fromRGB(203, 242, 255), Color3.fromRGB(148, 212, 236))
	wake.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.96),
		NumberSequenceKeypoint.new(0.18, 0.73),
		NumberSequenceKeypoint.new(1, 1),
	})
	wake.WidthScale = NumberSequence.new(1, 0.1)
	wake.Lifetime, wake.MinLength, wake.FaceCamera = 0.28, 0.15, false
	wake.Enabled = false
	wake.Parent = body
	effect.wake, effect.a0, effect.a1 = wake, a0, a1
	model.Destroying:Connect(function()
		avatarEffectsConnection:Disconnect()
		folder:Destroy()
	end)
	return effect
end
local MOUNT = CFrame.Angles(math.rad(-35), 0, 0) -- scion vers l'avant et le haut (repere du corps)
local function rodRig(model)
	local c = model:FindFirstChild("Canne")
	if not c then return false end
	local r = { parts = {}, show = 0 }
	for _, n in ipairs({ "RodRoot", "RodMid", "RodTip", "RodCrank" }) do
		local w = c:FindFirstChild(n, true)
		if not (w and w:IsA("Weld")) then return false end
		r[n] = { w = w, c0 = w.C0 }
	end
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") then table.insert(r.parts, d) end
	end
	return r
end
-- Angles (degres) de la canne selon l'etat : epaule (Root, partage avec la nageoire), flexion du scion, manivelle
local function rodAngles(state, t, p, tension)
	if state == "cast" then
		-- armer vers l'arriere puis fouetter vers l'avant ; le scion suit avec du retard
		local k = math.clamp(p / 0.7, 0, 1)
		local root = k < 0.35 and 45 * math.sin(k / 0.35 * math.pi / 2) or 45 - 95 * math.sin((k - 0.35) / 0.65 * math.pi / 2) * (1 - 0.4 * k)
		return root, -25 * math.sin(k * math.pi * 2) * (1 - k), 0
	elseif state == "tension" then
		-- canne pliee par le poids de l'humain, tremblements, moulinet qui tourne pour remonter
		return -6 * tension + 2 * math.sin(t * 17), -(14 + 22 * tension) + 3 * math.sin(t * 23), t * (500 + 400 * tension)
	elseif state == "joy" then
		return -20 * math.sin(math.pi * math.clamp(p / 1.2, 0, 1)), 0, p * 900
	end
	return 1.5 * math.sin(t * 0.9), 2 * math.sin(t * 1.4), 0
end
local function rodPose(rig, root, state, t, p, tension, dt)
	local r = rig.rod
	local wantShow = state ~= "idle" or root.Position.Y > Config.Ocean.Surface - 6
	r.show = math.clamp(r.show + (wantShow and dt or -dt) / 0.35, 0, 1)
	for _, part in ipairs(r.parts) do part.Transparency = 1 - r.show end
	if r.show <= 0 then return end
	local sh, bend, crank = rodAngles(state, t, p, tension)
	local unfold = (1 - r.show) * 70 -- sortie : la canne se deplie depuis la nageoire
	local fin = rig.bones.PectoralFin_R
	local h = rig.h or (root.CFrame * r.RodRoot.c0)
	local at = fin and fin.TransformedWorldCFrame.Position or h.Position
	local target = CFrame.new(at) * h.Rotation * MOUNT * CFrame.Angles(math.rad(sh + unfold), 0, 0)
	r.RodRoot.w.C0 = r.RodRoot.w.Part0.CFrame:Inverse() * target -- Part1 * C1 = Part0 * C0 = repere de l'articulation
	r.RodMid.w.C0 = r.RodMid.c0 * CFrame.Angles(rad(bend * 0.4 - unfold * 0.5), 0, 0)
	r.RodTip.w.C0 = r.RodTip.c0 * CFrame.Angles(rad(bend * 0.6 - unfold * 0.8), 0, 0)
	r.RodCrank.w.C0 = r.RodCrank.c0 * CFrame.Angles(rad(crank % 360), 0, 0)
end
task.spawn(require(script.Parent.FishingFX))
local rodTension = 0
StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "tension" and typeof(s.tension) == "number" then rodTension = math.clamp(s.tension, 0, 1) end
end)

local function clearAquaticEffects(effect)
	if not effect then return end
	effect.wake.Enabled = false
	effect.wake:Clear()
	for _, bubble in ipairs(effect.bubbles) do
		bubble.age = bubble.life
		bubble.part.Transparency = 1
	end
	effect.budget = 0
	effect.lastPos = nil
end

local function updateAquaticEffects(rig, root, dt, inWater)
	local effect = rig.aquaticEffects
	if not effect or not rig.h then return end
	local ocean = Config.Ocean
	local position = root.Position
	if effect.lastPos and (position - effect.lastPos).Magnitude > 18 then
		clearAquaticEffects(effect)
	end
	effect.lastPos = position

	local h = rig.h
	local surface = inWater and math.abs(position.Y - ocean.Surface) < 5
	local moving = inWater and not root.Anchored and rig.swim > 0.22
	local wake = effect.wake
	local center = h.Position - h.LookVector * 1.6
	center = Vector3.new(center.X, ocean.Surface + 0.04, center.Z)
	local side = h.RightVector * (0.50 + rig.sprint * 0.20)
	local bodyFrame = effect.a0.Parent.CFrame
	effect.a0.Position = bodyFrame:PointToObjectSpace(center - side)
	effect.a1.Position = bodyFrame:PointToObjectSpace(center + side)
	wake.Enabled = moving and surface

	-- Les bulles se detachent de la caudale, ralentissent et remontent avec la poussee d'Archimede.
	if moving and player:GetAttribute("LagoonBubbles")~=false then
		local frequency = (2 + 5 * rig.swim + 8 * rig.sprint + math.abs(rig.turn)) * (surface and 0.4 or 1)
		effect.budget += dt * frequency * (player:GetAttribute("LagoonQuality")==1 and .25 or 1)
		while effect.budget >= 1 do
			effect.budget -= 1
			effect.cursor = effect.cursor % BUBBLE_COUNT + 1
			local bubble = effect.bubbles[effect.cursor]
			local tail = rig.bones.TailFin.TransformedWorldCFrame.Position
			bubble.position = tail - h.LookVector * 0.55 + h.RightVector * random:NextNumber(-0.4, 0.4)
			bubble.position = Vector3.new(bubble.position.X, math.min(bubble.position.Y, ocean.Surface - 0.1), bubble.position.Z)
			bubble.velocity = -h.LookVector * random:NextNumber(1.0, 3.2)
				+ h.RightVector * random:NextNumber(-1, 1)
				+ Vector3.yAxis * random:NextNumber(0.7, 1.8)
			bubble.life, bubble.age = random:NextNumber(0.55, 1.15), 0
			bubble.size = random:NextNumber(0.10, 0.25)
		end
	else
		effect.budget = 0
	end
	for _, bubble in ipairs(effect.bubbles) do
		if bubble.age < bubble.life then
			bubble.age += dt
			local progress = math.min(bubble.age / bubble.life, 1)
			bubble.velocity = bubble.velocity:Lerp(Vector3.yAxis * 2.4, math.min(dt * 2, 1))
			bubble.position += bubble.velocity * dt
			if bubble.position.Y >= ocean.Surface or progress >= 1 then
				bubble.age = bubble.life
				bubble.part.Transparency = 1
			else
				bubble.part.Position = bubble.position
				bubble.part.Size = Vector3.one * bubble.size * (1 + progress * 0.7)
				bubble.part.Transparency = 0.48 + 0.52 * progress * progress
			end
		end
	end
end

-- Pose cible, avec une onde continue et un fondu entre repos, nage et sprint.
local function pose(rig, state, t, p)
	local a = rig.axes
	local out = {}
	local swim, sprint = rig.swim, rig.sprint
	local w = rig.phase
	local rear = 3 + 5 * swim + 5 * sprint
	local peduncle = 5 + 7 * swim + 7 * sprint
	local tail = 7 + 11 * swim + 12 * sprint + (rig.brake or 0)*5
	local turn = math.clamp(rig.turn * 4, -10, 10)
	out.Rear = rot(a.Rear.U, rear * math.sin(w) - turn * 0.4)
	out.Peduncle = rot(a.Peduncle.U, peduncle * math.sin(w - 0.85) - turn * 0.6)
	out.TailFin = rot(a.TailFin.U, tail * math.sin(w - 1.7) - turn * 0.7)
	-- Les pectorales stabilisent et freinent au repos ; elles se replient pendant le sprint.
	local finAmplitude = (15 - 5 * swim + 19*(rig.brake or 0)) * (1 - 0.78 * sprint)
	local left = finAmplitude * math.sin(w * 0.5 + 0.3)
	local right = finAmplitude * math.sin(w * 0.5 + 1.1)
	out.PectoralFin_L = rot(a.PectoralFin_L.F, left + turn * 0.4) * rot(a.PectoralFin_L.U, -24 * sprint)
	out.PectoralFin_R = rot(a.PectoralFin_R.F, -right + turn * 0.4) * rot(a.PectoralFin_R.U, 24 * sprint)
	out.DorsalFin = rot(a.DorsalFin.S, 3 * math.sin(w - 0.4) - 13 * sprint) * rot(a.DorsalFin.F, -turn * 0.3)
	out.Root = CFrame.new(a.Root.U * (0.13 - 0.09 * swim) * math.sin(t * 1.5)) * rot(a.Root.F, (2 - sprint) * math.sin(w))
	out.Body = rot(a.Body.U, (1.5 + 2.5 * swim) * math.sin(w + 0.8)) * rot(a.Body.S, 1.5 * math.sin(t * 1.1) - 3 * sprint)
	if state == "tension" then
		local pull = math.clamp(rodTension, 0, 1)
		out.Body = rot(a.Body.S, -5 - 8 * pull) * rot(a.Body.U, 4 * math.sin(t * 13))
		out.Rear = rot(a.Rear.U, 12 * math.sin(w))
		out.Peduncle = rot(a.Peduncle.U, 21 * math.sin(w - 0.8))
		out.TailFin = rot(a.TailFin.U, 28 * math.sin(w - 1.6))
		out.PectoralFin_L = rot(a.PectoralFin_L.F, 22 + 10 * math.sin(w))
	elseif state == "cast" then
		local e = math.sin(math.pi * math.clamp(p / 0.7, 0, 1))
		out.Body = rot(a.Body.S, 9 * e) * rot(a.Body.U, -8 * e)
		out.PectoralFin_L = rot(a.PectoralFin_L.F, 24 * e)
		out.DorsalFin = CFrame.new(a.DorsalFin.U * 0.25 * e) * rot(a.DorsalFin.S, 20 * e)
		out.TailFin = rot(a.TailFin.U, 35 * math.sin(p * 18) * (1 - math.clamp(p / 0.7, 0, 1)))
	elseif state == "joy" then
		local e = math.sin(math.pi * math.clamp(p / 1.2, 0, 1))
		out.Root = CFrame.new(a.Root.U * 1.2 * e) * rot(a.Root.F, 8 * math.sin(p * 10) * e)
		out.Body = rot(a.Body.S, -12 * e)
		out.PectoralFin_L = rot(a.PectoralFin_L.F, 55 * e)
		out.PectoralFin_R = rot(a.PectoralFin_R.F, -55 * e)
		out.DorsalFin = CFrame.new(a.DorsalFin.U * 0.2 * e) * rot(a.DorsalFin.S, 15 * e)
		out.TailFin = rot(a.TailFin.U, 30 * math.sin(p * 14) * e)
	end
	-- La nageoire droite continue de suivre la canne.
	if state ~= "idle" then
		local sh = rodAngles(state, t, p, rodTension)
		out.PectoralFin_R = rot(a.PectoralFin_R.F, -0.6 * sh - 15)
	end
	local blink = math.sin(math.pi * math.clamp((rig.blinkUntil - os.clock()) / 0.18, 0, 1))
	out.Eye_L = CFrame.new(-a.Eye_L.F * 0.2 * blink)
	out.Eye_R = CFrame.new(-a.Eye_R.F * 0.2 * blink)
	return out
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if localState == "cast" and now - stateStart > 0.7 then setState("idle") end
	if localState == "joy" and now - stateStart > 1.2 then setState("idle") end
	dt = math.min(dt, 0.1)
	local alpha = 1 - math.exp(-dt * 18)
	local camPos = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character
		local model = char and char:FindFirstChild("FishModel")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if model and root and pl ~= player and camPos and (root.Position - camPos).Magnitude > FAR_FISH then
			local farRig = rigs[model]
			if farRig and farRig.aquaticEffects and farRig.aquaticEffects.lastPos then
				clearAquaticEffects(farRig.aquaticEffects)
			end
			model = nil
		end
		if model and root then
			local rig = rigs[model]
			if rig == nil then
				rig = prepare(model) or false
				rigs[model] = rig
				if rig then rig.aquaticEffects = createAquaticEffects(model, rig) end
			end
			if rig then
				if now > rig.nextBlink then
					rig.blinkUntil, rig.nextBlink = now + 0.18, now + math.random(25, 55) / 10
				end
				local state = pl == player and localState or "idle"
				local v = root.AssemblyLinearVelocity
				local speed = Vector3.new(v.X, v.Y * 0.75, v.Z).Magnitude
				local hum = char:FindFirstChildOfClass("Humanoid")
				local ocean = Config.Ocean
				local pos = root.Position
				local inWater = pos.Y <= ocean.Surface + 1.5 and pos.Y >= ocean.Floor
					and pos.X >= ocean.MinX and pos.X <= ocean.MaxX and pos.Z >= ocean.MinZ and pos.Z <= ocean.MaxZ
				local moving = not root.Anchored and inWater and speed > 2
				rig.brake=math.max((rig.brake or 0)*math.exp(-dt*5),math.clamp(((rig.speed or speed)-speed)/8,0,1))
				rig.speed=speed
				local swimTarget = moving and math.clamp(speed / Biomes.Swim.Speed, 0, 1) or 0
				local sprintTarget = moving and hum and hum.WalkSpeed >= Biomes.Swim.SprintSpeed
					and math.clamp((speed - 16) / 25, 0, 1) or 0
				local blend = 1 - math.exp(-dt * 5)
				rig.swim += (swimTarget - rig.swim) * blend
				rig.sprint += (sprintTarget - rig.sprint) * blend
				local beat = state == "tension" and 2.5 or (0.42 + 0.85 * rig.swim + 1.05 * rig.sprint)
				rig.phase = (rig.phase + dt * math.pi * 2 * beat) % (math.pi * 4)

				-- Orientation du poisson et depart de la ligne a la bouche.
				if rig.weld and rig.weld.Parent then
					local h = steer(rig, root, dt)
					local stream=currents.flow(pos)
					h*=CFrame.Angles(-.009*stream.Y+.08*rig.brake,0,stream:Dot(h.RightVector)*.012)
					rig.h = h
					rig.weld.C0 = root.CFrame:Inverse() * h * rig.k
					local att = root:FindFirstChild("LineAnchor")
					if att and typeof(rig.mouth) == "Vector3" then att.Position = root.CFrame:PointToObjectSpace(h * rig.mouth) end
				end
				local target = pose(rig, state, now, now - stateStart)
				for n, cf in pairs(target) do
					local bone = rig.bones[n]
					bone.Transform = bone.Transform:Lerp(cf, alpha)
				end
				updateAquaticEffects(rig, root, dt, inWater)
				if rig.rod == nil then rig.rod = rodRig(model) end
				if rig.rod then rodPose(rig, root, state, now, now - stateStart, pl == player and rodTension or 0, dt) end
			end
		end
	end
end)
