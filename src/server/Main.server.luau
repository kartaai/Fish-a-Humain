-- Fish a Human! P4 + monde oceanique · serveur : ocean, terrariums, plage, PNJ, peche, tension, capture, ville, civilisation, economie, sauvegarde.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local services = script.Parent:WaitForChild("Services")
local HumanFactory = require(services:WaitForChild("HumanFactory"))
local Prestige=require(services.PrestigeService)
local Rolls=require(services.RarityService)
local NpcFactory = require(services:WaitForChild("NpcFactory"))
local City = require(services:WaitForChild("City"))
local ProfileStore = require(services:WaitForChild("ProfileStore"))
local Rules = require(services:WaitForChild("FishingRules"))
local Civilization = require(services:WaitForChild("Civilization"))
local CC = require(shared:WaitForChild("CivCatalog"))
local Progression = require(services:WaitForChild("Progression"))
local Exploration = require(services:WaitForChild("Exploration"))
local FishModel = require(services:WaitForChild("FishModel"))
local Ambiance = require(services:WaitForChild("Ambiance"))
local StartIsland = require(services:WaitForChild("StartIsland"))
local Terrarium = require(services:WaitForChild("Terrarium"))
local PathfindingService = game:GetService("PathfindingService")
local Biomes = require(shared:WaitForChild("Biomes"))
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
local SprintRemote = newRemote("Sprint") -- P5 : sprint de nage (endurance geree par le serveur)

