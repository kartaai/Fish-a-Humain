-- Fish a Human! P2 · serveur : plage, PNJ, peche, tension, capture, ville, economie, sauvegarde.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local services = script.Parent:WaitForChild("Services")
local HumanFactory = require(services:WaitForChild("HumanFactory"))
local NpcFactory = require(services:WaitForChild("NpcFactory"))
local City = require(services:WaitForChild("City"))
local ProfileStore = require(services:WaitForChild("ProfileStore"))
local B, Z, E = Config.Beach, Config.Zone, Catalog.Economy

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
local RequestRemote = newRemote("Request") -- actions de ville, boutique et HumanDex

-- Monde (cree a l'execution, la place Studio reste intacte)
local world = Instance.new("Folder")
world.Name = "FAH_World"
world.Parent = workspace
local citiesFolder = Instance.new("Folder")
citiesFolder.Name = "Cities"
citiesFolder.Parent = world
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
block("SwimFloor", Vector3.new(80, 1, 120), Vector3.new(-40, 5.5, 0), Color3.new(1, 1, 1), 1, true)
for _, w in ipairs({
	{ Vector3.new(1, 12, 122), Vector3.new(-80.5, 6, 0) },
	{ Vector3.new(82, 12, 1), Vector3.new(-40, 6, 60.5) },
	{ Vector3.new(82, 12, 1), Vector3.new(-40, 6, -60.5) },
}) do
	block("SwimWall", w[1], w[2], Color3.new(1, 1, 1), 1, true)
end
-- Fond provisoire sous les villes
block("CityFloor", Vector3.new(260, 1, 380), Vector3.new(-210, -0.6, 0), Color3.fromRGB(70, 120, 150), 0, true)

local function msg(player, text)
	if player.Parent then MsgRemote:FireClient(player, text) end
end

-- ===== PNJ de la plage =====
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
local function makeNpc(job)
	local npc = NpcFactory.build(HumanFactory.rollTraits(job))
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
local function npcTarget()
	return Config.NpcPerJob + math.floor(#Players:GetPlayers() / Config.NpcPerJobPerPlayers)
end
-- Repeuple la plage (le nombre de PNJ suit le nombre de joueurs)
task.spawn(function()
	while true do
		for _, job in ipairs(Config.JobOrder) do
			if countAlive(job) < npcTarget() then makeNpc(job) end
		end
		task.wait(2)
	end
end)

-- ===== Sessions et profils =====
local sessions, claimedPlots = {}, {}

local function snapshot(s)
	local p = s.profile
	local installed, reserve = City.counts(p)
	local index = City.installedIndex(p)
	local humans = {}
	for id, f in pairs(p.Humans) do
		table.insert(humans, {
			Id = id, Job = f.Job, Title = HumanFactory.title(f), Rarity = f.Rarity, Mutation = f.Mutation,
			Personality = f.Personality, Aptitude = f.Aptitude, Size = f.Size, Mult = HumanFactory.multiplier(f),
			Slot = index[id], CaughtAt = f.CaughtAt,
		})
	end
	table.sort(humans, function(a, b)
		if (a.Slot ~= nil) ~= (b.Slot ~= nil) then return a.Slot ~= nil end
		return a.CaughtAt > b.CaughtAt
	end)
	local buildings = {}
	for _, b in ipairs(City.buildings(p)) do
		table.insert(buildings, { Id = b.def.Id, Label = b.def.Label, Active = b.active, Missing = b.missing, PerMinute = b.def.PerMinute, Effect = b.def.Effect, Mult = b.mult })
	end
	local districtPrice = City.districtPrice(p)
	local baits = {}
	for name in pairs(Config.Baits) do baits[name] = City.baitUnlocked(p, name) end
	local rod = Catalog.Rods[p.Rod]
	local nextRod = Catalog.Rods[p.Rod + 1]
	return {
		phase = "profile", coins = math.floor(p.Coins), rate = City.ratePerSecond(p) * 60, installed = installed, reserve = reserve,
		slots = City.slotCount(p), districts = p.Districts, districtPrice = districtPrice,
		nextDistrict = Catalog.Districts[p.Districts + 1] and Catalog.Districts[p.Districts + 1].Label or nil,
		rod = rod.Label, nextRod = nextRod and { Label = nextRod.Label, Price = nextRod.Price } or nil,
		decor = #p.Decor, decorMax = #Catalog.DecorSpots, humans = humans, buildings = buildings, dex = p.Dex, baits = baits,
		bait = s.bait, plotX = s.plotPos and s.plotPos.X, plotZ = s.plotPos and s.plotPos.Z, saveMode = s.readOnly and "off" or ProfileStore.Mode,
		captures = p.Captures,
	}
end

local function sendProfile(player)
	local s = sessions[player]
	if s and s.profile and player.Parent then StateRemote:FireClient(player, snapshot(s)) end
end

local function refresh(player)
	local s = sessions[player]
	if not s or s.gone then return end
	if s.cityFolder then City.render(s) end
	sendProfile(player)
end

local function claimPlot(s)
	for i, pos in ipairs(Config.Plots) do
		if not claimedPlots[i] then
			claimedPlots[i] = true
			s.plotIndex, s.plotPos = i, pos
			local f = Instance.new("Folder")
			f.Name = "City_" .. i
			f.Parent = citiesFolder
			s.cityFolder = f
			return true
		end
	end
	return false
end

local function addCoins(s, amount)
	s.profile.Coins = math.max(0, s.profile.Coins + amount)
end

local function spend(player, s, price)
	if s.profile.Coins < price then
		msg(player, ("Pas assez de coquillages (%d / %d)."):format(math.floor(s.profile.Coins), price))
		return false
	end
	s.profile.Coins -= price
	s.profile.Spent += price
	if not s.profile.FirstPurchaseSeconds then
		s.profile.FirstPurchaseSeconds = math.floor(s.profile.PlaySeconds)
		print(("[FAH] premier achat de %s apres %d s de jeu"):format(player.Name, s.profile.FirstPurchaseSeconds))
	end
	return true
end

-- Ouverture des batiments : bonus unique et deblocage d'appats
local function checkBuildings(player, s)
	for _, b in ipairs(City.buildings(s.profile)) do
		if b.active and not s.profile.Opened[b.def.Id] then
			s.profile.Opened[b.def.Id] = true
			addCoins(s, b.def.FirstBonus)
			local unlocked = {}
			for _, name in ipairs(Config.BaitOrder) do
				if Config.Baits[name].Unlock == b.def.Id then table.insert(unlocked, Config.Baits[name].Label) end
			end
			msg(player, ("%s ouvert ! +%d coquillages.%s"):format(b.def.Label, b.def.FirstBonus,
				#unlocked > 0 and (" Nouveaux appâts : " .. table.concat(unlocked, ", ") .. ".") or ""))
		end
	end
end

-- ===== Peche =====
local function cleanAttempt(a)
	if a.bait then a.bait:Destroy() end
	if a.beam then a.beam:Destroy() end
end
local function release(player, s, a, text)
	if a.done then return end
	a.done = true
	a.npc.reservedBy = nil
	if a.npc.model.Parent then a.npc.humanoid.WalkSpeed = 8 end
	cleanAttempt(a)
	if s.attempt == a then s.attempt = nil end
	s.holding = false
	if player.Parent then
		StateRemote:FireClient(player, { phase = "idle" })
		if text then msg(player, text) end
	end
end

-- Envoie la bulle vers sa place puis rend la ville. La place est reservee avant toute attente.
local function flyToCity(player, s, npc, id, slotIndex)
	local target = City.slotWorld(s.plotPos, s.profile, slotIndex)
	local bubble = block("Bubble", Vector3.new(7, 7, 7), npc.root.Position, Color3.fromRGB(200, 240, 255), 0.5, false, world, Enum.PartType.Ball)
	s.inFlight[npc] = bubble
	for _, d in ipairs(npc.model:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true end
	end
	local from, to = npc.root.Position, target + Vector3.new(0, 4, 5)
	for i = 1, 30 do
		if s.gone or not npc.model.Parent then break end
		local p = from:Lerp(to, i / 30) + Vector3.new(0, math.sin(i / 30 * math.pi) * 25, 0)
		npc.model:PivotTo(CFrame.new(p))
		bubble.Position = p
		task.wait(0.05)
	end
	bubble:Destroy()
	s.inFlight[npc] = nil
	if npc.model.Parent then npc.model:Destroy() end
	if s.gone then return end
	refresh(player)
	checkBuildings(player, s)
	sendProfile(player)
end

local function capture(player, s, a)
	if a.done then return end
	a.done = true
	local npc = a.npc
	npc.alive, npc.reservedBy = false, nil
	forgetNpc(npc)
	cleanAttempt(a)
	if s.attempt == a then s.attempt = nil end
	s.holding = false
	StateRemote:FireClient(player, { phase = "idle" })
	local p = s.profile
	p.Captures += 1
	local fiche = HumanFactory.makeFiche(npc.traits)
	local mult = HumanFactory.multiplier(fiche)
	local count = 0
	for _ in pairs(p.Humans) do count += 1 end
	if count >= E.MaxHumans then
		local coins = math.floor(E.CaptureCoins * mult * 3)
		addCoins(s, coins)
		npc.model:Destroy()
		msg(player, ("Ville et réserve pleines : %s échangé contre %d coquillages."):format(HumanFactory.title(fiche), coins))
		return sendProfile(player)
	end
	p.Humans[fiche.Id] = fiche
	local coins = math.max(1, math.floor(E.CaptureCoins * mult))
	addCoins(s, coins)
	local key = HumanFactory.dexKey(fiche)
	local stars = Catalog.find(Catalog.Rarities, fiche.Rarity).Stars
	local isNew = p.Dex[key] == nil
	p.Dex[key] = math.max(p.Dex[key] or 0, stars)
	if isNew then addCoins(s, E.DexBonus) end
	local text = ("Capture ! %s · +%d coquillages%s"):format(HumanFactory.title(fiche), coins, isNew and (" · Nouveau profil HumanDex +" .. E.DexBonus) or "")
	local slot = s.plotPos and City.freeSlot(p)
	if slot then
		p.Slots[tostring(slot)] = fiche.Id -- reservee avant l'animation : pas de double attribution
		msg(player, text .. " · direction ta ville !")
		task.spawn(flyToCity, player, s, npc, fiche.Id, slot)
	else
		npc.model:Destroy()
		msg(player, text .. (s.plotPos and " · Ville pleine : garde en réserve (achète un quartier)." or " · Pas de ville libre : garde en réserve."))
	end
	sendProfile(player)
end

local function runAttempt(player, s, a)
	local npc = a.npc
	local traits = npc.traits
	local pers = Catalog.find(Catalog.Personalities, traits.Personality) or {}
	local rod = Catalog.Rods[s.profile.Rod]
	local t0 = os.clock()
	while not a.done do
		if not npc.alive or not npc.model.Parent or not player.Parent then return release(player, s, a) end
		local d = ((npc.root.Position - a.bait.Position) * Vector3.new(1, 0, 1)).Magnitude
		if d < 4 then break end
		if os.clock() - t0 > (pers.ApproachTime or 14) then
			return release(player, s, a, "Il a perdu l'intérêt" .. (pers.Id == "Wary" and " (méfiant)" or "") .. ". Réessaie, l'appât est gratuit !")
		end
		npc.humanoid:MoveTo(a.bait.Position)
		task.wait(0.25)
	end
	if a.done then return end
	a.phase = "hooked"
	npc.humanoid.WalkSpeed = 0
	msg(player, "Il a mordu ! Maintiens TIRER pour remonter, relâche pour détendre. Reste dans la zone verte. LÂCHER pour abandonner.")
	local assisted = s.profile.Captures == 0
	local gain = (assisted and 0.2 or 0.12) * rod.Progress * (pers.Progress or 1)
	local tension, progress, over, slack, acc = 0.3, 0, 0, 0, 0
	local hookedAt = os.clock()
	local last = hookedAt
	while not a.done do
		local now = os.clock()
		local dt = now - last
		last = now
		if not npc.alive or not npc.model.Parent or not player.Parent then return release(player, s, a) end
		if now - hookedAt > Config.HookTimeout then
			return release(player, s, a, "Trop long : il s'est décroché. Relance l'appât quand tu veux.")
		end
		if s.holding then tension = math.min(1, tension + 0.55 * dt) else tension = math.max(0, tension - 0.45 * dt) end
		if tension >= Z.Min and tension <= Z.Max then progress += gain * dt else progress = math.max(0, progress - 0.03 * dt) end
		over = tension > 0.9 and over + dt or math.max(0, over - dt)
		slack = tension < 0.1 and slack + dt or math.max(0, slack - dt)
		if not assisted then
			if over > rod.Break then return release(player, s, a, "La ligne a cassé ! Relâche avant la zone rouge.") end
			if slack > rod.Slack then return release(player, s, a, "Il s'est échappé : ligne trop lâche. Maintiens TIRER.") end
		end
		acc += dt
		if acc >= 0.1 then
			acc = 0
			StateRemote:FireClient(player, { phase = "tension", tension = tension, progress = progress, warn = tension > 0.85, left = Config.HookTimeout - (now - hookedAt) })
		end
		if progress >= 1 then return capture(player, s, a) end
		RunService.Heartbeat:Wait()
	end
end

AbandonRemote.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if s and s.attempt then release(player, s, s.attempt, "Ligne ramenée. Tu peux relancer quand tu veux.") end
end)
BaitRemote.OnServerEvent:Connect(function(player, name)
	local s = sessions[player]
	if not s or not s.profile or typeof(name) ~= "string" or not Config.Baits[name] then return end
	if not City.baitUnlocked(s.profile, name) then
		local unlock = Config.Baits[name].Unlock
		local def = Catalog.building(unlock)
		msg(player, Config.Baits[name].Label .. " verrouillé : ouvre d'abord le " .. (def and def.Label or unlock) .. ".")
	else
		s.bait = name
	end
	sendProfile(player)
end)
HoldRemote.OnServerEvent:Connect(function(player, held)
	local s = sessions[player]
	if s then s.holding = held == true end
end)
CastRemote.OnServerEvent:Connect(function(player, pos)
	local s = sessions[player]
	if not s or not s.profile or typeof(pos) ~= "Vector3" or pos ~= pos then return end
	local now = os.clock()
	if now - s.lastCast < 0.25 then return end
	s.lastCast = now
	if pos.X < B.MinX or pos.X > B.MaxX or math.abs(pos.Z) > B.HalfZ then
		return msg(player, "Hors zone : touche le sable de la plage, pas le bord ni l'eau (aucun coût).")
	end
	local target = Vector3.new(pos.X, B.Top + 0.8, pos.Z)
	local cur = s.attempt
	if cur then
		if cur.phase == "approach" then cur.bait.Position = target else msg(player, "Ligne en cours : concentre-toi sur la tension.") end
		return
	end
	local bonus = City.noticeBonus(s.profile)
	local best, bestD, nearOther
	for _, npc in ipairs(npcs) do
		if npc.alive and not npc.reservedBy then
			local d = ((npc.root.Position - target) * Vector3.new(1, 0, 1)).Magnitude
			local pers = Catalog.find(Catalog.Personalities, npc.traits.Personality) or {}
			local range = Config.NoticeRange + bonus + (pers.Notice or 0)
			if d <= range then
				if Config.Jobs[npc.job].Bait == s.bait then
					if not bestD or d < bestD then best, bestD = npc, d end
				else
					nearOther = nearOther or npc
				end
			end
		end
	end
	if not best then
		local hint = ""
		if nearOther then hint = " " .. Config.Jobs[nearOther.job].Label .. " à proximité : il préfère " .. Config.Baits[Config.Jobs[nearOther.job].Bait].Label .. "." end
		return msg(player, "Personne n'est attiré par cet appât ici." .. hint)
	end
	best.reservedBy = player
	local bait = block("Bait", Vector3.new(1.6, 1.6, 1.6), target, Config.Baits[s.bait].Color, 0, false, world, Enum.PartType.Ball)
	bait:SetAttribute("Owner", player.UserId)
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
	local pers = Catalog.find(Catalog.Personalities, best.traits.Personality)
	msg(player, ("Appât lancé vers %s (%s : %s). Tu peux le déplacer en touchant ailleurs."):format(HumanFactory.title(best.traits), pers.Label, pers.Hint))
	task.spawn(runAttempt, player, s, a)
end)

-- ===== Actions de ville, boutique =====
local handlers = {}
function handlers.install(player, s, id)
	local p = s.profile
	if type(id) ~= "string" or not p.Humans[id] then return end
	if City.installedIndex(p)[id] then return msg(player, "Déjà installé.") end
	if not s.plotPos then return msg(player, "Pas de ville libre sur ce serveur.") end
	local slot = City.freeSlot(p)
	if not slot then return msg(player, "Ville pleine : achète un quartier ou retire un habitant.") end
	p.Slots[tostring(slot)] = id
	refresh(player)
	checkBuildings(player, s)
end
function handlers.remove(player, s, id)
	local p = s.profile
	local index = type(id) == "string" and City.installedIndex(p)[id]
	if not index then return end
	p.Slots[tostring(index)] = nil
	msg(player, HumanFactory.title(p.Humans[id]) .. " retourne en réserve.")
	refresh(player)
end
function handlers.release(player, s, id)
	local p = s.profile
	if type(id) ~= "string" or not p.Humans[id] then return end
	if City.installedIndex(p)[id] then return msg(player, "Retire-le d'abord de la ville.") end
	local f = p.Humans[id]
	local coins = math.max(1, math.floor(E.ReleaseCoins * HumanFactory.multiplier(f)))
	p.Humans[id] = nil
	addCoins(s, coins)
	msg(player, ("%s relâché sur la plage : +%d coquillages."):format(HumanFactory.title(f), coins))
	sendProfile(player)
end
function handlers.installAll(player, s)
	local p = s.profile
	if not s.plotPos then return end
	local index, moved = City.installedIndex(p), 0
	local list = {}
	for id, f in pairs(p.Humans) do
		if not index[id] then table.insert(list, f) end
	end
	table.sort(list, function(a, b) return HumanFactory.multiplier(a) > HumanFactory.multiplier(b) end)
	for _, f in ipairs(list) do
		local slot = City.freeSlot(p)
		if not slot then break end
		p.Slots[tostring(slot)] = f.Id
		moved += 1
	end
	msg(player, moved > 0 and (moved .. " habitant(s) installé(s).") or "Aucune place libre ou réserve vide.")
	refresh(player)
	checkBuildings(player, s)
end
function handlers.buyRod(player, s)
	local nextRod = Catalog.Rods[s.profile.Rod + 1]
	if not nextRod then return msg(player, "Tu as déjà la meilleure canne.") end
	if not spend(player, s, nextRod.Price) then return end
	s.profile.Rod += 1
	msg(player, nextRod.Label .. " achetée : remontée plus rapide, ligne plus solide.")
	sendProfile(player)
end
function handlers.buyDistrict(player, s)
	local price, def = City.districtPrice(s.profile)
	if not price then return msg(player, "Tous les quartiers sont construits.") end
	if not spend(player, s, price) then return end
	s.profile.Districts += 1
	msg(player, def.Label .. " construit : +" .. #def.Slots .. " places.")
	refresh(player)
end
function handlers.buyDecor(player, s, decorId)
	local def = type(decorId) == "string" and Catalog.Decorations[decorId]
	if not def then return end
	if #s.profile.Decor >= #Catalog.DecorSpots then return msg(player, "Plus d'emplacement de décoration.") end
	if not spend(player, s, def.Price) then return end
	table.insert(s.profile.Decor, decorId)
	msg(player, "Nouvelle décoration dans ta ville : " .. def.Label .. ".")
	refresh(player)
end
RequestRemote.OnServerEvent:Connect(function(player, kind, arg)
	local s = sessions[player]
	if not s or not s.profile or s.gone or type(kind) ~= "string" or not handlers[kind] then return end
	local now = os.clock()
	if now - (s.lastRequest or 0) < 0.15 then return end
	s.lastRequest = now
	handlers[kind](player, s, arg)
end)

-- ===== Personnage poisson =====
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
	char:PivotTo(CFrame.new(-22, 9.5, ((player.UserId % 7) - 3) * 6))
end

-- ===== Arrivee, sauvegarde, depart =====
local function save(player, s, releaseLock)
	if not s.profile or s.readOnly then return false end
	s.profile.LastSeen = os.time()
	s.profile.LastRate = City.ratePerSecond(s.profile)
	return ProfileStore.save(player.UserId, s.profile, releaseLock)
end

local function startSession(player)
	local s = { bait = "Pizza", holding = false, lastCast = 0, inFlight = {}, models = {}, ownerName = player.DisplayName }
	sessions[player] = s
	local profile, status = ProfileStore.load(player.UserId)
	if sessions[player] ~= s or not player.Parent then return end
	if not profile then
		-- Chargement impossible : on joue avec un profil temporaire qui ne sera jamais enregistre (aucun ecrasement).
		profile = ProfileStore.newProfile()
		s.readOnly = true
		task.delay(3, msg, player, "Sauvegarde indisponible (" .. tostring(status) .. ") : ta progression de cette partie ne sera pas enregistrée.")
	end
	s.profile = profile
	-- Revenus hors ligne, une seule fois par chargement (LastSeen est avance aussitot)
	if status == "loaded" then
		local away = math.clamp(os.time() - (profile.LastSeen or os.time()), 0, E.OfflineMaxSeconds)
		local gain = math.floor((profile.LastRate or 0) * away)
		profile.LastSeen = os.time()
		if gain > 0 then
			addCoins(s, gain)
			task.delay(3, msg, player, ("Pendant ton absence (%d min), ta ville a gagné %d coquillages."):format(math.floor(away / 60), gain))
		end
	end
	claimPlot(s)
	s.charConn = player.CharacterAdded:Connect(function(char) setupCharacter(player, char) end)
	if player.Character then task.spawn(setupCharacter, player, player.Character) end
	refresh(player)
	task.delay(2, function()
		sendProfile(player)
		if status == "new" then
			msg(player, "Tu es un poisson ! Choisis un appât (Pizza pour l'agriculteur, Poêle pour le cuisinier), puis touche la plage près de lui.")
		elseif status == "loaded" then
			msg(player, ("Bon retour ! %d habitants t'attendent."):format(select(1, City.counts(profile)) + select(2, City.counts(profile))))
		end
	end)
end

local function endSession(player, keepPlot)
	local s = sessions[player]
	if not s then return end
	s.gone = true
	if s.charConn then s.charConn:Disconnect() end
	if s.attempt then release(player, s, s.attempt) end
	for npc, bubble in pairs(s.inFlight) do
		bubble:Destroy()
		if npc.model.Parent then npc.model:Destroy() end
	end
	s.inFlight = {}
	for _, npc in ipairs(npcs) do
		if npc.reservedBy == player then npc.reservedBy = nil end
	end
	save(player, s, true)
	if not keepPlot then
		if s.plotIndex then claimedPlots[s.plotIndex] = nil end
		if s.cityFolder then s.cityFolder:Destroy() end
	end
	sessions[player] = nil
	return s
end

Players.PlayerAdded:Connect(startSession)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(startSession, p) end
Players.PlayerRemoving:Connect(function(player) endSession(player) end)
game:BindToClose(function()
	for player, s in pairs(sessions) do save(player, s, true) end
end)

-- Revenus de la ville, temps de jeu et sauvegarde automatique
task.spawn(function()
	local sinceSave = 0
	while true do
		task.wait(E.TickSeconds)
		sinceSave += E.TickSeconds
		for player, s in pairs(sessions) do
			if s.profile and not s.gone then
				local rate = City.ratePerSecond(s.profile)
				addCoins(s, rate * E.TickSeconds)
				s.profile.PlaySeconds += E.TickSeconds
				if player.Parent then StateRemote:FireClient(player, { phase = "coins", coins = math.floor(s.profile.Coins), rate = rate * 60 }) end
			end
		end
		if sinceSave >= E.AutosaveSeconds then
			sinceSave = 0
			for player, s in pairs(sessions) do task.spawn(save, player, s, false) end
		end
	end
end)

-- ===== Crochet de test, Studio uniquement =====
if RunService:IsStudio() then
	local hook = Instance.new("BindableFunction")
	hook.Name = "FAHTest"
	hook.OnInvoke = function(cmd, a1, a2)
		local player = Players:GetPlayers()[1]
		local s = player and sessions[player]
		if not s then return "pas de session" end
		if cmd == "coins" then
			addCoins(s, tonumber(a1) or 0)
			sendProfile(player)
			return math.floor(s.profile.Coins)
		elseif cmd == "catch" then -- prise directe (sans peche) : a1 = metier, a2 = mutation facultative
			local traits = HumanFactory.rollTraits(a1 or "Farmer")
			if a2 then traits.Mutation = a2 end
			local npc = NpcFactory.build(traits)
			npc.model.Parent = world
			npc.model:PivotTo(CFrame.new(randomBeachPoint() + Vector3.new(0, 4, 0)))
			capture(player, s, { npc = npc, done = false })
			return "ok"
		elseif cmd == "reload" then -- sauvegarde, quitte et revient (a1 = secondes d'absence simulees)
			local old = endSession(player)
			if old and a1 and old.profile then
				old.profile.LastSeen = os.time() - tonumber(a1)
				ProfileStore.save(player.UserId, old.profile, true)
			end
			startSession(player)
			return "recharge"
		elseif cmd == "wipe" then
			endSession(player)
			ProfileStore.wipeMemory(player.UserId)
			startSession(player)
			return "profil efface"
		elseif cmd == "state" then
			local snap = snapshot(s)
			snap.humans = #snap.humans
			snap.mode = ProfileStore.Mode
			snap.firstPurchase = s.profile.FirstPurchaseSeconds
			snap.dexCount = 0
			for _ in pairs(s.profile.Dex) do snap.dexCount += 1 end
			return HttpService:JSONEncode(snap)
		elseif cmd == "fill" then -- remplit la ville de a1 habitants aleatoires (test de charge 30 habitants)
			for i = 1, tonumber(a1) or 1 do
				local f = HumanFactory.makeFiche(HumanFactory.rollTraits(Config.JobOrder[(i - 1) % #Config.JobOrder + 1]))
				s.profile.Humans[f.Id] = f
			end
			handlers.installAll(player, s)
			return "ok"
		end
		return "commande inconnue"
	end
	hook.Parent = game:GetService("ServerStorage")
end
