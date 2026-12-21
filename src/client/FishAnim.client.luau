-- Fish a Human! · animations du poisson riggé (PoissonBloc), jouees par code sur les os (Bone.Transform), cote client.
-- Pourquoi pas une KeyframeSequence publiee : la place n'est pas publiee, une animation doit etre envoyee sur un compte
-- Roblox et appartenir au proprietaire du jeu pour se jouer ; ici tout reste dans Git, sans envoi, et suit l'etat en direct.
-- Bone.Transform n'est pas replique : chaque client anime tous les poissons. Le sien suit les phases de peche
-- (StateRemote, MsgRemote) ; ceux des autres joueurs passent seulement de l'attente a la nage selon leur vitesse.
-- Les axes sont deduits des os (avant = Body - TailFin, dos = DorsalFin - Body) : independant des axes d'import.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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
	return { bones = b, axes = axes, phase = math.random() * 10, nextBlink = os.clock() + math.random(20, 50) / 10, blinkUntil = 0,
		weld = (weld and weld:IsA("Weld") and typeof(k) == "CFrame") and weld or nil, k = k, mouth = mouth, dir = nil, roll = 0 }
end

-- Cap du poisson : a plat, tourne vers sa vitesse (tangage limite a 35 degres), roulis doux dans les virages.
-- Le HumanoidRootPart, lui, est couche et tourne par l'etat Swimming de Roblox : on ne le suit plus en rotation.
local MAX_PITCH = math.rad(35)
local function steer(rig, root, dt)
	local v = root.AssemblyLinearVelocity
	local flat = Vector3.new(v.X, 0, v.Z)
	if not rig.dir then
		local f = rig.weld and (root.CFrame * rig.weld.C0 * rig.k:Inverse()).LookVector or root.CFrame.RightVector
		f = Vector3.new(f.X, 0, f.Z)
		rig.dir = f.Magnitude > 0.01 and f.Unit or Vector3.new(1, 0, 0)
	end
	local target
	if not root.Anchored and v.Magnitude > 2 and flat.Magnitude > 0.5 then
		local pitch = math.clamp(math.atan2(v.Y, flat.Magnitude), -MAX_PITCH, MAX_PITCH)
		target = flat.Unit * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
	else
		local f = Vector3.new(rig.dir.X, 0, rig.dir.Z) -- a l'arret : on garde le cap et on se remet a plat
		target = f.Magnitude > 0.01 and f.Unit or Vector3.new(1, 0, 0)
	end
	local old = rig.dir
	local a = math.min(1, dt * 5)
	local d = CFrame.lookAt(Vector3.zero, old):Lerp(CFrame.lookAt(Vector3.zero, target), a).LookVector
	rig.dir = d
	-- roulis : vitesse de virage (signe du produit vectoriel), amorti
	local turn = old:Cross(d).Y / math.max(dt, 1 / 240)
	rig.roll += (math.clamp(-turn * 0.25, -0.5, 0.5) - rig.roll) * math.min(1, dt * 4)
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

