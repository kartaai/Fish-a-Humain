-- Fish a Human! P1 · client : camera, visee, appats, bouton Tirer, jauge de tension.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage:WaitForChild("FishAHuman"):WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local CastRemote, HoldRemote, BaitRemote = remotes:WaitForChild("Cast"), remotes:WaitForChild("Hold"), remotes:WaitForChild("Bait")
local StateRemote, MsgRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Msg")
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

-- Appats
local baitButtons = {}
local function select(name)
	BaitRemote:FireServer(name)
	for n, b in pairs(baitButtons) do b.BackgroundColor3 = n == name and Color3.fromRGB(255, 200, 40) or Color3.fromRGB(240, 240, 240) end
end
local i = 0
for name, def in pairs(Config.Baits) do
	local b = make("TextButton", {
		Size = UDim2.fromOffset(150, 56), Position = UDim2.new(0, 14, 1, -70 - i * 64), Text = def.Label, TextScaled = true,
		Font = Enum.Font.FredokaOne, TextColor3 = Color3.fromRGB(40, 40, 40),
	}, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, b)
	b.Activated:Connect(function() select(name) end)
	baitButtons[name] = b
	i += 1
end
select("Pizza")

-- Tirer
local pull = make("TextButton", {
	Size = UDim2.fromOffset(130, 130), Position = UDim2.new(1, -150, 1, -150), Text = "TIRER", TextScaled = true,
	Font = Enum.Font.FredokaOne, BackgroundColor3 = Color3.fromRGB(255, 130, 30), TextColor3 = Color3.new(1, 1, 1),
}, gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, pull)
local function hold(v) HoldRemote:FireServer(v) end
pull.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hold(true) end
end)
pull.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hold(false) end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.Space then hold(true) return end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		local pos = input.Position
		local ray = camera:ViewportPointToRay(pos.X, pos.Y)
		local params = RaycastParams.new()
		params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { sand }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
		if hit then CastRemote:FireServer(hit.Position) end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then hold(false) end
end)

-- Jauge
local bar = make("Frame", { Size = UDim2.fromOffset(360, 30), Position = UDim2.new(0.5, -180, 1, -120), BackgroundColor3 = Color3.fromRGB(30, 30, 40), Visible = false }, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, bar)
make("Frame", { Size = UDim2.fromScale(Config.Zone.Max - Config.Zone.Min, 1), Position = UDim2.fromScale(Config.Zone.Min, 0), BackgroundColor3 = Color3.fromRGB(80, 220, 110), BorderSizePixel = 0 }, bar)
make("Frame", { Size = UDim2.fromScale(0.1, 1), Position = UDim2.fromScale(0.9, 0), BackgroundColor3 = Color3.fromRGB(230, 70, 70), BorderSizePixel = 0 }, bar)
local cursor = make("Frame", { Size = UDim2.new(0, 6, 1.4, 0), AnchorPoint = Vector2.new(0.5, 0.2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
local progBack = make("Frame", { Size = UDim2.fromOffset(360, 12), Position = UDim2.new(0.5, -180, 1, -80), BackgroundColor3 = Color3.fromRGB(30, 30, 40), Visible = false }, gui)
local progFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 210, 50), BorderSizePixel = 0 }, progBack)
StateRemote.OnClientEvent:Connect(function(s)
	local on = s.phase == "tension"
	bar.Visible, progBack.Visible = on, on
	if on then
		cursor.Position = UDim2.fromScale(s.tension, 0)
		progFill.Size = UDim2.fromScale(math.clamp(s.progress, 0, 1), 1)
		cursor.BackgroundColor3 = s.warn and Color3.fromRGB(255, 80, 80) or Color3.new(1, 1, 1)
	end
end)

-- Camera : vue depuis l'eau vers la plage
RunService:BindToRenderStep("FAHCamera", Enum.RenderPriority.Camera.Value + 1, function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local z = root and root.Position.Z or 0
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(Vector3.new(-14, 6, z), Vector3.new(30, 12, z))
	camera.FieldOfView = 70
end)
