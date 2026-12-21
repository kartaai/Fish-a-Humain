-- Fish a Human! · client de peche : camera Roblox, orientation vers les humains, visee et lancer sur les regions,
-- traction au clavier (Espace) et abandon (X). L'interface (boutons TIRER, Abandonner, jauges) vit dans UI/UIManager.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Biomes = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Biomes"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local CastRemote, HoldRemote = remotes:WaitForChild("Cast"), remotes:WaitForChild("Hold")
local StateRemote, AbandonRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Abandon")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local regionsFolder = workspace:WaitForChild("FAH_World"):WaitForChild("Regions")
local castParams = RaycastParams.new() -- cree une fois, reutilise a chaque lancer
castParams.FilterType, castParams.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { regionsFolder }

local fighting = false -- phase de tension : Espace tire au lieu de faire monter le poisson
local function hold(v) HoldRemote:FireServer(v) end

-- Orientation de la camera vers une cible (arrivee a un point de peche, voyage rapide)
local function faceTo(target)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or player:GetAttribute("FAHObserve") then return end
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	if flat.Magnitude < 1 then return end
	local eye = root.Position - flat.Unit * 16 + Vector3.new(0, 7, 0)
	camera.CFrame = CFrame.lookAt(eye, target)
end

-- Arrivee a la nage sur un point de peche : regarder les humains
local lastSpot
local spotAcc = 0
RunService.Heartbeat:Connect(function(dt)
	-- 10 verifications par seconde suffisent (parcours des points de peche de toutes les regions)
	spotAcc += dt
	if spotAcc < 0.1 then return end
	spotAcc = 0
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local regionId, spotIndex = Biomes.spotAt(root.Position)
	if regionId then
		local key = regionId .. spotIndex
		if key ~= lastSpot then faceTo(Biomes.walkCenter(regionId)) end
		lastSpot = key
	else
		lastSpot = nil
	end
end)

-- Lancer : un toucher ou clic bref (un glissement fait tourner la camera et ne lance rien)
local pressAt, pressPos
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.Space and fighting then hold(true) return end
	if input.KeyCode == Enum.KeyCode.X and not processed then AbandonRemote:FireServer() return end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pressAt, pressPos = os.clock(), Vector2.new(input.Position.X, input.Position.Y)
	end
end)
local function tryCast(input)
	if player:GetAttribute("FAHObserve") then return end -- observation de la ville : pas de lancer
	local pos = input.Position
	local ray = camera:ViewportPointToRay(pos.X, pos.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, castParams)
	local regionId = hit and hit.Instance.Parent and Biomes.Regions[hit.Instance.Parent.Name] and hit.Instance.Parent.Name
	if regionId then
		-- Toucher le relief ou le rebord vise le point le plus proche de la bande habitee (le serveur revalide)
		CastRemote:FireServer(Biomes.clampToWalk(regionId, hit.Position))
	end
end
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then hold(false) return end
	if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and pressAt then
		local tap = os.clock() - pressAt < 0.45 and (Vector2.new(input.Position.X, input.Position.Y) - pressPos).Magnitude < 14
		pressAt = nil
		if tap then tryCast(input) end
	end
end)

StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "face" then
		faceTo(s.target)
	elseif s.phase ~= "profile" and s.phase ~= "coins" and s.phase ~= "region" then
		fighting = s.phase == "tension"
	end
end)

-- Camera : camera Roblox standard qui suit le poisson (souris, glissement tactile, stick droit de manette)
camera.CameraType = Enum.CameraType.Custom
