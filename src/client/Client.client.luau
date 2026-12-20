-- Fish a Human! P4 + monde oceanique · client : nage (camera Roblox), voyage rapide, visee, appats, bouton Tirer, jauge de tension.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Config"))
local FC = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("FishingCatalog"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local CastRemote, HoldRemote, BaitRemote = remotes:WaitForChild("Cast"), remotes:WaitForChild("Hold"), remotes:WaitForChild("Bait")
local StateRemote, MsgRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Msg")
local AbandonRemote = remotes:WaitForChild("Abandon")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local sand = workspace:WaitForChild("FAH_World"):WaitForChild("Sand")

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local gui = make("ScreenGui", { Name = "FAHGui", ResetOnSpawn = false, IgnoreGuiInset = true }, player:WaitForChild("PlayerGui"))
local msgLabel = make("TextLabel", {
	Size = UDim2.new(0.9, 0, 0, 54), Position = UDim2.fromScale(0.05, 0.03), BackgroundColor3 = Color3.fromRGB(20, 60, 90),
	BackgroundTransparency = 0.25, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.FredokaOne, Text = "",
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, msgLabel)
local msgToken = 0
MsgRemote.OnClientEvent:Connect(function(text)
	msgToken += 1
	local t = msgToken
	msgLabel.Text = text
	msgLabel.Visible = true
	task.delay(7, function() if t == msgToken then msgLabel.Visible = false end end)
end)

-- Appats (le serveur valide le choix et renvoie l'appat retenu ; les appats verrouilles restent visibles)
local baitButtons, baitState, currentBait = {}, {}, "Pizza"
local function paintBaits()
	for n, b in pairs(baitButtons) do
		local open = baitState[n] ~= false
		b.Text = (open and "" or "🔒 ") .. Config.Baits[n].Label
		b.BackgroundColor3 = n == currentBait and Color3.fromRGB(255, 200, 40) or (open and Color3.fromRGB(240, 240, 240) or Color3.fromRGB(150, 150, 160))
	end
end
for i, name in ipairs(Config.BaitOrder) do
	local b = make("TextButton", {
		Size = UDim2.fromOffset(95, 36), Position = UDim2.new(0, 14 + ((i - 1) % 2) * 99, 1, -54 - math.floor((i - 1) / 2) * 40), Text = Config.Baits[name].Label, TextScaled = true,
		Font = Enum.Font.FredokaOne, TextColor3 = Color3.fromRGB(40, 40, 40),
	}, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	b.Activated:Connect(function() BaitRemote:FireServer(name) end)
	baitButtons[name] = b
end
paintBaits()
-- Appat special equipe (consommable) : rappel au-dessus des appats, toucher pour le retirer
local RequestRemote = remotes:WaitForChild("Request")
local specialLabel = make("TextButton", {
	Name = "SpecialButton", Size = UDim2.fromOffset(194, 28), Position = UDim2.new(0, 14, 1, -170), Visible = false, TextScaled = true,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(255, 230, 90), TextColor3 = Color3.fromRGB(60, 40, 0),
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, specialLabel)
specialLabel.Activated:Connect(function() RequestRemote:FireServer("equipSpecial", false) end)

-- Tirer
local pull = make("TextButton", {
	Size = UDim2.fromOffset(100, 100), Position = UDim2.new(1, -114, 1, -106), Text = "TIRER", TextScaled = true, Visible = false,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(255, 130, 30), TextColor3 = Color3.new(1, 1, 1),
}, gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, pull)
local function hold(v) HoldRemote:FireServer(v) end

-- Lacher (abandon de la ligne), visible seulement pendant une tentative
local letGo = make("TextButton", {
	Size = UDim2.fromOffset(100, 44), Position = UDim2.new(1, -224, 1, -60), Text = "LÂCHER", TextScaled = true, Visible = false,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(90, 110, 130), TextColor3 = Color3.new(1, 1, 1),
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, letGo)
letGo.Activated:Connect(function() AbandonRemote:FireServer() end)

-- Etat de la cloche et de la reserve
local domeLabel = make("TextLabel", {
	Size = UDim2.new(0.5, 0, 0, 34), Position = UDim2.new(1, -140, 0, 70), AnchorPoint = Vector2.new(1, 0), Name = "Hud", BackgroundColor3 = Color3.fromRGB(20, 60, 90),
	BackgroundTransparency = 0.35, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.FredokaOne, Text = "Chargement...",
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, domeLabel)
make("UISizeConstraint", { MaxSize = Vector2.new(330, 34) }, domeLabel)
-- Colonne de droite : le coin haut gauche est occupe par le chat Roblox, qui capte les clics
local domeZ, domeX
local viewDome = false
local domeButton = make("TextButton", {
	Name = "DomeButton", Size = UDim2.fromOffset(118, 28), Position = UDim2.new(1, -132, 0, 220), Text = "VOIR MA VILLE", TextScaled = true,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(120, 200, 230), TextColor3 = Color3.fromRGB(20, 40, 60),
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, domeButton)
domeButton.Text = "MA VILLE"
domeButton.Activated:Connect(function() RequestRemote:FireServer("travel", "city") end)
-- Voyage rapide vers la zone de peche (la nage libre reste possible partout)
local fishButton = make("TextButton", {
	Name = "FishButton", Size = UDim2.fromOffset(118, 28), Position = UDim2.new(1, -132, 0, 252), Text = "ZONE DE PÊCHE", TextScaled = true,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(255, 170, 80), TextColor3 = Color3.fromRGB(60, 30, 0),
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, fishButton)
fishButton.Activated:Connect(function() RequestRemote:FireServer("travel", "fishing") end)
-- Indication de zone : peut-on lancer ici ?
local zoneHint = make("TextLabel", {
	Name = "ZoneHint", Size = UDim2.fromOffset(330, 24), Position = UDim2.new(0.5, -165, 0, 64), BackgroundColor3 = Color3.fromRGB(20, 60, 90), BackgroundTransparency = 0.4,
	TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.FredokaOne, Text = "",
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, zoneHint)
local busy = false
local O, FZ = Config.Ocean, Config.FishingZone
RunService.Heartbeat:Connect(function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local p = root.Position
	local inZone = p.X >= FZ.MinX and p.X <= FZ.MaxX and math.abs(p.Z) <= FZ.HalfZ and p.Y >= O.Surface - FZ.Depth
	zoneHint.Visible = not busy
	if inZone then
		zoneHint.Text, zoneHint.TextColor3 = "Zone de pêche : touche un humain sur la plage", Color3.fromRGB(150, 255, 170)
	elseif p.Y < O.Surface - 30 then
		zoneHint.Text, zoneHint.TextColor3 = ("Profondeur %d m · nage vers la surface pour pêcher"):format(math.floor(O.Surface - p.Y)), Color3.fromRGB(180, 220, 255)
	else
		zoneHint.Text, zoneHint.TextColor3 = "Rejoins les bouées orange devant la plage pour pêcher", Color3.new(1, 1, 1)
	end
end)
pull.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hold(true) end
end)
pull.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hold(false) end
end)
-- Lancer : un toucher ou clic bref (un glissement fait tourner la camera et ne lance rien)
local pressAt, pressPos
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.Space and pull.Visible then hold(true) return end -- sinon : la barre d'espace fait monter le poisson
	if input.KeyCode == Enum.KeyCode.X and not processed then AbandonRemote:FireServer() return end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pressAt, pressPos = os.clock(), Vector2.new(input.Position.X, input.Position.Y)
	end
end)
local function tryCast(input)
	do
		local pos = input.Position
		local ray = camera:ViewportPointToRay(pos.X, pos.Y)
		local params = RaycastParams.new()
		params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { sand }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if hit then
			-- Toucher le rebord ou le bout du sable vise le point de plage le plus proche (evite un « Hors zone » injuste)
			local B = Config.Beach
			local p = hit.Position
			CastRemote:FireServer(Vector3.new(math.clamp(p.X, B.MinX + 0.5, B.MaxX - 0.5), B.Top, math.clamp(p.Z, -B.HalfZ + 0.5, B.HalfZ - 0.5)))
		end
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

-- Jauge
local bar = make("Frame", { Size = UDim2.fromOffset(360, 30), Position = UDim2.new(0.5, -180, 1, -120), BackgroundColor3 = Color3.fromRGB(30, 30, 40), Visible = false }, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, bar)
local zoneFrame = make("Frame", { Size = UDim2.fromScale(Config.Zone.Max - Config.Zone.Min, 1), Position = UDim2.fromScale(Config.Zone.Min, 0), BackgroundColor3 = Color3.fromRGB(80, 220, 110), BorderSizePixel = 0 }, bar)
local centerMark = make("Frame", { Size = UDim2.new(0, 2, 1, 0), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(20, 120, 50), BorderSizePixel = 0 }, bar)
-- Phase du combat : resistance, fatigue, acceleration annoncee
local stageLabel = make("TextLabel", { Name = "Stage", Size = UDim2.fromOffset(360, 26), Position = UDim2.new(0.5, -180, 1, -178), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3, TextScaled = true, Font = Enum.Font.FredokaOne, Text = "", Visible = false }, gui)
make("Frame", { Size = UDim2.fromScale(0.1, 1), Position = UDim2.fromScale(0.9, 0), BackgroundColor3 = Color3.fromRGB(230, 70, 70), BorderSizePixel = 0 }, bar)
local cursor = make("Frame", { Size = UDim2.new(0, 6, 1.4, 0), AnchorPoint = Vector2.new(0.5, 0.2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
local timerLabel = make("TextLabel", { Size = UDim2.fromOffset(120, 22), Position = UDim2.new(0.5, 60, 1, -150), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.FredokaOne, Text = "", Visible = false }, gui)
local progBack = make("Frame", { Size = UDim2.fromOffset(360, 12), Position = UDim2.new(0.5, -180, 1, -80), BackgroundColor3 = Color3.fromRGB(30, 30, 40), Visible = false }, gui)
local lastProfile
local progFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 210, 50), BorderSizePixel = 0 }, progBack)
StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "profile" then
		domeZ, domeX = s.plotZ, s.plotX
		if not domeZ and viewDome then
			viewDome = false
			domeButton.Text = "VOIR MA VILLE"
		end
		lastProfile = s
		baitState, currentBait = s.baits, s.bait
		paintBaits()
			domeLabel.Text = ("%d coquillages · Niv %d · Ville %d/%d · Rés. %d"):format(s.coins, s.fisher and s.fisher.Level or 1, s.installed, s.slots, s.reserve)
			local special
			for _, cdef in ipairs(s.consumables or {}) do
				if cdef.Id == s.special then special = cdef end
			end
			specialLabel.Visible = special ~= nil
			if special then specialLabel.Text = ("Spécial : %s ×%d  ✕"):format(FC.Consumables[special.Id].Label, special.Count) end
			if special then currentBait = nil paintBaits() end
			return
	elseif s.phase == "coins" then
		if lastProfile then
			lastProfile.coins = s.coins
			domeLabel.Text = ("%d coquillages · Niv %d · Ville %d/%d · Rés. %d"):format(s.coins, lastProfile.fisher and lastProfile.fisher.Level or 1, lastProfile.installed, lastProfile.slots, lastProfile.reserve)
		end
		return
	end
	busy = s.phase == "approach" or s.phase == "examine" or s.phase == "tension"
	letGo.Visible = busy
	domeButton.Visible, fishButton.Visible = not busy, not busy
	pull.Visible = s.phase == "tension"
	local on = s.phase == "tension"
	bar.Visible, progBack.Visible, timerLabel.Visible, stageLabel.Visible = on, on, on, on
	for _, b in pairs(baitButtons) do b.Visible = not busy end -- la jauge et LACHER prennent leur place sur petit ecran
	if busy then specialLabel.Visible = false elseif lastProfile and lastProfile.special then specialLabel.Visible = true end
	if on then
		timerLabel.Text = ("%d s"):format(math.ceil(math.max(0, s.left or 0)))
		cursor.Position = UDim2.fromScale(s.tension, 0)
		progFill.Size = UDim2.fromScale(math.clamp(s.progress, 0, 1), 1)
		cursor.BackgroundColor3 = s.warn and Color3.fromRGB(255, 80, 80) or Color3.new(1, 1, 1)
		if s.zoneMin then
			zoneFrame.Position, zoneFrame.Size = UDim2.fromScale(s.zoneMin, 0), UDim2.fromScale(s.zoneMax - s.zoneMin, 1)
			centerMark.Position = UDim2.fromScale((s.zoneMin + s.zoneMax) / 2, 0)
		end
		local text, color = "", Color3.new(1, 1, 1)
		if s.surge then
			text, color = "IL ACCÉLÈRE ! Relâche", Color3.fromRGB(255, 90, 90)
		elseif s.surgeWarn then
			text, color = "ATTENTION : relâche maintenant", Color3.fromRGB(255, 170, 60)
		elseif s.stage == "resist" then
			text, color = "RÉSISTANCE : vise le trait central", Color3.fromRGB(255, 220, 90)
		elseif s.stage == "tired" then
			text, color = "FATIGUÉ : remonte vite !", Color3.fromRGB(120, 255, 150)
		end
		if text == "" and s.clean and (s.zone or 0) >= 0.7 then text, color = "Prise parfaite en vue", Color3.fromRGB(180, 230, 255) end
		stageLabel.Text, stageLabel.TextColor3 = text, color
	end
end)

-- Camera : camera Roblox standard qui suit le poisson (souris, glissement tactile, stick droit de manette)
camera.CameraType = Enum.CameraType.Custom