-- Monde (cree a l'execution, la place Studio reste intacte)
require(services:WaitForChild("LagoonBakery"))()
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
	p.CanTouch = false -- aucun Touched dans le jeu : evite le calcul des contacts
	if p.Transparency >= 1 then p.CanQuery, p.CastShadow = false, false end -- reperes invisibles : ni visee ni ombre
	if shape then p.Shape = shape end
	p.Parent = parent or world
	return p
end
-- ===== Ocean partage (formes simples, construit au demarrage) =====
local O = Config.Ocean
local function sign(part, text, offset, color, size)
	local g = Instance.new("BillboardGui")
	g.Size, g.StudsOffset, g.AlwaysOnTop, g.Adornee, g.MaxDistance = size or UDim2.fromOffset(260, 46), offset or Vector3.new(0, 6, 0), false, part, 100
	g.Enabled = false -- le gestionnaire contextuel local decide de l'affichage
	local l = Instance.new("TextLabel")
	l.Name, l.Size, l.BackgroundTransparency, l.TextScaled, l.Text = "Text", UDim2.fromScale(1, 1), 1, true, text
	l.TextColor3, l.Font, l.TextStrokeTransparency = color or Color3.new(1, 1, 1), Enum.Font.FredokaOne, 0.2
	l.Parent = g
	g.Parent = part
	return l
end
local function wall(name, size, pos)
	local p = block(name, size, pos, Color3.new(1, 1, 1), 1, true)
	p.CanQuery = false -- invisible : bloque le poisson mais pas la visee
	return p
end
-- Fond marin et eau : l'eau Terrain donne la nage native de Roblox (PC, mobile, manette)
local terrain = workspace.Terrain
terrain.WaterTransparency, terrain.WaterColor, terrain.WaterWaveSize = 0.8, Color3.fromRGB(25, 110, 150), 0.08
block("Seabed", Vector3.new(O.MaxX - O.MinX, 4, O.MaxZ - O.MinZ), Vector3.new((O.MinX + O.MaxX) / 2, O.Floor - 2, (O.MinZ + O.MaxZ) / 2), Color3.fromRGB(70, 95, 110))
do
	local step = 248
	for x = O.MinX, O.MaxX - 1, step do
		for z = O.MinZ, O.MaxZ - 1, step do
			local w, d = math.min(step, O.MaxX - x), math.min(step, O.MaxZ - z)
			terrain:FillBlock(CFrame.new(x + w / 2, (O.Floor + O.Surface) / 2, z + d / 2), Vector3.new(w, O.Surface - O.Floor, d), Enum.Material.Water)
		end
		task.wait()
	end
end
-- Bords de l'ocean (invisibles)
local midX, midZ, h = (O.MinX + O.MaxX) / 2, (O.MinZ + O.MaxZ) / 2, O.Surface - O.Floor + 80
wall("OceanEdge", Vector3.new(2, h, O.MaxZ - O.MinZ), Vector3.new(O.MinX - 1, O.Floor + h / 2, midZ))
wall("OceanEdge", Vector3.new(2, h, O.MaxZ - O.MinZ), Vector3.new(O.MaxX + 1, O.Floor + h / 2, midZ))
wall("OceanEdge", Vector3.new(O.MaxX - O.MinX, h, 2), Vector3.new(midX, O.Floor + h / 2, O.MinZ - 1))
wall("OceanEdge", Vector3.new(O.MaxX - O.MinX, h, 2), Vector3.new(midX, O.Floor + h / 2, O.MaxZ + 1))
-- ===== P5 : cinq regions emergees du meme ocean (catalogue commun Biomes) =====
-- Chaque region : colonne de terre du fond a la surface, bande habitee face aux points de peche, relief en formes
-- simples, murs invisibles au ras de la cote (le poisson reste dans l'eau), panneau et points de peche balises.
local regionsFolder = Instance.new("Folder")
regionsFolder.Name = "Regions"
regionsFolder.Parent = world
local function cyl(name, diameter, height, pos, color, parent, material)
	local p = block(name, Vector3.new(height, diameter, diameter), pos, color, 0, true, parent, Enum.PartType.Cylinder)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	if material then p.Material = material end
	return p
end
local RELIEF = {
	Ice = function(f, r)
		local c = r.Center
		local g = block("Glacier", Vector3.new(146, 12, 58), Vector3.new(c.X, 16, c.Z - 24), Color3.fromRGB(235, 245, 255), 0, true, f)
		g.Material = Enum.Material.Ice
		for _, w in ipairs({ { Vector3.new(30, 26, 26), Vector3.new(c.X - 35, 35, c.Z - 32) }, { Vector3.new(26, 34, 24), Vector3.new(c.X + 25, 39, c.Z - 36) } }) do
			local wp = Instance.new("WedgePart")
			wp.Name, wp.Anchored, wp.Size, wp.Position, wp.Color, wp.Material = "IcePeak", true, w[1], w[2], Color3.fromRGB(210, 235, 255), Enum.Material.Ice
			wp.Parent = f
		end
		block("Igloo", Vector3.new(16, 16, 16), Vector3.new(c.X + 55, 22, c.Z - 20), Color3.fromRGB(250, 250, 255), 0, true, f, Enum.PartType.Ball)
	end,
	Jungle = function(f, r)
		local c = r.Center
		for i, h in ipairs({ { 40, 6 }, { 30, 6 }, { 20, 6 }, { 10, 5 } }) do
			block("Temple" .. i, Vector3.new(h[1], h[2], h[1]), Vector3.new(c.X, 10 + (i - 0.5) * 6, c.Z + 32), Color3.fromRGB(150, 140, 100), 0, true, f)
		end
		local rng = Random.new(7)
		for i = 1, 14 do
			local x, z = c.X + rng:NextNumber(-68, 68), c.Z + rng:NextNumber(4, 50)
			if math.abs(x - c.X) > 26 or z < c.Z + 10 then
				local h = rng:NextNumber(14, 24)
				cyl("Trunk", 2.5, h, Vector3.new(x, 10 + h / 2, z), Color3.fromRGB(110, 80, 50), f)
				block("Canopy", Vector3.new(12, 12, 12), Vector3.new(x, 10 + h + 3, z), Color3.fromRGB(40, 130 + i * 4, 50), 0, true, f, Enum.PartType.Ball)
			end
		end
	end,
	Metropolis = function(f, r)
		local c = r.Center
		block("Road", Vector3.new(6, 0.4, r.Size.Z - 4), Vector3.new(c.X - 13, 10.2, c.Z), Color3.fromRGB(60, 60, 70), 0, true, f)
		local i = 0
		for _, x in ipairs({ c.X + 5, c.X + 38 }) do
			for _, z in ipairs({ c.Z - 60, c.Z - 20, c.Z + 20, c.Z + 60 }) do
				i += 1
				local h = 30 + (i * 17) % 60
				local t = block("Tower", Vector3.new(20, h, 22), Vector3.new(x, 10 + h / 2, z), Color3.fromRGB(120 + (i * 13) % 60, 130, 170), 0, true, f)
				block("Neon", Vector3.new(20.4, 1.2, 22.4), Vector3.new(x, 10 + h - 3, z), i % 2 == 0 and Color3.fromRGB(80, 240, 255) or Color3.fromRGB(255, 80, 200), 0, false, f).Material = Enum.Material.Neon
				t.Material = Enum.Material.SmoothPlastic
			end
		end
	end,
	Volcano = function(f, r)
		local c = r.Center
		for i, d in ipairs({ 60, 46, 32, 20 }) do
			cyl("Cone" .. i, d, 12, Vector3.new(c.X, 10 + (i - 0.5) * 12, c.Z + 25), Color3.fromRGB(80 - i * 6, 55, 50), f, Enum.Material.Basalt)
		end
		block("Lava", Vector3.new(14, 14, 14), Vector3.new(c.X, 60, c.Z + 25), Color3.fromRGB(255, 110, 20), 0, false, f, Enum.PartType.Ball).Material = Enum.Material.Neon
		for _, x in ipairs({ -40, 40 }) do
			block("LavaRock", Vector3.new(10, 6, 10), Vector3.new(c.X + x, 13, c.Z + 14), Color3.fromRGB(60, 40, 35), 0, true, f)
		end
	end,
}
for _, id in ipairs(Biomes.Order) do
	local r = Biomes.Regions[id]
	local f = Instance.new("Folder")
	f.Name = id
	f.Parent = regionsFolder
	local top = Biomes.LandTop
	local height = top - O.Floor
	local c, sx, sz = r.Center, r.Size.X / 2 + 0.6, r.Size.Z / 2 + 0.6
	if r.Island then
		-- Ile tropicale modelisee dans Blender (remplace l'ancienne plage rectangulaire, voir sources/ile)
		local ok, err = pcall(StartIsland.build, f, O)
		if not ok then warn("[FAH] Ile tropicale : " .. tostring(err)) end
		-- Bord de l'eau : les humains ne descendent pas dans l'ocean (invisible, ne gene pas la visee)
		local w = r.Walk
		wall("CoastWall", Vector3.new(1, 40, w.MaxZ - w.MinZ + 60), Vector3.new(w.MinX - 2, top + 15, (w.MinZ + w.MaxZ) / 2)).Parent = f
	else
	local land = block(id == "Start" and "Sand" or "Land", Vector3.new(r.Size.X, height, r.Size.Z), Vector3.new(r.Center.X, O.Floor + height / 2, r.Center.Z), r.Color, 0, true, f)
	land:SetAttribute("Region", id)
	if id == "Ice" then land.Material = Enum.Material.Snow elseif id == "Jungle" then land.Material = Enum.Material.Grass end
	-- Bande habitee (plage) bien visible
	local w = r.Walk
	local band = block("Shore", Vector3.new(w.MaxX - w.MinX, 0.2, w.MaxZ - w.MinZ), Vector3.new((w.MinX + w.MaxX) / 2, top + 0.1, (w.MinZ + w.MaxZ) / 2),
		id == "Start" and r.Color or r.Color:Lerp(Color3.fromRGB(240, 215, 150), 0.35), 0, true, f)
	band:SetAttribute("Region", id)
	if RELIEF[id] then RELIEF[id](f, r) end
	for _, wdef in ipairs({ { Vector3.new(1, 40, r.Size.Z + 2), Vector3.new(c.X - sx, top + 15, c.Z) }, { Vector3.new(1, 40, r.Size.Z + 2), Vector3.new(c.X + sx, top + 15, c.Z) },
		{ Vector3.new(r.Size.X + 2, 40, 1), Vector3.new(c.X, top + 15, c.Z - sz) }, { Vector3.new(r.Size.X + 2, 40, 1), Vector3.new(c.X, top + 15, c.Z + sz) } }) do
		wall("CoastWall", wdef[1], wdef[2]).Parent = f
	end
	end
	local marker = block("RegionSign", Vector3.new(1, 1, 1), Vector3.new(c.X, top + 70, c.Z), Color3.new(1, 1, 1), 1, false, f)
	sign(marker, ("%s · pêche dès le niveau %d%s"):format(r.Label, r.Level, r.Age > 1 and (" · " .. Biomes.AgeLabels[r.Age]:lower()) or ""), Vector3.new(0, 0, 0),
		Color3.fromRGB(255, 230, 120), UDim2.fromOffset(380, 50))
	-- Points de peche : bouee + panneau
	for i, sp in ipairs(r.Spots) do
		block("Buoy", Vector3.new(3, 3, 3), Vector3.new(sp.X, O.Surface + 0.8, sp.Z), Color3.fromRGB(255, 120, 30), 0, false, f, Enum.PartType.Ball).Name = "Spot" .. i
		sign(block("SpotSign", Vector3.new(1, 1, 1), Vector3.new(sp.X, O.Surface + 8, sp.Z), Color3.new(1, 1, 1), 1, false, f),
			"Point de pêche " .. i, Vector3.new(0, 0, 0), Color3.fromRGB(255, 160, 60), UDim2.fromOffset(160, 30))
	end
	task.wait()
end

-- ===== P5.3 : 12 terrariums disperses sur le fond (modele Blender, voir Services/Terrarium) =====
local plotsFolder = Instance.new("Folder")
plotsFolder.Name = "Plots"
plotsFolder.Parent = world

for i, c in ipairs(Config.Plots) do
	Terrarium.build(plotsFolder, i, c)
	Terrarium.terrain(terrain, c)
	task.wait()
end
-- Ambiance sous-marine (eclairage, terrariums habilles, allees, recifs) : decor seul, sans effet sur le jeu
task.spawn(function()
	local ok, err = pcall(Ambiance.build, world, Config.Plots, Config.TerrariumRadius, O, Biomes.Regions)
	if not ok then warn("[FAH] Ambiance : " .. tostring(err)) end
end)

local function spawnPoint(s)
	if s and s.plotPos then return s.plotPos + Vector3.new(0, 40, Config.TerrariumRadius + 18) end
	local sp = Biomes.Regions.Start.Spots[2]
	return Vector3.new(sp.X, O.Surface - 2, sp.Z)
end

local function msg(player, text)
	if player.Parent then MsgRemote:FireClient(player, text) end
end

-- ===== PNJ des regions (geres par le serveur, un seul systeme pour les cinq regions) =====
-- Chaque PNJ appartient a une region. Un PNJ reserve par un joueur (reservedBy, pose sans attente au lancer)
-- ne peut pas etre vise par un autre : deux joueurs n'obtiennent jamais le meme humain.
-- Les populations se renouvellent toutes les 2 s et augmentent avec le nombre de joueurs proches de la region.
local npcs = {}
local walkPath
local function randomWalkPoint(regionId)
	local w = Biomes.Regions[regionId].Walk
	return Vector3.new(math.random(w.MinX + 2, w.MaxX - 2), Biomes.LandTop, math.random(w.MinZ + 2, w.MaxZ - 2))
end
-- Trajet a pied par PathfindingService (batiments, muret, escaliers) ; s'interrompt si le PNJ est reserve par un appat
local function computePath(npc, target)
	-- un objet Path par PNJ, reutilise a chaque trajet (un second seulement si un calcul est deja en cours)
	local path = (not npc.pathBusy) and npc.path
	local own = path ~= nil and path ~= false
	if not path then
		path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6 })
		if not npc.path then npc.path, own = path, true end
	end
	if own then npc.pathBusy = true end
	local ok = pcall(path.ComputeAsync, path, npc.root.Position, target)
	local wps = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
	if own then npc.pathBusy = false end
	return wps
end
walkPath = function(npc, target)
	local wps = computePath(npc, target)
	if not wps then return npc.humanoid:MoveTo(target) end
	for _, wp in ipairs(wps) do
		if npc.reservedBy or not npc.alive or not npc.model.Parent then return end
		if wp.Action == Enum.PathWaypointAction.Jump then npc.humanoid.Jump = true end
		npc.humanoid:MoveTo(wp.Position)
		local t = os.clock()
		while os.clock() - t < 3 and ((npc.root.Position - wp.Position) * Vector3.new(1, 0, 1)).Magnitude > 2.5 do
			if npc.reservedBy or not npc.alive then return end
			task.wait(0.15)
		end
	end
end
local function randomBeachPoint()
	return randomWalkPoint("Start")
end
local function countAlive(regionId, species)
	local n = 0
	for _, npc in ipairs(npcs) do
		if npc.alive and npc.region == regionId and npc.species == species and not npc.owner then n += 1 end
	end
	return n
end
local function forgetNpc(npc)
	local i = table.find(npcs, npc)
	if i then table.remove(npcs, i) end
end
local function makeNpc(species, traits, regionId, pos)
	traits = traits or HumanFactory.rollTraits(species, regionId,true)
	regionId = regionId or traits.Region or "Start"
	traits.Region = regionId
	local npc = NpcFactory.build(traits)
	npc.region, npc.species = regionId, Biomes.speciesOf(traits)
	local fm = Rules.fightMods(traits, regionId)
	npc.walkSpeed = fm.WalkSpeed
	npc.humanoid.WalkSpeed = npc.walkSpeed
	local model, humanoid = npc.model, npc.humanoid
	model.Parent = world
	model:PivotTo(CFrame.new((pos or randomWalkPoint(regionId)) + Vector3.new(0, 4, 0)))
	table.insert(npcs, npc)
	-- Jungle : changements de direction plus frequents (humains imprevisibles)
	local pause = regionId == "Jungle" and { 12, 30 } or { 30, 60 }
	task.spawn(function()
		while npc.alive and model.Parent do
			if not npc.reservedBy then
				if Biomes.Regions[regionId].Island then
					-- Ile : plage (55 %), son lieu de metier (25 %) ou la place du village (20 %), par les chemins et les escaliers
					local roll, dest = math.random(), nil
					if roll < 0.25 then dest = StartIsland.homeOf(npc.species) elseif roll < 0.45 then dest = StartIsland.randomVillagePoint() end
					walkPath(npc, dest or randomWalkPoint(regionId))
				else
					humanoid:MoveTo(randomWalkPoint(regionId))
				end
			end
			task.wait(math.random(pause[1], pause[2]) / 10)
		end
	end)
	return npc
end
local function destroyNpc(npc)
	npc.alive = false
	forgetNpc(npc)
	if npc.model.Parent then npc.model:Destroy() end
end
local function playersNear(regionId)
	local n = 0
	for _, pl in ipairs(Players:GetPlayers()) do
		local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if root and Biomes.distanceToRegion(regionId, root.Position) < 250 then n += 1 end
	end
	return n
end
-- Renouvellement : la base (PerSpecies) reste toujours presente, meme si un autre joueur vide la region
task.spawn(function()
	while true do
		for _, id in ipairs(Biomes.Order) do
			local r = Biomes.Regions[id]
			local target = math.min(r.PerSpecies + 2, r.PerSpecies + math.floor(playersNear(id) / 2))
			for _, species in ipairs(r.Species) do
				if countAlive(id, species) < target then makeNpc(species, nil, id) end
			end
		end
		-- Secrets expires (non reserves) : ils repartent
		for i = #npcs, 1, -1 do
			local npc = npcs[i]
			if npc.owner and not npc.reservedBy and (os.clock() > npc.expires or not npc.owner.Parent) then destroyNpc(npc) end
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
			Id = id, Favorite=f.Favorite,Locked=f.Locked,Exposed=table.find(p.Showcase,id)~=nil, SkinId=f.SkinId, FirstName=f.FirstName, Job = f.Job, Title = HumanFactory.title(f), Rarity = f.Rarity, Mutation = f.Mutation,
			Personality = f.Personality, Aptitude = f.Aptitude, Size = f.Size, Mult = HumanFactory.multiplier(f),
			Slot = index[id], CaughtAt = f.CaughtAt, Spec = f.Spec, Secret = f.Secret, Region = f.Region or "Start",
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
	local rods = {}
	for _, id in ipairs(FC.RodOrder) do
		local r = FC.Rods[id]
		table.insert(rods, { Id = id, Owned = p.OwnedRods[id] == true, Equipped = p.EquippedRod == id, Locked = p.Fisher.Level < r.Level })
	end
	local cons = {}
	for _, id in ipairs(FC.ConsumableOrder) do
		table.insert(cons, { Id = id, Count = p.Consumables[id] or 0, Locked = p.Fisher.Level < FC.Consumables[id].Level })
	end
	return {
		phase = "profile", prestige=Prestige.stats(p), display=Prestige.display(p), preferences = p.Preferences or {}, coins = math.floor(p.Coins), rate = City.ratePerSecond(p) * 60, installed = installed, reserve = reserve,
		slots = City.slotCount(p), districts = p.Districts, districtPrice = districtPrice,
		nextDistrict = Catalog.Districts[p.Districts + 1] and Catalog.Districts[p.Districts + 1].Label or nil,
		rod = FC.Rods[p.EquippedRod].Label, rods = rods, consumables = cons, special = s.special,
		fisher = { Level = p.Fisher.Level, XP = p.Fisher.XP, Next = FC.xpToNext(p.Fisher.Level), Max = FC.MaxLevel }, stats = p.Stats, missions = p.Missions,
		decor = #p.Decor, decorMax = #Catalog.DecorSpots, humans = humans, buildings = buildings, dex = p.Dex, baits = baits,
		bait = s.bait, plotX = s.plotPos and s.plotPos.X, plotZ = s.plotPos and s.plotPos.Z, saveMode = s.readOnly and "off" or ProfileStore.Mode,
		captures = p.Captures, civ = Civilization.summary(p),
		plotY = s.plotPos and s.plotPos.Y, explore = Exploration.summary(p), dexStats = p.DexStats, fisherLevel = p.Fisher.Level,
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
	if a.root and a.root.Parent then a.root.Anchored = false end -- le poisson peut de nouveau nager
	if a.bait then a.bait:Destroy() end
	if a.beam then a.beam:Destroy() end
end
local function release(player, s, a, text)
	if a.done then return end
	a.done = true
	a.npc.reservedBy = nil
	a.npc.model:SetAttribute("Action",nil)
	if a.npc.model.Parent then a.npc.humanoid.WalkSpeed = a.npc.walkSpeed or 8 end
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
	local rank=Catalog.find(Catalog.Rarities,npc.traits.Rarity)
	bubble.Color=rank.Accent
	bubble.Transparency=.65
	npc.model:SetAttribute("Action","caught")
	bubble:SetAttribute("Flight",rank.Stars)
	s.inFlight[npc] = bubble
	for _, d in ipairs(npc.model:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true end
	end
	-- P5.3 : la bulle rejoint la ville par l'entree des bulles du terrarium (sas), puis sa place
	local outside, door, inside = Terrarium.gate(s.plotPos)
	local legs = {
		{ npc.root.Position, outside, 30, 25 }, -- grand arc jusqu'au sas
		{ outside, door, 6, 0 },
		{ door, inside, 8, 0 },
		{ inside, target + Vector3.new(0, 4, 5), 8, 3 },
	}
	for _, leg in ipairs(legs) do
		local from, to, n, arc = leg[1], leg[2], leg[3], leg[4]
		for i = 1, n do
			if s.gone or not npc.model.Parent then break end
			local p = from:Lerp(to, i / n) + Vector3.new(0, math.sin(i / n * math.pi) * arc, 0)
			npc.model:PivotTo(CFrame.new(p))
			bubble.Position = p
			task.wait(rank.Duration/52)
		end
	end
	bubble:Destroy()
	s.inFlight[npc] = nil
	if npc.model.Parent then npc.model:Destroy() end
	if s.gone then return end
	refresh(player)
	checkBuildings(player, s)
	sendProfile(player)
end

local function unlockedFn(s)
	return function(bait) return City.baitUnlocked(s.profile, bait) end
end

-- Plusieurs messages a la suite, lisibles l'un apres l'autre
local function msgSeq(player, lines)
	task.spawn(function()
		for i, t in ipairs(lines) do
			if i > 1 then task.wait(2.6) end
			msg(player, t)
		end
	end)
end

local function difficultyLabel(diff)
	local score = diff.Pull / 0.1 + 6 / diff.SurgeEvery + (diff.Need - 1) * 3
	if score < 1.6 then return "facile" elseif score < 3 then return "moyenne" elseif score < 4.5 then return "difficile" end
	return "très difficile"
end

-- result = { grade, zoneRatio, clean, seconds } (nil pour une prise de test)
local function capture(player, s, a, result)
	if a.done then return end
	a.done = true
	local npc = a.npc
	npc.alive, npc.reservedBy = false, nil
	forgetNpc(npc)
	cleanAttempt(a)
	if s.attempt == a then s.attempt = nil end
	s.holding = false
	StateRemote:FireClient(player, { phase = "idle" })
	result = result or { grade = FC.Grades[#FC.Grades], zoneRatio = 0, clean = false, seconds = 0 }
	local p = s.profile
	local regionId = a.region or npc.region or "Start"
	local reward = (Biomes.Regions[regionId] or Biomes.Regions.Start).Reward
	local g = result.grade
	p.Captures += 1
	-- Chance de la canne + bonus de l'appat : attirance calculée au lancer ; ver arc-en-ciel : mutation
	local traits = table.clone(npc.traits)
	local extras = {}
	local baitP = a.baitProfile
	if baitP and baitP.Def.MutationChance and traits.Mutation == "None" and math.random() < baitP.Def.MutationChance then
		traits.Mutation = Rules.rollMutation()
		table.insert(extras, "Le ver arc-en-ciel a provoqué une mutation !")
	end
	npc.traits=traits
	npc.model:SetAttribute("Look",HttpService:JSONEncode(traits))
	local fiche = HumanFactory.makeFiche(traits)
	local mult = HumanFactory.multiplier(fiche)
	local stars = Catalog.find(Catalog.Rarities, fiche.Rarity).Stars
	local key = HumanFactory.dexKey(fiche)
	local discovered=Prestige.record(p,fiche,mult)
	local isNew = discovered or p.Dex[key] == nil
	Prestige.announce(sessions,player,fiche,MsgRemote)
	if stars>=6 then fiche.Locked=true end
	p.Dex[key] = math.max(p.Dex[key] or 0, stars)
	if isNew then addCoins(s, E.DexBonus) end
	local coins = math.max(1, math.floor(E.CaptureCoins * mult * g.Mult * reward.Coins))
	addCoins(s, coins)
	Progression.recordCapture(p, fiche, stars, mult, g.Perfect == true, result.seconds)
	local xp = math.floor(Progression.captureXP(stars, fiche.Mutation, g.Mult, isNew) * reward.XP)
	local exploreLines = Exploration.onCapture(p, regionId, fiche, mult, g.Perfect == true)
	local lines = {}
	local levelLines = Progression.addXP(p, xp)
	local missionLines = Progression.onCapture(p, { Job = fiche.Job, Bait = a.baitId, Perfect = g.Perfect == true, Mutation = fiche.Mutation, Stars = stars }, unlockedFn(s))
	local head = ("Capture %s ! %s · +%d coquillages · +%d XP%s"):format(g.Label, HumanFactory.title(fiche), coins, xp,
		isNew and (" · Nouveau profil HumanDex +" .. E.DexBonus) or "")
	local count = 0
	for _ in pairs(p.Humans) do count += 1 end
	local captureDestination, captureBonus = "Réserve", 0
	if count >= E.MaxHumans then
		local bonus = math.floor(E.CaptureCoins * mult * 3)
		addCoins(s, bonus)
		captureDestination, captureBonus = "Échangé • réserve pleine", bonus
		npc.model:Destroy()
		table.insert(lines, head .. (" · ville et réserve pleines : échangé contre %d coquillages."):format(bonus))
	else
		p.Humans[fiche.Id] = fiche
		local slot = s.plotPos and City.freeSlot(p)
		if slot then
			captureDestination = "Direction ta ville"
			p.Slots[tostring(slot)] = fiche.Id -- reservee avant l'animation : pas de double attribution
			table.insert(lines, head .. " · direction ta ville !")
			task.spawn(flyToCity, player, s, npc, fiche.Id, slot)
		else
			npc.model:Destroy()
			table.insert(lines, head .. (s.plotPos and " · Ville pleine : garde en réserve." or " · Pas de ville libre : garde en réserve."))
		end
	end
	local rarity = Catalog.find(Catalog.Rarities, fiche.Rarity)
	local mutation = Catalog.find(Catalog.Mutations, fiche.Mutation)
	StateRemote:FireClient(player, {
		phase = "captureCard", fiche=fiche, mult=mult, production=E.BasePerMinute*Civilization.efficiency(p,fiche),
		aptitude=Catalog.find(Catalog.Aptitudes,fiche.Aptitude).Label, jobId = fiche.Job, job = Config.Jobs[fiche.Job].Label,
		rarity = rarity.Label, rarityColor = rarity.Color,
		mutation = mutation and mutation.Label or "Normale", grade = g.Label, isNew = isNew,
		coins = coins + (isNew and E.DexBonus or 0) + captureBonus, xp = xp, destination = captureDestination,
	})
	for _, t in ipairs(extras) do table.insert(lines, t) end
	for _, t in ipairs(missionLines) do table.insert(lines, t) end
	for _, t in ipairs(levelLines) do table.insert(lines, t) end
	for _, t in ipairs(exploreLines) do table.insert(lines, t) end
	msgSeq(player, lines)
	sendProfile(player)
end

local function runAttempt(player, s, a)
	local npc = a.npc
	local diff = a.diff
	local function lost()
		return not npc.alive or not npc.model.Parent or not player.Parent
	end
	-- Approche : un mefiant se lasse plus vite
	local patience = (npc.traits.Personality == "Wary" and 9 or 14) * (diff.Patience or 1)
	local t0 = os.clock()
	while not a.done do
		if lost() then return release(player, s, a) end
		local d = ((npc.root.Position - a.bait.Position) * Vector3.new(1, 0, 1)).Magnitude
		if d < 4 then break end
		if os.clock() - t0 > patience then
			return release(player, s, a, "Il a perdu l'intérêt" .. (npc.traits.Personality == "Wary" and " (méfiant)" or "") .. ". Réessaie, l'appât est gratuit !")
		end
		local goal = a.bait.Position
		if Biomes.Regions[npc.region].Island and npc.root.Position.X > Biomes.Regions[npc.region].Walk.MaxX + 1 then
			if a.path == nil then a.path, a.wi = computePath(npc, goal) or false, 1 end
			if a.path and a.wi <= #a.path then
				local wp = a.path[a.wi]
				if ((npc.root.Position - wp.Position) * Vector3.new(1, 0, 1)).Magnitude < 2.5 then a.wi += 1 end
				if wp.Action == Enum.PathWaypointAction.Jump then npc.humanoid.Jump = true end
				goal = wp.Position
			end
		end
		npc.humanoid:MoveTo(goal)
		task.wait(0.25)
	end
	if a.done then return end
	npc.humanoid.WalkSpeed = 0
	-- Examen : les curieux mordent aussitot, les mefiants hesitent et peuvent refuser
	if diff.Bite > 0 then
		a.phase = "examine"
		npc.model:SetAttribute("Action","examine")
		StateRemote:FireClient(player, { phase = "examine", time = diff.Bite })
		msg(player, HumanFactory.title(npc.traits) .. " examine l'appât...")
		local t = os.clock()
		while not a.done and os.clock() - t < diff.Bite do
			if lost() then return release(player, s, a) end
			task.wait(0.1)
		end
		if a.done then return end
		if math.random() < diff.Refuse then
			s.profile.Stats.Refusals += 1
			return release(player, s, a, "Il refuse l'appât. Essaie un appât qu'il aime ou l'appât apaisant (aucun coût).")
		end
	end
	-- L'appat special n'est consomme qu'a la morsure
	if a.special then
		local n = s.profile.Consumables[a.special] or 0
		if n <= 0 then return release(player, s, a, "Plus d'appât spécial en stock.") end
		s.profile.Consumables[a.special] = n - 1
		if n - 1 <= 0 and s.special == a.special then s.special = nil end
		sendProfile(player)
	end
	a.phase = "hooked"
	if a.root then npc.model:SetAttribute("Target",a.root.Position) end
	npc.model:SetAttribute("Action","fight")
	msg(player, "Il a mordu ! Maintiens TIRER, reste dans la zone verte. Au signal ATTENTION, relâche : il va accélérer.")
	local assisted = s.profile.Captures == 0
	local rod = diff.Rod
	local zMin, zMax = rod.ZoneMin, rod.ZoneMax
	local center = (zMin + zMax) / 2
	local gain = (assisted and 0.2 or 0.12) * rod.SpeedMult
	local need = assisted and 1 or diff.Need
	local tension, progress, over, slack, acc = 0.3, 0, 0, 0, 0
	local inZone, total, clean = 0, 0, true
	local rng = Random.new()
	local hookedAt = os.clock()
	local last = hookedAt
	local nextSurge = assisted and math.huge or hookedAt + 2 + diff.SurgeEvery * rng:NextNumber(0.6, 1.4)
	local stage, stageEnd = "normal", 0
	local resist, resistIndex = diff.ResistSteps or { 0.35, 0.7 }, 1
	while not a.done do
		local now = os.clock()
		local dt = now - last
		last = now
		if lost() then return release(player, s, a) end
		if now - hookedAt > Config.HookTimeout then
			s.profile.Stats.Escapes += 1
			return release(player, s, a, "Trop long : il s'est décroché. Relance l'appât quand tu veux.")
		end
		-- Phases : resistance (traction forte, il faut viser le centre) puis fatigue (fenetre de recompense)
		if stage == "normal" and not assisted and resist[resistIndex] and progress / need >= resist[resistIndex] then
			stage, stageEnd = "resist", now + (diff.ResistTime or 3)
			resistIndex += 1
		elseif stage == "resist" and now >= stageEnd then
			stage, stageEnd = "tired", now + 2.5
		elseif stage == "tired" and now >= stageEnd then
			stage = "normal"
		end
		-- Accelerations : annoncees (ATTENTION) puis subies ; jamais pendant la fatigue
		if stage == "tired" and nextSurge - now < diff.SurgeWarn then nextSurge = now + diff.SurgeWarn + 0.5 end
		local surging = now >= nextSurge and now < nextSurge + diff.SurgeLength
		local warning = now >= nextSurge - diff.SurgeWarn and now < nextSurge
		if now >= nextSurge + diff.SurgeLength then nextSurge = now + diff.SurgeEvery * rng:NextNumber(0.6, 1.4) end
		local pull = math.min(Rules.MaxPull, diff.Pull * (stage == "resist" and 1.8 or stage == "tired" and 0.3 or 1)) * (assisted and 0.5 or 1)
		local motion=surging and "surge" or "fight"
		if motion~=a.motion then a.motion=motion npc.model:SetAttribute("Action",motion) end
		local surge = surging and math.max(0, math.min(diff.SurgeForce, Rules.MaxPullSurge - pull)) or 0
		tension += ((s.holding and Rules.Reel or -Rules.Relax) + pull + surge) * dt
		tension = math.clamp(tension, 0, 1)
		local inZ = tension >= zMin and tension <= zMax
		local g = gain * (stage == "tired" and 1.6 or 1)
		if stage == "resist" and math.abs(tension - center) > 0.06 then g *= 0.4 end
		if inZ then
			progress += g * dt
			inZone += dt
		else
			progress = math.max(0, progress - 0.03 * dt)
		end
		total += dt
		if tension > 0.9 or tension < 0.1 then clean = false end
		over = tension > 0.9 and over + dt or math.max(0, over - dt)
		slack = tension < 0.1 and slack + dt or math.max(0, slack - dt)
		if not assisted then
			if over > rod.BreakTime then
				s.profile.Stats.Breaks += 1
				return release(player, s, a, "La ligne a cassé ! Relâche avant la zone rouge (une canne plus résistante aide).")
			end
			if slack > rod.SlackTime then
				s.profile.Stats.Escapes += 1
				return release(player, s, a, "Il s'est échappé : ligne trop lâche. Maintiens TIRER.")
			end
		end
		acc += dt
		if acc >= 0.1 then
			acc = 0
			StateRemote:FireClient(player, {
				phase = "tension", tension = tension, progress = progress / need, warn = tension > 0.85, left = Config.HookTimeout - (now - hookedAt),
				zoneMin = zMin, zoneMax = zMax, stage = stage, surge = surging, surgeWarn = warning, zone = total > 0 and inZone / total or 1, clean = clean,
			})
		end
		if progress >= need then
			local ratio = total > 0 and inZone / total or 1
			return capture(player, s, a, { grade = Rules.grade(ratio, clean), zoneRatio = ratio, clean = clean, seconds = now - hookedAt })
		end
		RunService.Heartbeat:Wait()
	end
end

AbandonRemote.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if s and s.attempt then release(player, s, s.attempt, "Ligne ramenée. Tu peux relancer quand tu veux.") end
end)
-- Choix d'un appat de base : un appat verrouille n'est jamais retenu. Choisir un appat de base retire l'appat special.
BaitRemote.OnServerEvent:Connect(function(player, name)
	local s = sessions[player]
	if not s or not s.profile or typeof(name) ~= "string" or not Config.Baits[name] then return end
	if not City.baitUnlocked(s.profile, name) then
		local unlock = Config.Baits[name].Unlock
		local def = Catalog.building(unlock)
		msg(player, Config.Baits[name].Label .. " verrouillé : ouvre d'abord le " .. (def and def.Label or unlock) .. ".")
	else
		s.bait = name
		s.special = nil
	end
	sendProfile(player)
end)
HoldRemote.OnServerEvent:Connect(function(player, held)
	local s = sessions[player]
	if s then s.holding = held == true end
end)
-- Indice d'appat pour un humain proche (metier de base, specialisation ou secret)
local function preferredHint(traits)
	if traits.Secret then
		return Biomes.Secrets[traits.Secret].Label .. " à proximité : il lui faut un appât bien précis (voir HumanDex)."
	end
	local name, baitId = Config.Jobs[traits.Job].Label, Config.Jobs[traits.Job].Bait
	if traits.Spec then
		local spec = Biomes.Specs[traits.Spec]
		name = spec.Label
		for id, v in pairs(spec.Baits) do
			if v >= 1 then baitId = id end
		end
	end
	return name .. " à proximité : il préfère " .. Config.Baits[baitId].Label .. "."
end
CastRemote.OnServerEvent:Connect(function(player, pos)
	local s = sessions[player]
	if not s or not s.profile or typeof(pos) ~= "Vector3" or pos ~= pos then return end
	local now = os.clock()
	if now - s.lastCast < 0.25 then return end
	s.lastCast = now
	local cur = s.attempt
	if cur then
		-- deplacement de l'appat pendant l'approche, dans la bande habitee de la meme region
		if cur.phase == "approach" then cur.bait.Position = Biomes.clampToWalk(cur.region, pos) + Vector3.new(0, 0.8, 0) cur.npc.model:SetAttribute("Target",cur.bait.Position) else msg(player, "Ligne en cours : concentre-toi sur la tension.") end
		return
	end
	-- P5 : il faut etre a la surface, a un point de peche (bouee), dans une region ou la peche est ouverte
	local fishRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local regionId = fishRoot and Biomes.spotAt(fishRoot.Position)
	if not regionId then
		return msg(player, "Remonte à la surface près d'une bouée orange (point de pêche) pour lancer ta ligne.")
	end
	local canFish, why = Exploration.canFish(s.profile, regionId)
	if not canFish then return msg(player, why) end
	local target = Biomes.clampToWalk(regionId, pos) + Vector3.new(0, 0.8, 0)
	if ((target - fishRoot.Position) * Vector3.new(1, 0, 1)).Magnitude > Biomes.CastRange then
		return msg(player, "Trop loin : vise un humain plus proche de ton point de pêche.")
	end
	local p = s.profile
	-- Revalide l'appat au lancer (verrou, stock, niveau)
	if not City.baitUnlocked(p, s.bait) then s.bait = "Pizza" end
	local special = s.special
	if special and ((p.Consumables[special] or 0) <= 0 or p.Fisher.Level < FC.Consumables[special].Level) then
		special, s.special = nil, nil
	end
	local baitP = Rules.baitProfile(s.bait, special, Progression.unlockedJobs(unlockedFn(s)))
	local bonus = City.noticeBonus(p) + Civilization.noticeBonus(p)
	-- Chance affects attraction among already rolled humans, never their displayed rarity.
	local luck=Rules.rodEffects(p.EquippedRod).UpgradeChance+ (baitP.RarityBonus or 0)+Civilization.luck(p)
	local best, bestD, nearOther
	for _, npc in ipairs(npcs) do
		if npc.alive and not npc.reservedBy and npc.region == regionId and (not npc.owner or npc.owner == player) then
			local d = ((npc.root.Position - target) * Vector3.new(1, 0, 1)).Magnitude
			local range = Rules.noticeRange(npc.traits, baitP, bonus)
			local weight=Rolls.boost(Catalog.find(Catalog.Rarities,npc.traits.Rarity).Stars,luck)
			d/=weight
			if range > 0 and d <= range then
				if not bestD or d < bestD then best, bestD = npc, d end
			elseif d <= Config.NoticeRange then
				nearOther = nearOther or npc
			end
		end
	end
	if not best then
		local hint = ""
		if nearOther then hint = " " .. preferredHint(nearOther.traits) end
		return msg(player, "Personne n'est attiré par cet appât ici." .. hint)
	end
	best.reservedBy = player
	best.model:SetAttribute("Action","notice")
	best.model:SetAttribute("Target",target)
	local speeds={Curious=1.14,Wary=.89,Strong=1.04,Calm=.96}
	best.humanoid.WalkSpeed=best.walkSpeed*(speeds[best.traits.Personality] or 1)
	local color = special and Color3.fromRGB(255, 230, 90) or Config.Baits[s.bait].Color
	local bait = block("Bait", Vector3.new(1.6, 1.6, 1.6), target, color, 0, false, world, Enum.PartType.Ball)
	bait:SetAttribute("Owner", player.UserId)
	local contact=Instance.new("ObjectValue")
	contact.Name="AnglerTarget"
	contact.Value=best.model
	contact.Parent=bait
	local a = { id = HttpService:GenerateGUID(false), npc = best, bait = bait, phase = "approach", done = false }
	a.baitProfile, a.special, a.baitId = baitP, special, special or s.bait
	a.region = regionId
	a.diff = Rules.difficulty(best.traits, p.EquippedRod, baitP, regionId)
	-- P4 : technologie Ligne tressee
	local line = Civilization.lineTime(p)
	a.diff.Rod.BreakTime += line
	a.diff.Rod.SlackTime += line
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local rodTip = player.Character and player.Character:FindFirstChild("RodLine", true) -- P5.4 : la ligne part du scion
	local anchor = (rodTip and rodTip:IsA("Attachment") and rodTip) or (root and root:FindFirstChild("LineAnchor"))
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
	-- Le poisson reste immobile a la surface pendant la prise
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = true
		a.root = root
	end
	StateRemote:FireClient(player, { phase = "approach", targetRoot=best.root })
	local pers = Catalog.find(Catalog.Personalities, best.traits.Personality)
	msg(player, ("Appât lancé vers %s (%s : %s) · difficulté %s. Tu peux le déplacer en touchant ailleurs."):format(
		HumanFactory.title(best.traits), pers.Label, pers.Hint, difficultyLabel(a.diff)))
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
function handlers.collect(player,s,arg)
	if type(arg)~="table" then return end
	local p=s.profile
	local id=arg.id
	local f=type(id)=="string" and p.Humans[id]
	if arg.mode=="public" then
		p.Public=not p.Public
		if not p.Public then
			for other in pairs(sessions) do StateRemote:FireClient(other,{phase="private",uid=player.UserId}) end
		end
	elseif arg.mode=="announce" then p.Announce=not p.Announce
	elseif not f then return
	elseif arg.mode=="lock" then f.Locked=not f.Locked
	elseif arg.mode=="favorite" then
		f.Favorite=not f.Favorite
		local i=table.find(p.Showcase,id)
		if not f.Favorite and i then table.remove(p.Showcase,i) end
	elseif arg.mode=="display" then
		local i=table.find(p.Showcase,id)
		if i then table.remove(p.Showcase,i)
		elseif #p.Showcase>=3 then return msg(player,"Vitrine pleine • retire d’abord un favori")
		else f.Favorite=true table.insert(p.Showcase,id) end
	else return end
	refresh(player)
end
function handlers.album(player,s,uid)
	local target=player
	if uid~=nil then
		if type(uid)~="number" or uid~=uid or math.abs(uid)>1e13 then return end
		target=Players:GetPlayerByUserId(uid)
	end
	local other=target and sessions[target]
	local p=other and other.profile
	if not p or (target~=player and not p.Public) then return msg(player,"Collection privée ou indisponible.") end
	StateRemote:FireClient(player,{phase="album",uid=target.UserId,name=target.DisplayName,entries=p.Collection,
		stats=Prestige.stats(p),board=Prestige.ranking(sessions,player)})
end
function handlers.release(player, s, id)
	local p = s.profile
	if type(id) ~= "string" or not p.Humans[id] then return end
	if City.installedIndex(p)[id] then return msg(player, "Retire-le d'abord de la ville.") end
	local f = p.Humans[id]
	if f.Locked or f.Favorite then return msg(player,"Protégé : retire le favori et le verrou avant de relâcher.") end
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
-- Cannes : achat (niveau requis, une seule fois), puis equipement d'une canne possedee
function handlers.buyRod(player, s, id)
	local p = s.profile
	local def = type(id) == "string" and FC.Rods[id]
	if not def then return end
	if p.OwnedRods[id] then return msg(player, "Tu possèdes déjà cette canne.") end
	if p.Fisher.Level < def.Level then return msg(player, ("%s : niveau de pêcheur %d requis."):format(def.Label, def.Level)) end
	if s.attempt then return msg(player, "Termine d'abord ta prise en cours.") end
	if not spend(player, s, def.Price) then return end
	p.OwnedRods[id] = true
	p.EquippedRod = id
	msg(player, def.Label .. " achetée et équipée.")
	sendProfile(player)
end
function handlers.equipRod(player, s, id)
	local p = s.profile
	if type(id) ~= "string" or not p.OwnedRods[id] or not FC.Rods[id] then return end
	if s.attempt then return msg(player, "Termine d'abord ta prise en cours.") end
	p.EquippedRod = id
	msg(player, FC.Rods[id].Label .. " équipée.")
	sendProfile(player)
end
-- Consommables : achat par lot de 1, equipement (prioritaire sur l'appat de base tant qu'il en reste)
function handlers.buyConsumable(player, s, id)
	local p = s.profile
	local def = type(id) == "string" and FC.Consumables[id]
	if not def then return end
	if p.Fisher.Level < def.Level then return msg(player, ("%s : niveau de pêcheur %d requis."):format(def.Label, def.Level)) end
	if not spend(player, s, def.Price) then return end
	p.Consumables[id] = (p.Consumables[id] or 0) + 1
	msg(player, ("%s +1 (stock %d)."):format(def.Label, p.Consumables[id]))
	sendProfile(player)
end
function handlers.equipSpecial(player, s, id)
	local p = s.profile
	if id == nil or id == false then
		s.special = nil
		return sendProfile(player)
	end
	local def = type(id) == "string" and FC.Consumables[id]
	if not def then return end
	if p.Fisher.Level < def.Level then return msg(player, def.Label .. " verrouillé (niveau " .. def.Level .. ").") end
	if (p.Consumables[id] or 0) <= 0 then return msg(player, "Aucun " .. def.Label .. " en stock.") end
	s.special = id
	msg(player, def.Label .. " prêt : " .. def.Hint .. ". Consommé seulement à la morsure.")
	sendProfile(player)
end
function handlers.rerollMission(player, s, id)
	local p = s.profile
	if type(id) ~= "number" then return end
	local found = false
	for _, m in ipairs(p.Missions) do
		if m.Id == id then found = true end
	end
	if not found then return end
	if not spend(player, s, FC.MissionRerollPrice) then return end
	Progression.reroll(p, id, unlockedFn(s))
	msg(player, "Mission remplacée.")
	sendProfile(player)
end
-- Deplacement rapide (en plus de la nage libre) : vers sa parcelle, la plage de depart, ou une region
-- deja decouverte physiquement ET debloquee pour la peche. Interdit pendant une tentative de peche.
function handlers.travel(player, s, where)
	if s.attempt then return msg(player, "Termine d'abord ta prise en cours.") end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or root.Anchored then return end
	if where == "city" then
		if not s.plotPos then return msg(player, "Pas de parcelle libre sur ce serveur.") end
		task.spawn(function() pcall(function() player:RequestStreamAroundAsync(s.plotPos,3) end) end)
		char:PivotTo(CFrame.lookAt(spawnPoint(s), s.plotPos + Vector3.new(0, 4, 0)))
		StateRemote:FireClient(player, { phase = "face", target = s.plotPos + Vector3.new(0, 4, 0) })
		return msg(player, "Ta ville est dans le terrarium devant toi. Bouton OBSERVER pour la voir de près.")
	end
	if where == "fishing" then where = "Start" end
	local region = type(where) == "string" and Biomes.Regions[where]
	if not region then return end
	local ok, why = Exploration.canTravel(s.profile, where)
	if not ok then return msg(player, why) end
	local sp = region.Spots[2]
	local spot = Vector3.new(sp.X + (player.UserId % 5 - 2) * 4, O.Surface - 1, sp.Z)
	local look = Biomes.walkCenter(where)
	task.spawn(function() pcall(function() player:RequestStreamAroundAsync(spot,3) end) end)
	char:PivotTo(CFrame.lookAt(spot, Vector3.new(look.X, spot.Y, look.Z)))
	StateRemote:FireClient(player, { phase = "face", target = look })
	msg(player, region.Label .. " : choisis un appât puis touche un humain sur la plage.")
end
-- Sprint de nage : le client demande, le serveur applique selon l'endurance
SprintRemote.OnServerEvent:Connect(function(player, on)
	local s = sessions[player]
	if s then s.sprinting = on == true end
end)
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
-- ===== Civilisation (P4) : toutes les actions sont validees ici =====
local function civDone(player, s, ok, text)
	if text then msg(player, text) end
	if ok then refresh(player) else sendProfile(player) end
end
local function civSettle(s)
	Civilization.settle(s.profile, os.time(), true)
end
function handlers.civBuild(player, s, bid)
	if type(bid) ~= "string" or not CC.Buildings[bid] then return end
	civSettle(s)
	civDone(player, s, Civilization.build(s.profile, bid))
end
function handlers.civResearch(player, s, tid)
	if type(tid) ~= "string" or not CC.Techs[tid] then return end
	civSettle(s)
	civDone(player, s, Civilization.research(s.profile, tid))
end
function handlers.civAdvance(player, s)
	civSettle(s)
	civDone(player, s, Civilization.advance(s.profile))
end
function handlers.civCraft(player, s, rid)
	if type(rid) ~= "string" or not CC.Recipes[rid] then return end
	civSettle(s)
	civDone(player, s, Civilization.craft(s.profile, rid, s.profile.Fisher.Level, os.time()))
end
function handlers.civCollect(player, s)
	local got = Civilization.collect(s.profile, os.time())
	civDone(player, s, #got > 0, #got > 0 and ("Appâts récupérés : " .. table.concat(got, ", ") .. ".") or "Aucune fabrication terminée.")
end
function handlers.civRepair(player, s)
	civSettle(s)
	civDone(player, s, Civilization.repair(s.profile, os.time()))
end
-- Whitelisted settings, separate from the gameplay action limiter.
local prefRemote=newRemote("Preferences")
prefRemote.OnServerEvent:Connect(function(player,prefs)
	local s=sessions[player]
	if not s or s.gone or not s.profile or type(prefs)~="table" then return end
	local now=os.clock()
	if now-(s.lastPref or -1)<.12 then return end
	s.lastPref=now
	local clean={}
	for _,k in ipairs({"reduced","particles","motion","bubbles","shadows","lights","camera","markers"}) do
		if type(prefs[k])=="boolean" then clean[k]=prefs[k] end
	end
	for _,k in ipairs({"quality","fx","sound","music"}) do
		local x=prefs[k]
		if type(x)=="number" and x==x then clean[k]=(k=="quality" or k=="fx") and math.clamp(math.round(x),1,k=="fx" and 4 or 5) or math.clamp(x,0,1) end
	end
	s.profile.Preferences=clean
end)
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
	-- Modele riggé PoissonBloc (ReplicatedStorage.FishAHuman.Assets.PoissonBloc) ; repli sur le poisson provisoire s'il manque
	local fish = FishModel.attach(root, char)
	if not fish then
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
	end
	local st = Biomes.swimStats(sessions[player] and sessions[player].profile and sessions[player].profile.Explore and sessions[player].profile.Explore.Swim or 0)
	humanoid.WalkSpeed = st.Speed
	-- Apparition pres de son terrarium (ou de la zone de peche si aucune parcelle n'est libre)
	char:PivotTo(CFrame.new(spawnPoint(sessions[player]) + Vector3.new(((player.UserId % 7) - 3) * 4, 0, 0)))
end

-- ===== Arrivee, sauvegarde, depart =====
local function save(player, s, releaseLock)
	if not s.profile or s.readOnly then return false end
	s.profile.LastSeen = os.time()
	s.profile.LastRate = City.ratePerSecond(s.profile)
	Civilization.settle(s.profile, os.time(), true) -- LastTick a jour : pas de double production au retour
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
	for _,f in pairs(profile.Humans) do HumanFactory.identify(f) end
	Civilization.ensure(profile)
	Exploration.ensure(profile)
	s.stamina = Biomes.swimStats(profile.Explore.Swim).Stamina
	-- Revenus hors ligne, une seule fois par chargement (LastSeen est avance aussitot)
	if status == "loaded" then
		local away = math.clamp(os.time() - (profile.LastSeen or os.time()), 0, E.OfflineMaxSeconds)
		local gain = math.floor((profile.LastRate or 0) * away)
		profile.LastSeen = os.time()
		if gain > 0 then
			addCoins(s, gain)
			task.delay(3, msg, player, ("Pendant ton absence (%d min), ta ville a gagné %d coquillages."):format(math.floor(away / 60), gain))
		end
		-- P4 : production de la civilisation pendant l'absence (plafond 8 h, sans evenement, une seule fois : LastTick avance)
		local gains, dt = Civilization.settle(profile, os.time(), false)
		local parts = {}
		for _, r in ipairs(CC.ResourceOrder) do
			if (gains[r] or 0) >= 1 then table.insert(parts, math.floor(gains[r]) .. " " .. CC.Resources[r].Label:lower()) end
		end
		if #parts > 0 then task.delay(5.6, msg, player, ("Tes habitants ont produit en %d min : %s."):format(math.floor(dt / 60), table.concat(parts, ", "))) end
	else
		profile.Civ.LastTick = os.time()
	end
	claimPlot(s)
	Progression.fillMissions(profile, function(bait) return City.baitUnlocked(profile, bait) end)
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
		if s.plotIndex then
			claimedPlots[s.plotIndex] = nil
		end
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
	local sinceSave, sinceCiv = 0, 0
	while true do
		task.wait(E.TickSeconds)
		sinceSave += E.TickSeconds
		sinceCiv += E.TickSeconds
		if sinceCiv >= CC.TickSeconds then
			sinceCiv = 0
			for player, s in pairs(sessions) do
				if s.profile and not s.gone then
					local now = os.time()
					Civilization.settle(s.profile, now, true)
					local ev = Civilization.maybeEvent(s.profile, now)
					if ev and player.Parent then msg(player, ev) end
					if player.Parent then StateRemote:FireClient(player, {phase="settle", civ=Civilization.summary(s.profile)}) end
				end
			end
		end
		for player, s in pairs(sessions) do
			if s.profile and not s.gone then
				local rate = City.ratePerSecond(s.profile)
				addCoins(s, rate * E.TickSeconds)
				s.profile.PlaySeconds += E.TickSeconds
				local balance = math.floor(s.profile.Coins)
				if player.Parent and (s.lastCoins ~= balance or s.lastRate ~= rate) then
					s.lastCoins, s.lastRate = balance, rate
					StateRemote:FireClient(player, { phase = "coins", coins = math.floor(s.profile.Coins), rate = rate * 60 }) end
			end
		end
		if sinceSave >= E.AutosaveSeconds then
			sinceSave = 0
			for player, s in pairs(sessions) do task.spawn(save, player, s, false) end
		end
	end
end)

-- ===== P5 : exploration (decouvertes, distance, secrets) et sprint, cote serveur =====
local function sendExplore(player, s, lines, regionId)
	if regionId then StateRemote:FireClient(player, { phase = "region", id = regionId }) end
	if lines and #lines > 0 then msgSeq(player, lines) end
	sendProfile(player)
end
-- Apparition d'un secret pour un joueur qui remplit la condition, a son point de peche precis
local function trySecrets(player, s, root)
	local regionId, spotIndex = Biomes.spotAt(root.Position)
	if not regionId then return end
	for _, id in ipairs(Biomes.SecretOrder) do
		local def = Biomes.Secrets[id]
		local cd = s.secretCooldown and s.secretCooldown[id]
		if def.Region == regionId and def.Spot == spotIndex and (not cd or os.clock() > cd) then
			if Exploration.canFish(s.profile, regionId) and Exploration.secretReady(s.profile, id) then
				local active = false
				for _, npc in ipairs(npcs) do
					if npc.alive and npc.owner == player then active = true end
				end
				if not active then
					s.secretCooldown = s.secretCooldown or {}
					s.secretCooldown[id] = os.clock() + Biomes.SecretSeconds + Biomes.SecretCooldown
					local sp = Biomes.Regions[regionId].Spots[spotIndex]
					local npc = makeNpc(id, HumanFactory.rollTraits(id, regionId), regionId, Biomes.clampToWalk(regionId, Vector3.new(sp.X, 0, sp.Z)))
					npc.owner, npc.expires = player, os.clock() + Biomes.SecretSeconds
					msgSeq(player, { "Quelque chose bouge sur le rivage... " .. def.Label .. " est apparu, pour toi seul !", "Indice : " .. def.Hints[3] })
					return
				end
			end
		end
	end
end
task.spawn(function()
	local acc = 0
	while true do
		local dt = task.wait(0.1)
		acc += dt
		local slow = acc >= 0.5
		if slow then acc = 0 end
		for player, s in pairs(sessions) do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if s.profile and not s.gone and root and hum then
				-- Sprint et endurance
				local st = Biomes.swimStats(s.profile.Explore.Swim)
				s.stamina = s.stamina or st.Stamina
				local moving = hum.MoveDirection.Magnitude > 0.1
				local sprint = s.sprinting and moving and s.stamina > 0 and not s.attempt
				if sprint then
					s.stamina = math.max(0, s.stamina - Biomes.Swim.Drain * dt)
					s.lastSprint = os.clock()
				elseif os.clock() - (s.lastSprint or 0) > Biomes.Swim.RegenDelay then
					s.stamina = math.min(st.Stamina, s.stamina + Biomes.Swim.Regen * dt)
				end
				-- ecritures seulement si la valeur change (moins de replication)
				local speed = sprint and st.SprintSpeed or st.Speed
				if hum.WalkSpeed ~= speed then hum.WalkSpeed = speed end
				local stam = math.floor(s.stamina)
				if player:GetAttribute("Stamina") ~= stam then player:SetAttribute("Stamina", stam) end
				if player:GetAttribute("StaminaMax") ~= st.Stamina then player:SetAttribute("StaminaMax", st.Stamina) end
				if slow then
					-- Decouverte physique des regions (une seule fois)
					for _, id in ipairs(Biomes.Order) do
						if not s.profile.Explore.Discovered[id] and Biomes.distanceToRegion(id, root.Position) < Biomes.DiscoverMargin then
							sendExplore(player, s, Exploration.discover(s.profile, id), id)
						end
					end
					-- Distance nagee (les voyages rapides ne comptent pas) et profondeur
					if s.lastPos then
						local d = (root.Position - s.lastPos).Magnitude
						if d < 60 then s.swimAcc = (s.swimAcc or 0) + d end
					end
					s.lastPos = root.Position
					if (s.swimAcc or 0) >= 100 or root.Position.Y <= O.Floor + 12 then
						local lines = Exploration.onSwim(s.profile, s.swimAcc or 0, root.Position.Y)
						s.swimAcc = 0
						if #lines > 0 then sendExplore(player, s, lines) end
					end
					if not s.attempt then trySecrets(player, s, root) end
				end
			end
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
			if type(a2)=="table" then
				assert(Catalog.find(Catalog.Rarities,a2.Rarity) and Catalog.find(Catalog.Mutations,a2.Mutation))
				traits.Rarity,traits.Mutation=a2.Rarity,a2.Mutation
			elseif a2 then traits.Mutation=a2 end
			local npc = NpcFactory.build(traits)
			npc.model.Parent = world
			npc.model:PivotTo(CFrame.new(randomBeachPoint() + Vector3.new(0, 4, 0)))
			npc.region = traits.Region
			capture(player, s, { npc = npc, done = false, region = traits.Region })
			return "ok"
		elseif cmd == "reload" then -- sauvegarde, quitte et revient (a1 = secondes d'absence simulees)
			local old = endSession(player)
			if old and a1 and old.profile then
				old.profile.LastSeen = os.time() - tonumber(a1)
				old.profile.Civ.LastTick = os.time() - tonumber(a1)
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
		elseif cmd == "spawn" then -- PNJ aux traits imposes sur la plage : a1 = metier, a2 = table de traits
			local traits = HumanFactory.rollTraits(a1 or "Farmer")
			for k, v in pairs(a2 or {}) do traits[k] = v end
			for _, npc in ipairs(npcs) do
				if npc.alive and not npc.reservedBy and npc.species == Biomes.speciesOf(traits) then destroyNpc(npc) break end
			end
			makeNpc(Biomes.speciesOf(traits), traits, traits.Region)
			return HumanFactory.title(traits) .. " " .. traits.Personality .. " " .. traits.Size
		elseif cmd == "xp" then
			local lines = Progression.addXP(s.profile, tonumber(a1) or 0)
			sendProfile(player)
			return table.concat(lines, " | ")
		elseif cmd == "give" then
			s.profile.Consumables[a1] = (s.profile.Consumables[a1] or 0) + (tonumber(a2) or 1)
			sendProfile(player)
			return s.profile.Consumables[a1]
		elseif cmd == "legacy" then -- ecrit un profil au format P2 (v1) puis recharge : test de migration
			local old = endSession(player)
			ProfileStore.writeRaw(player.UserId, a1)
			startSession(player)
			return "migre"
		elseif cmd == "res" then -- ressources : a1 = table { Food = n, ... }
			for k, v in pairs(a1 or {}) do s.profile.Civ.Res[k] = v end
			sendProfile(player)
			return HttpService:JSONEncode(s.profile.Civ.Res)
		elseif cmd == "event" then -- evenement impose : a1 = Id
			return Civilization.maybeEvent(s.profile, os.time(), nil, a1)
		elseif cmd == "civ" then
			return HttpService:JSONEncode(Civilization.summary(s.profile))
		elseif cmd == "age" then -- saute les conditions (tests)
			s.profile.Civ.Age = tonumber(a1) or 1
			refresh(player)
			return s.profile.Civ.Age
		elseif cmd == "work" then -- ajoute a1 secondes de travail a chaque habitant installe
			for id in pairs(City.installedIndex(s.profile)) do
				local f = s.profile.Humans[id]
				f.WorkSeconds = (f.WorkSeconds or 0) + (tonumber(a1) or 0)
			end
			sendProfile(player)
			return "ok"
		elseif cmd == "level" then -- niveau de pecheur impose
			s.profile.Fisher.Level, s.profile.Fisher.XP = tonumber(a1) or 1, 0
			sendProfile(player)
			return s.profile.Fisher.Level
		elseif cmd == "explore" then
			return HttpService:JSONEncode(Exploration.summary(s.profile))
		elseif cmd == "tp" then -- a1 = region : place le poisson a un point de peche (sans conditions)
			local sp = Biomes.Regions[a1].Spots[tonumber(a2) or 2]
			player.Character:PivotTo(CFrame.new(sp.X, O.Surface - 1, sp.Z))
			return "ok"
		elseif cmd == "npcs" then
			local count = {}
			for _, npc in ipairs(npcs) do count[npc.region] = (count[npc.region] or 0) + 1 end
			return HttpService:JSONEncode(count)
		elseif cmd == "profile" then
			return HttpService:JSONEncode(s.profile)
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
