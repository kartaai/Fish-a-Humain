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

local fighting, busy = false, false -- phase de tension : espace ou gachette tire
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
local function castAt(pos)
	if busy or player:GetAttribute("FAHObserve") then return end
	local ray = camera:ViewportPointToRay(pos.X, pos.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, castParams)
	local regionId = hit and hit.Instance.Parent and Biomes.Regions[hit.Instance.Parent.Name] and hit.Instance.Parent.Name
	if regionId then
		CastRemote:FireServer(Biomes.clampToWalk(regionId, hit.Position))
	end
end
local function castCenter()
	castAt(camera.ViewportSize * 0.5)
end
local centerEvent = Instance.new("BindableEvent")
centerEvent.Name = "FAHCastCenter"
centerEvent.Parent = player
centerEvent.Event:Connect(castCenter)
UserInputService.InputBegan:Connect(function(input, processed)
	if (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonR2) and fighting then hold(true) return end
	if input.KeyCode == Enum.KeyCode.ButtonB and busy then AbandonRemote:FireServer() return end
	if input.KeyCode == Enum.KeyCode.X and not processed then AbandonRemote:FireServer() return end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.ButtonR2 then
		local gui = player.PlayerGui:FindFirstChild("FAHInterface")
		local dim = gui and gui:FindFirstChild("Dim", true)
		if not (dim and dim.Visible) then castCenter() end
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pressAt, pressPos = os.clock(), Vector2.new(input.Position.X, input.Position.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonR2 then hold(false) return end
	if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and pressAt then
		local tap = os.clock() - pressAt < 0.45 and (Vector2.new(input.Position.X, input.Position.Y) - pressPos).Magnitude < 14
		pressAt = nil
		if tap then castAt(input.Position) end
	end
end)

-- If the normal view is submerged, follow the cast above water. Keep the
-- native camera running underneath so a drag or right-stick pan takes over.
local function frameCast(target)
	if not target or camera.CFrame.Y>Biomes.Surface+.8 or player:GetAttribute("LagoonCamera")==false then return end
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local origin=camera.CFrame
	local probe=RaycastParams.new()
	probe.FilterDescendantsInstances={target.Parent,character}
	probe.IgnoreWater=true
	local range=11
	local native
	local start=os.clock()
	local input
	local function finish()
		if input then input:Disconnect() end
		RunService:UnbindFromRenderStep("FAHBeforeCastCamera")
		RunService:UnbindFromRenderStep("FAHCastCamera")
	end
	finish()
	RunService:BindToRenderStep("FAHBeforeCastCamera",Enum.RenderPriority.Camera.Value-1,function()
		if native and camera.CameraType==Enum.CameraType.Custom then camera.CFrame=native end
	end)
	RunService:BindToRenderStep("FAHCastCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
		if not busy or not target.Parent or not root.Parent or player.Character~=character
			or camera.CameraType~=Enum.CameraType.Custom or player:GetAttribute("LagoonCamera")==false
			or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then finish() return end
		native=camera.CFrame
		local aim=target.Position
		local distance=(root.Position-aim)*Vector3.new(1,0,1)
		if distance.Magnitude<1 then finish() return end
		local offset=CFrame.Angles(0,.35,0):VectorToWorldSpace(distance.Unit)
		local delta=offset*math.min(11,distance.Magnitude+4)+Vector3.new(0,3.55,0)
		local obstruction=workspace:Raycast(aim,delta,probe)
		local limit=obstruction and math.max(3,obstruction.Distance-.65) or delta.Magnitude
		range=math.min(limit,range+dt*6)
		local eye=aim+delta.Unit*range
		local elapsed=os.clock()-start
		local u=math.min(1,elapsed/.68)
		camera.CFrame=origin:Lerp(CFrame.lookAt(eye,aim),u*u*(3-2*u))
	end)
	input=UserInputService.InputChanged:Connect(function(i,processed)
		if not busy or not target.Parent then input:Disconnect() return end
		if (i.KeyCode==Enum.KeyCode.Thumbstick2 and i.Position.Magnitude>.2) or
			(not processed and i.UserInputType==Enum.UserInputType.Touch and i.Delta.Magnitude>4) then
			if native and camera.CameraType==Enum.CameraType.Custom then camera.CFrame=native end
			finish()
		end
	end)
end

StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "face" then
		faceTo(s.target)
	elseif s.phase=="approach" or s.phase=="examine" or s.phase=="tension" or s.phase=="idle" then
		fighting = s.phase == "tension"
		busy = fighting or s.phase == "approach" or s.phase == "examine"
		if s.phase=="approach" then frameCast(s.targetRoot) end
	end
end)

-- Camera : camera Roblox standard qui suit le poisson (souris, glissement tactile, stick droit de manette)
camera.CameraType = Enum.CameraType.Custom

task.spawn(function() require(script.Parent:WaitForChild("OceanView")).start() end)
