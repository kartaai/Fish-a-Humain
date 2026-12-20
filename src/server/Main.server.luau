-- Fish a Human! P1 · serveur : monde, PNJ, peche, tension, capture, installation.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Config = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Config"))
local B, Z = Config.Beach, Config.Zone

local remotes = Instance.new("Folder")
remotes.Name = "FAHRemotes"
remotes.Parent = ReplicatedStorage
local function newRemote(name)
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local CastRemote, HoldRemote, BaitRemote = newRemote("Cast"), newRemote("Hold"), newRemote("Bait")
local StateRemote, MsgRemote, AbandonRemote = newRemote("State"), newRemote("Msg"), newRemote("Abandon")

-- Monde (cree a l'execution, la place Studio reste intacte)
local world = Instance.new("Folder")
world.Name = "FAH_World"
world.Parent = workspace
local function block(name, size, pos, color, transparency, collide, parent, shape)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.Position, p.Color = name, true, size, pos, color
	p.Transparency = transparency or 0
	p.CanCollide = collide ~= false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or world
	return p
end
block("Sand", Vector3.new(80, 10, 120), Vector3.new(40, 5, 0), Color3.fromRGB(240, 215, 150))
block("Water", Vector3.new(80, 10, 120), Vector3.new(-40, 5, 0), Color3.fromRGB(40, 190, 200), 0.55, false)
-- Fond invisible (le poisson nage pres de la surface) et parois invisibles autour de l'eau
block("SwimFloor", Vector3.new(80, 1, 120), Vector3.new(-40, 5.5, 0), Color3.new(1, 1, 1), 1, true)
for _, w in ipairs({
	{ Vector3.new(1, 12, 122), Vector3.new(-80.5, 6, 0) },
	{ Vector3.new(82, 12, 1), Vector3.new(-40, 6, 60.5) },
	{ Vector3.new(82, 12, 1), Vector3.new(-40, 6, -60.5) },
}) do
	block("SwimWall", w[1], w[2], Color3.new(1, 1, 1), 1, true)
end

local function msg(player, text)
	MsgRemote:FireClient(player, text)
end

-- PNJ
local npcs = {}
local function randomBeachPoint()
	return Vector3.new(math.random(B.MinX + 2, B.MaxX - 2), B.Top, math.random(-B.HalfZ + 3, B.HalfZ - 3))
end
local function countAlive(job)
	local n = 0
	for _, npc in ipairs(npcs) do
		if npc.alive and npc.job == job then n += 1 end
	end
	return n
end
local function forgetNpc(npc)
	local i = table.find(npcs, npc)
	if i then table.remove(npcs, i) end
end
local function buildNpcModel(job)
	local def = Config.Jobs[job]
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = Color3.fromRGB(245, 205, 160)
	for _, k in ipairs({ "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }) do
		desc[k] = def.Color
	end
	local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
	model.Name = def.Label
	local root, humanoid, head = model:WaitForChild("HumanoidRootPart"), model:WaitForChild("Humanoid"), model:WaitForChild("Head")
	humanoid.WalkSpeed = 8
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local hat = Instance.new("Part")
	hat.Size, hat.Color, hat.CanCollide, hat.Massless = Vector3.new(2.4, 0.5, 2.4), def.Hat, false, true
	hat.CFrame = head.CFrame * CFrame.new(0, 0.9, 0)
	hat.Parent = model
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = head, hat, hat
	local tag = Instance.new("BillboardGui")
	tag.Size, tag.StudsOffset, tag.AlwaysOnTop, tag.Adornee = UDim2.fromOffset(120, 26), Vector3.new(0, 3, 0), true, head
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency, label.TextScaled = UDim2.fromScale(1, 1), 1, true
	label.Text, label.TextColor3, label.Font = def.Label, Color3.new(1, 1, 1), Enum.Font.FredokaOne
	label.Parent = tag
	tag.Parent = head
	return { model = model, humanoid = humanoid, root = root, job = job, alive = true, reservedBy = nil }
end
local function makeNpc(job)
	local npc = buildNpcModel(job)
	local model, humanoid = npc.model, npc.humanoid
	model.Parent = world
	model:PivotTo(CFrame.new(randomBeachPoint() + Vector3.new(0, 4, 0)))
	table.insert(npcs, npc)
	task.spawn(function()
		while npc.alive and model.Parent do
			if not npc.reservedBy then humanoid:MoveTo(randomBeachPoint()) end
			task.wait(math.random(30, 60) / 10)
		end
	end)
	return npc
end
for job in pairs(Config.Jobs) do
	for _ = 1, Config.NpcPerJob do task.spawn(makeNpc, job) end
end

-- Sessions
local sessions, claimedDomes = {}, {}
local assignWaiting
local function buildDome(session)
	for i, pos in ipairs(Config.Domes) do
		if not claimedDomes[i] then
			claimedDomes[i] = true
			session.domeIndex, session.domePos = i, pos
			local f = Instance.new("Folder")
			f.Name = "Dome_" .. i
			f.Parent = world
			session.domeFolder = f
			block("Glass", Vector3.new(34, 34, 34), pos + Vector3.new(0, 8, 0), Color3.fromRGB(190, 235, 255), 0.75, false, f, Enum.PartType.Ball)
			block("Ground", Vector3.new(30, 0.4, 30), pos + Vector3.new(0, 0.2, 0), Color3.fromRGB(120, 190, 100), 0, true, f)
			return true
		end
	end
	return false
end

local function cleanAttempt(a)
	if a.bait then a.bait:Destroy() end
	if a.beam then a.beam:Destroy() end
end
local function release(player, session, a, text)
	if a.done then return end
	a.done = true
	a.npc.reservedBy = nil
	if a.npc.model.Parent then a.npc.humanoid.WalkSpeed = 8 end
	cleanAttempt(a)
	if session.attempt == a then session.attempt = nil end
	session.holding = false
	if player.Parent then
		StateRemote:FireClient(player, { phase = "idle" })
		if text then msg(player, text) end
	end
end

local function domeCounts(session)
	local used, perJob = 0, {}
	for i = 1, #Config.Slots do
		local job = session.slots[i]
		if job then
			used += 1
			perJob[job] = (perJob[job] or 0) + 1
		end
	end
	return used, perJob
end

local function sendHud(player, session)
	if not player.Parent then return end
	local used = domeCounts(session)
	local stash = 0
	for _, n in pairs(session.stash) do stash += n end
	StateRemote:FireClient(player, { phase = "hud", hasDome = session.domePos ~= nil, domeZ = session.domePos and session.domePos.Z, domeX = session.domePos and session.domePos.X, used = used, total = #Config.Slots, stash = stash })
end

local function buildRestaurant(player, session)
	if session.restaurant then return end
	session.restaurant = true
	local c = session.domePos
	local b = block("Restaurant", Vector3.new(10, 6, 8), c + Vector3.new(0, 3.4, 0), Color3.fromRGB(235, 90, 70), 0, true, session.domeFolder)
	block("RestaurantRoof", Vector3.new(11, 1, 9), c + Vector3.new(0, 6.9, 0), Color3.fromRGB(250, 220, 90), 0, true, session.domeFolder)
	local sign = Instance.new("BillboardGui")
	sign.Size, sign.StudsOffset, sign.AlwaysOnTop, sign.Adornee = UDim2.fromOffset(200, 40), Vector3.new(0, 5, 0), true, b
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.TextScaled, l.Text = UDim2.fromScale(1, 1), 1, true, "RESTAURANT"
	l.TextColor3, l.Font = Color3.new(1, 1, 1), Enum.Font.FredokaOne
	l.Parent = sign
	sign.Parent = b
	msg(player, "Restaurant ouvert ! L'agriculteur et le cuisinier cooperent. Fin de la demo P1.")
end

local install
-- Reloge les prises en reserve des qu'une place autorisee existe (plafond par metier respecte).
-- La reserve est debitee au moment ou la place est reservee, une seule fois par prise.
local function relocateStash(player, session)
	if session.relocating or session.gone then return end
	session.relocating = true
	local moved = 0
	while not session.gone and session.domePos do
		local used, perJob = domeCounts(session)
		if used >= #Config.Slots then break end
		local pick
		for job, n in pairs(session.stash) do
			if n > 0 and (perJob[job] or 0) < Config.MaxPerJob then pick = job break end
		end
		if not pick then break end
		session.stash[pick] -= 1
		local npc = buildNpcModel(pick)
		npc.alive = false
		npc.model.Parent = world
		npc.model:PivotTo(CFrame.new(session.domePos + Vector3.new(0, 14, 0)))
		npc.fromStash = true
		install(player, session, npc)
		moved += 1
	end
	session.relocating = false
	if moved > 0 then msg(player, moved .. " prise(s) de la reserve relogee(s) sous la cloche.") end
	sendHud(player, session)
end

local function toStash(player, session, npc, text)
	session.stash[npc.job] = (session.stash[npc.job] or 0) + 1
	npc.model:Destroy()
	msg(player, text)
	sendHud(player, session)
end

function install(player, session, npc)
	if npc.installed or session.gone then
		if session.gone and npc.model.Parent then npc.model:Destroy() end
		return
	end
	npc.installed = true -- une prise ne s'installe qu'une fois
	if not session.domePos and buildDome(session) then -- une cloche a pu se liberer
		sendHud(player, session)
		task.spawn(relocateStash, player, session)
	end
	local label = Config.Jobs[npc.job].Label
	if not session.domePos then
		return toStash(player, session, npc, "Aucune cloche libre : " .. label .. " garde en reserve. Continue a pecher, il sera installe des qu'une cloche se libere.")
	end
	local used, perJob = domeCounts(session)
	if used >= #Config.Slots then
		return toStash(player, session, npc, "Cloche pleine (" .. used .. "/" .. #Config.Slots .. ") : " .. label .. " garde en reserve.")
	end
	if (perJob[npc.job] or 0) >= Config.MaxPerJob then
		return toStash(player, session, npc, label .. " en reserve : " .. Config.MaxPerJob .. " " .. label .. "s occupent deja la cloche. La derniere place reste libre pour un autre metier.")
	end
	local slotIndex
	for i = 1, #Config.Slots do
		if not session.slots[i] then slotIndex = i break end
	end
	session.slots[slotIndex] = npc.job -- reservee avant toute attente : pas de double attribution
	sendHud(player, session)
	local target = session.domePos + Config.Slots[slotIndex]
	local bubble = block("Bubble", Vector3.new(7, 7, 7), npc.root.Position, Color3.fromRGB(200, 240, 255), 0.5, false, world, Enum.PartType.Ball)
	session.inFlight[npc] = bubble
	for _, d in ipairs(npc.model:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true end
	end
	local from, to = npc.root.Position, target + Vector3.new(0, 4, 5)
	for i = 1, 30 do
		if session.gone or not npc.model.Parent then break end
		local p = from:Lerp(to, i / 30) + Vector3.new(0, math.sin(i / 30 * math.pi) * 6, 0)
		npc.model:PivotTo(CFrame.new(p))
		bubble.Position = p
		task.wait(0.05)
	end
	bubble:Destroy()
	session.inFlight[npc] = nil
	if session.gone or not session.domeFolder or not session.domeFolder.Parent then
		npc.model:Destroy() -- joueur parti pendant la bulle : rien ne reste dans le monde
		return
	end
	block("House", Vector3.new(8, 5, 8), target + Vector3.new(0, 2.9, 0), Color3.fromRGB(235, 200, 150), 0, true, session.domeFolder)
	block("HouseRoof", Vector3.new(9, 1, 9), target + Vector3.new(0, 5.9, 0), Color3.fromRGB(190, 70, 60), 0, true, session.domeFolder)
	npc.model.Parent = session.domeFolder
	npc.model:PivotTo(CFrame.new(target + Vector3.new(0, 3.2, 5.5)))
	session.installed[npc.job] = (session.installed[npc.job] or 0) + 1
	msg(player, label .. " installe sous la cloche !")
	if (session.installed.Farmer or 0) > 0 and (session.installed.Cook or 0) > 0 then buildRestaurant(player, session) end
end

local function capture(player, session, a)
	if a.done then return end
	a.done = true
	local npc = a.npc
	npc.alive, npc.reservedBy = false, nil
	forgetNpc(npc)
	cleanAttempt(a)
	if session.attempt == a then session.attempt = nil end
	session.holding = false
	session.captures += 1
	StateRemote:FireClient(player, { phase = "idle" })
	msg(player, "Capture ! " .. Config.Jobs[npc.job].Label .. " dans une bulle d'air.")
	task.spawn(install, player, session, npc)
	task.delay(5, function()
		if countAlive(npc.job) < Config.NpcPerJob then makeNpc(npc.job) end
	end)
end

local function runAttempt(player, session, a)
	local npc = a.npc
	local t0 = os.clock()
	while not a.done do
		if not npc.alive or not npc.model.Parent or not player.Parent then return release(player, session, a) end
		local d = ((npc.root.Position - a.bait.Position) * Vector3.new(1, 0, 1)).Magnitude
		if d < 4 then break end
		if os.clock() - t0 > 14 then return release(player, session, a, "Il a perdu l'interet. Reessaie, l'appat est gratuit !") end
		npc.humanoid:MoveTo(a.bait.Position)
		task.wait(0.25)
	end
	if a.done then return end
	a.phase = "hooked"
	npc.humanoid.WalkSpeed = 0
	msg(player, "Il a mordu ! Maintiens TIRER pour remonter, relache pour detendre. Reste dans la zone verte. LACHER pour abandonner.")
	local assisted = session.captures == 0
	local tension, progress, over, slack, acc = 0.3, 0, 0, 0, 0
	local hookedAt = os.clock()
	local last = hookedAt
	while not a.done do
		local now = os.clock()
		local dt = now - last
		last = now
		if not npc.alive or not npc.model.Parent or not player.Parent then return release(player, session, a) end
		if now - hookedAt > Config.HookTimeout then
			return release(player, session, a, "Trop long : il s'est decroche. Relance l'appat quand tu veux.")
		end
		if session.holding then tension = math.min(1, tension + 0.55 * dt) else tension = math.max(0, tension - 0.45 * dt) end
		if tension >= Z.Min and tension <= Z.Max then progress += (assisted and 0.2 or 0.12) * dt else progress = math.max(0, progress - 0.03 * dt) end
		over = tension > 0.9 and over + dt or math.max(0, over - dt)
		slack = tension < 0.1 and slack + dt or math.max(0, slack - dt)
		if not assisted then
			if over > 1.5 then return release(player, session, a, "La ligne a casse ! Relache avant la zone rouge.") end
			if slack > 3 then return release(player, session, a, "Il s'est echappe : ligne trop lache. Maintiens TIRER.") end
		end
		acc += dt
		if acc >= 0.1 then
			acc = 0
			StateRemote:FireClient(player, { phase = "tension", tension = tension, progress = progress, warn = tension > 0.85, left = Config.HookTimeout - (now - hookedAt) })
		end
		if progress >= 1 then return capture(player, session, a) end
		RunService.Heartbeat:Wait()
	end
end

AbandonRemote.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if s and s.attempt then release(player, s, s.attempt, "Ligne ramenee. Tu peux relancer quand tu veux.") end
end)
BaitRemote.OnServerEvent:Connect(function(player, name)
	local s = sessions[player]
	if s and typeof(name) == "string" and Config.Baits[name] then s.bait = name end
end)
HoldRemote.OnServerEvent:Connect(function(player, held)
	local s = sessions[player]
	if s then s.holding = held == true end
end)
CastRemote.OnServerEvent:Connect(function(player, pos)
	local s = sessions[player]
	if not s or typeof(pos) ~= "Vector3" or pos ~= pos then return end
	local now = os.clock()
	if now - s.lastCast < 0.25 then return end
	s.lastCast = now
	if pos.X < B.MinX or pos.X > B.MaxX or math.abs(pos.Z) > B.HalfZ then
		return msg(player, "Hors zone : touche le sable de la plage, pas le bord ni l'eau (aucun cout).")
	end
	local target = Vector3.new(pos.X, B.Top + 0.8, pos.Z)
	local cur = s.attempt
	if cur then
		if cur.phase == "approach" then cur.bait.Position = target else msg(player, "Ligne en cours : concentre-toi sur la tension.") end
		return
	end
	local best, bestD
	for _, npc in ipairs(npcs) do
		if npc.alive and not npc.reservedBy and Config.Jobs[npc.job].Bait == s.bait then
			local d = ((npc.root.Position - target) * Vector3.new(1, 0, 1)).Magnitude
			if d <= Config.NoticeRange and (not bestD or d < bestD) then best, bestD = npc, d end
		end
	end
	if not best then
		return msg(player, "Personne n'est attire par cet appat ici. Change d'appat ou rapproche-le d'un passant.")
	end
	best.reservedBy = player
	local bait = block("Bait", Vector3.new(1.6, 1.6, 1.6), target, Config.Baits[s.bait].Color, 0, false, world, Enum.PartType.Ball)
	local a = { id = HttpService:GenerateGUID(false), npc = best, bait = bait, phase = "approach", done = false }
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local anchor = root and root:FindFirstChild("LineAnchor")
	if anchor then
		local att = Instance.new("Attachment")
		att.Parent = bait
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = anchor, att, 0.15, 0.15
		beam.Color = ColorSequence.new(Color3.fromRGB(150, 110, 60))
		beam.Parent = bait
		a.beam = beam
	end
	s.attempt = a
	s.holding = false
	StateRemote:FireClient(player, { phase = "approach" })
	msg(player, "Appat lance. Tu peux le deplacer en touchant ailleurs.")
	task.spawn(runAttempt, player, s, a)
end)

local function setupCharacter(player, char)
	local root = char:WaitForChild("HumanoidRootPart")
	local humanoid = char:WaitForChild("Humanoid")
	humanoid.UseJumpPower, humanoid.JumpPower = true, 0
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then d.Transparency = 1 elseif d:IsA("Accessory") or d:IsA("Decal") then d:Destroy() end
	end
	local body = Instance.new("Part")
	body.Name, body.Shape, body.Size, body.Color = "FishBody", Enum.PartType.Ball, Vector3.new(3, 2.4, 2), Color3.fromRGB(255, 130, 30)
	body.CanCollide, body.Massless = false, true
	body.CFrame = root.CFrame
	local tail = Instance.new("WedgePart")
	tail.Size, tail.Color, tail.CanCollide, tail.Massless = Vector3.new(0.4, 1.8, 1.8), Color3.fromRGB(255, 190, 40), false, true
	tail.CFrame = root.CFrame * CFrame.new(-1.8, 0, 0)
	for _, p in ipairs({ body, tail }) do
		p.Parent = char
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = root, p, p
	end
	local att = Instance.new("Attachment")
	att.Name, att.Position, att.Parent = "LineAnchor", Vector3.new(1.5, 0.5, 0), root
	char:PivotTo(CFrame.new(-22, 9.5, 0))
end

-- Donne les cloches libres aux joueurs qui n'en ont pas, puis reloge leur reserve.
function assignWaiting()
	for p, sess in pairs(sessions) do
		if not sess.gone and not sess.domePos and buildDome(sess) then
			msg(p, "Une cloche s'est liberee : elle est a toi !")
			sendHud(p, sess)
			task.spawn(relocateStash, p, sess)
		end
	end
end

local function onPlayerAdded(player)
	local s = { bait = "Pizza", holding = false, captures = 0, lastCast = 0, installed = {}, slots = {}, stash = {}, inFlight = {}, restaurant = false }
	sessions[player] = s
	local hasDome = buildDome(s)
	player.CharacterAdded:Connect(function(char) setupCharacter(player, char) end)
	if player.Character then task.spawn(setupCharacter, player, player.Character) end
	task.delay(2, function()
		sendHud(player, s)
		msg(player, hasDome and "Tu es un poisson ! Choisis un appat (Pizza pour l'agriculteur, Poele pour le cuisinier), puis touche la plage pres de lui."
			or "Plus de cloche libre sur ce serveur : tes prises iront en reserve.")
	end)
end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, p) end
Players.PlayerRemoving:Connect(function(player)
	local s = sessions[player]
	if not s then return end
	s.gone = true
	if s.attempt then release(player, s, s.attempt) end
	for npc, bubble in pairs(s.inFlight) do -- prises en vol dans leur bulle
		bubble:Destroy()
		if npc.model.Parent then npc.model:Destroy() end
	end
	s.inFlight = {}
	for _, npc in ipairs(npcs) do
		if npc.reservedBy == player then npc.reservedBy = nil end
	end
	if s.domeIndex then claimedDomes[s.domeIndex] = nil end
	if s.domeFolder then s.domeFolder:Destroy() end
	sessions[player] = nil
	assignWaiting()
end)

-- Crochet de test, Studio uniquement : simule l'absence puis la liberation de cloches (critere 3 de P01).
if RunService:IsStudio() then
	local hook = Instance.new("BindableFunction")
	hook.Name = "FAHTest"
	hook.OnInvoke = function(cmd, assign)
		local player = Players:GetPlayers()[1]
		local s = player and sessions[player]
		if not s then return "pas de session" end
		if cmd == "dropDome" then
			if s.domeIndex then claimedDomes[s.domeIndex] = nil end
			if s.domeFolder then s.domeFolder:Destroy() end
			s.domeIndex, s.domePos, s.domeFolder, s.slots, s.restaurant = nil, nil, nil, {}, false
			for i = 1, #Config.Domes do
				if not claimedDomes[i] then claimedDomes[i] = "test" end
			end
			sendHud(player, s)
			return "cloches toutes occupees"
		elseif cmd == "freeDomes" then
			for i = 1, #Config.Domes do
				if claimedDomes[i] == "test" then claimedDomes[i] = nil end
			end
			if assign then assignWaiting() end
			return "cloches liberees"
		end
		return "commande inconnue"
	end
	hook.Parent = game:GetService("ServerStorage")
end