-- Pose cible de chaque os selon l'etat et le temps
local function pose(rig, state, t, p, moving)
	local a = rig.axes
	local out = {}
	local freq, amps, fin, finFreq, sway = 1.5, { 6, 9, 12 }, 14, 2, 0
	if moving then
		-- nage : vague lente qui part du corps et s'amplifie jusqu'a la caudale, nageoires pectorales plaquees
		local fast = moving == "sprint"
		freq, amps, fin, finFreq, sway = fast and 4.2 or 3, fast and { 10, 18, 30 } or { 8, 15, 24 }, 8, fast and 4.2 or 3, fast and 6 or 4
	end
	if state == "tension" then freq, amps, fin, finFreq, sway = 12, { 16, 26, 38 }, 30, 10, 0 end
	local w = t * freq
	out.Rear = rot(a.Rear.U, amps[1] * math.sin(w))
	out.Peduncle = rot(a.Peduncle.U, amps[2] * math.sin(w - 0.7))
	out.TailFin = rot(a.TailFin.U, amps[3] * math.sin(w - 1.4))
	local flap = fin * math.sin(t * finFreq)
	out.PectoralFin_L = rot(a.PectoralFin_L.F, flap)
	out.PectoralFin_R = rot(a.PectoralFin_R.F, -flap)
	out.DorsalFin = rot(a.DorsalFin.S, 3 * math.sin(t * 1.3))
	out.Root = CFrame.new(a.Root.U * 0.12 * math.sin(t * 1.2)) * rot(a.Root.F, 2 * math.sin(t * 0.9))
	out.Body = state == "tension" and rot(a.Body.U, 4 * math.sin(t * 20))
		or (sway > 0 and rot(a.Body.U, sway * math.sin(w + 0.7)) or rot(a.Body.S, 2 * math.sin(t * 1.1)))
	if state == "cast" then
		-- lancer : dorsale qui se dresse, petit coup de queue
		local e = math.sin(math.pi * math.clamp(p / 0.7, 0, 1))
		out.DorsalFin = CFrame.new(a.DorsalFin.U * 0.25 * e) * rot(a.DorsalFin.S, 20 * e)
		out.TailFin = rot(a.TailFin.U, 35 * math.sin(p * 18) * (1 - math.clamp(p / 0.7, 0, 1)))
	elseif state == "joy" then
		-- capture : saut, nageoires grandes ouvertes
		local e = math.sin(math.pi * math.clamp(p / 1.2, 0, 1))
		out.Root = CFrame.new(a.Root.U * 1.2 * e) * rot(a.Root.F, 8 * math.sin(p * 10) * e)
		out.PectoralFin_L = rot(a.PectoralFin_L.F, 55 * e)
		out.PectoralFin_R = rot(a.PectoralFin_R.F, -55 * e)
		out.DorsalFin = CFrame.new(a.DorsalFin.U * 0.2 * e) * rot(a.DorsalFin.S, 15 * e)
		out.TailFin = rot(a.TailFin.U, 30 * math.sin(p * 14))
	end
	-- clignement : les os ne gerent pas l'echelle ; l'oeil recule dans la tete pendant 0,12 s
	local blink = os.clock() < rig.blinkUntil
	out.Eye_L = blink and CFrame.new(-a.Eye_L.F * 0.2) or CFrame.identity
	out.Eye_R = blink and CFrame.new(-a.Eye_R.F * 0.2) or CFrame.identity
	return out
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if localState == "cast" and now - stateStart > 0.7 then setState("idle") end
	if localState == "joy" and now - stateStart > 1.2 then setState("idle") end
	local alpha = math.min(1, dt * 12)
	local camPos = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character
		local model = char and char:FindFirstChild("FishModel")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		-- poissons des autres joueurs trop loin pour etre vus en detail : pas d'animation des os
		if model and root and pl ~= player and camPos and (root.Position - camPos).Magnitude > FAR_FISH then model = nil end
		if model and root then
			local rig = rigs[model]
			if rig == nil then
				rig = prepare(model) or false
				rigs[model] = rig
			end
			if rig then
				if now > rig.nextBlink then
					rig.blinkUntil, rig.nextBlink = now + 0.12, now + math.random(25, 55) / 10
				end
				-- orientation du poisson et depart de la ligne a la bouche
				if rig.weld and rig.weld.Parent then
					local h = steer(rig, root, dt)
					rig.weld.C0 = root.CFrame:Inverse() * h * rig.k
					local att = root:FindFirstChild("LineAnchor")
					if att and typeof(rig.mouth) == "Vector3" then att.Position = root.CFrame:PointToObjectSpace(h * rig.mouth) end
				end
				local v = root.AssemblyLinearVelocity
				local speed = Vector3.new(v.X, v.Y * 0.5, v.Z).Magnitude
				local moving = not root.Anchored and speed > 3 and (speed > 40 and "sprint" or "swim") or false
				local state = pl == player and localState or "idle"
				local target = pose(rig, state, now + rig.phase, now - stateStart, moving)
				for n, cf in pairs(target) do
					local bone = rig.bones[n]
					bone.Transform = bone.Transform:Lerp(cf, alpha)
				end
			end
		end
	end
end)
