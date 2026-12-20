-- Fish a Human! P5 · client d'exploration (interfaces provisoires) : carte, boussole, destination et distance,
-- indicateur de son terrarium, sprint avec endurance, banniere de decouverte, camera d'observation de la ville.
-- Toutes les decisions (decouverte, voyage, vitesse) sont prises par le serveur ; ce script n'affiche et ne demande.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Biomes = require(shared:WaitForChild("Biomes"))
local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
local StateRemote, RequestRemote, SprintRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Request"), remotes:WaitForChild("Sprint")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local O = Config.Ocean

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local DARK, LIGHT, ACCENT, GREY = Color3.fromRGB(20, 50, 80), Color3.fromRGB(240, 245, 250), Color3.fromRGB(255, 200, 40), Color3.fromRGB(150, 150, 160)
local gui = make("ScreenGui", { Name = "FAHExplore", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 4 }, player:WaitForChild("PlayerGui"))
local function corner(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function label(props, parent)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.TextScaled, props.Font, props.RichText = true, Enum.Font.FredokaOne, true
	props.TextColor3 = props.TextColor3 or LIGHT
	return make("TextLabel", props, parent)
end
local function btn(props, parent, onClick)
	props.TextScaled, props.Font = true, Enum.Font.FredokaOne
	props.TextColor3 = props.TextColor3 or DARK
	local b = make("TextButton", props, parent)
	corner(b, 8)
	if onClick then b.Activated:Connect(onClick) end
	return b
end

local profile -- dernier instantane du serveur
local busy = false -- tentative de peche en cours
local destination -- { label, pos }
local toggleMap, refreshMap -- definies plus bas (carte)

local function root()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function regionInfo(id)
	for _, r in ipairs(profile and profile.explore and profile.explore.Regions or {}) do
		if r.Id == id then return r end
	end
end
local function plotPos()
	if profile and profile.plotX then return Vector3.new(profile.plotX, profile.plotY or O.Floor, profile.plotZ) end
end

-- ===== Boussole (haut, centre) : cap, destination, terrarium =====
local compass = make("Frame", { Name = "Compass", Size = UDim2.fromOffset(280, 24), Position = UDim2.new(0.5, -140, 0, 108), BackgroundColor3 = DARK, BackgroundTransparency = 0.35, ClipsDescendants = true }, gui)
corner(compass, 8)
make("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0, ZIndex = 3 }, compass)
local marks = {}
for _, m in ipairs({ { "N", 0 }, { "E", 90 }, { "S", 180 }, { "O", 270 } }) do
	marks[m[1]] = { angle = m[2], ui = label({ Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Text = m[1] }, compass) }
end
local destMark = make("Frame", { Size = UDim2.fromOffset(10, 18), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 120, 40), Visible = false, ZIndex = 2 }, compass)
corner(destMark, 4)
local homeMark = make("Frame", { Size = UDim2.fromOffset(10, 18), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(120, 220, 255), Visible = false, ZIndex = 2 }, compass)
corner(homeMark, 4)
local compassText = label({ Name = "CompassText", Size = UDim2.fromOffset(360, 20), Position = UDim2.new(0.5, -180, 0, 133), TextStrokeTransparency = 0.3 }, gui)

-- angle (degres, 0 = nord = -Z, sens horaire) d'un vecteur horizontal
local function bearing(v)
	return (math.deg(math.atan2(v.X, -v.Z)) + 360) % 360
end
local function placeOnCompass(ui, worldAngle, heading)
	local rel = ((worldAngle - heading + 540) % 360) - 180 -- -180..180
	ui.Visible = math.abs(rel) <= 90
	ui.Position = UDim2.fromScale(0.5 + rel / 180, 0.5)
end

-- ===== Endurance et sprint =====
local staminaBack = make("Frame", { Name = "Stamina", Size = UDim2.fromOffset(200, 8), Position = UDim2.new(0.5, -100, 1, -46), BackgroundColor3 = Color3.fromRGB(30, 30, 40), Visible = false }, gui)
corner(staminaBack, 4)
local staminaFill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(90, 220, 255), BorderSizePixel = 0 }, staminaBack)
corner(staminaFill, 4)
local sprinting = false
local function setSprint(on)
	if on == sprinting then return end
	sprinting = on
	SprintRemote:FireServer(on)
end
local sprintButton = btn({ Name = "SprintButton", Size = UDim2.fromOffset(96, 40), Position = UDim2.new(0, 216, 1, -54), Text = "SPRINT", BackgroundColor3 = Color3.fromRGB(90, 220, 255) }, gui)
sprintButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setSprint(true) end
end)
sprintButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setSprint(false) end
end)
-- Clavier : Maj gauche · manette : bouton X maintenu
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonX then setSprint(true) end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonSelect then toggleMap() end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonX then setSprint(false) end
end)

-- ===== Banniere de region =====
local banner = label({ Name = "RegionBanner", Size = UDim2.new(0.6, 0, 0, 56), Position = UDim2.fromScale(0.2, 0.24), TextColor3 = ACCENT, TextStrokeTransparency = 0.1, Visible = false }, gui)
local bannerToken = 0
local function showBanner(text)
	bannerToken += 1
	local t = bannerToken
	banner.Text, banner.Visible = text, true
	task.delay(4.5, function() if t == bannerToken then banner.Visible = false end end)
end

-- ===== Carte provisoire =====
local W, H = O.MaxX - O.MinX, O.MaxZ - O.MinZ
local mapFrame = make("Frame", { Name = "Map", Size = UDim2.fromScale(0.7, 0.78), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = DARK, Visible = false, ZIndex = 10 }, gui)
corner(mapFrame, 14)
label({ Size = UDim2.new(1, -60, 0, 28), Position = UDim2.fromOffset(12, 4), Text = "CARTE DE L'OCÉAN · touche une région", TextColor3 = ACCENT, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 }, mapFrame)
btn({ Size = UDim2.fromOffset(40, 28), Position = UDim2.new(1, -46, 0, 4), Text = "X", BackgroundColor3 = Color3.fromRGB(200, 70, 70), TextColor3 = LIGHT, ZIndex = 11 }, mapFrame, function() toggleMap(false) end)
local sea = make("Frame", { Name = "Sea", Size = UDim2.new(0.66, 0, 1, -40), Position = UDim2.fromOffset(10, 36), BackgroundColor3 = Color3.fromRGB(40, 120, 170), ZIndex = 11 }, mapFrame)
corner(sea, 8)
make("UIAspectRatioConstraint", { AspectRatio = W / H }, sea)
local info = make("Frame", { Name = "Info", Size = UDim2.new(0.32, -16, 1, -40), Position = UDim2.new(0.68, 0, 0, 36), BackgroundColor3 = Color3.fromRGB(40, 80, 115), ZIndex = 11 }, mapFrame)
corner(info, 8)
local infoText = label({ Size = UDim2.new(1, -12, 0.62, 0), Position = UDim2.fromOffset(6, 4), Text = "Touche une région ou ta ville sur la carte.", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 12 }, info)
local destButton = btn({ Size = UDim2.new(1, -12, 0.15, 0), Position = UDim2.new(0, 6, 0.64, 0), Text = "DESTINATION", BackgroundColor3 = ACCENT, ZIndex = 12, Visible = false }, info)
local travelButton = btn({ Size = UDim2.new(1, -12, 0.15, 0), Position = UDim2.new(0, 6, 0.82, 0), Text = "VOYAGER", BackgroundColor3 = Color3.fromRGB(120, 220, 150), ZIndex = 12, Visible = false }, info)
local function toMap(pos)
	return UDim2.fromScale((pos.X - O.MinX) / W, (pos.Z - O.MinZ) / H)
end
local selected
local regionCells, plotCells = {}, {}
for _, id in ipairs(Biomes.Order) do
	local r = Biomes.Regions[id]
	local cell = btn({ Name = id, Size = UDim2.fromScale(r.Size.X / W, r.Size.Z / H), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(r.Center), Text = "", ZIndex = 13, BackgroundColor3 = GREY }, sea, function()
		selected = id
		refreshMap()
	end)
	local tag = label({ Size = UDim2.new(3, 0, 0, 18), Position = UDim2.new(-1, 0, 1, 2), ZIndex = 14, TextStrokeTransparency = 0.2 }, cell)
	for _, sp in ipairs(r.Spots) do
		local d = make("Frame", { Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(sp), BackgroundColor3 = Color3.fromRGB(255, 130, 40), ZIndex = 13 }, sea)
		corner(d, 3)
	end
	regionCells[id] = { cell = cell, tag = tag }
end
for i, p in ipairs(Config.Plots) do
	local cell = btn({ Name = "Plot" .. i, Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(p), Text = "", BackgroundColor3 = Color3.fromRGB(170, 220, 240), ZIndex = 13 }, sea, function()
		selected = "City"
		refreshMap()
	end)
	plotCells[i] = cell
end
label({ Size = UDim2.fromOffset(160, 16), AnchorPoint = Vector2.new(0.5, 0), Position = toMap(Vector3.new(-335, 0, 205)), Text = "Commune sous-marine", ZIndex = 13, TextColor3 = Color3.fromRGB(190, 230, 255) }, sea)
local meDot = make("Frame", { Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 140, 30), ZIndex = 16, BorderSizePixel = 2, BorderColor3 = LIGHT }, sea)
corner(meDot, 5)
local destDot = make("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 15, Visible = false }, sea)
make("UIStroke", { Color = Color3.fromRGB(255, 80, 40), Thickness = 3 }, destDot)
corner(destDot, 7)

local function cityDestination()
	local p = plotPos()
	return p and { id = "City", label = "Ma ville", pos = p + Vector3.new(0, 40, Config.TerrariumRadius + 18) }
end
function refreshMap()
	for id, c in pairs(regionCells) do
		local r, ri = Biomes.Regions[id], regionInfo(id)
		local known = ri and ri.Discovered
		c.cell.BackgroundColor3 = known and r.Color or Color3.fromRGB(90, 100, 115)
		c.cell.BorderSizePixel = selected == id and 3 or 0
		c.tag.Text = known and (r.Short .. " · " .. (ri.Completion or 0) .. " %") or "???"
	end
	local myPlot = plotPos()
	for i, cell in ipairs(plotCells) do
		local mine = myPlot and math.abs(Config.Plots[i].X - myPlot.X) < 1 and math.abs(Config.Plots[i].Z - myPlot.Z) < 1
		cell.BackgroundColor3 = mine and ACCENT or Color3.fromRGB(170, 220, 240)
		cell.Size = mine and UDim2.fromOffset(13, 13) or UDim2.fromOffset(9, 9)
	end
	destButton.Visible, travelButton.Visible = false, false
	if selected == "City" then
		infoText.Text = "<b>Ma ville</b>\nTon terrarium dans la commune sous-marine." .. (myPlot and "" or "\nAucune parcelle libre sur ce serveur.")
		destButton.Visible = myPlot ~= nil
		travelButton.Visible, travelButton.BackgroundColor3 = myPlot ~= nil, Color3.fromRGB(120, 220, 150)
	elseif selected then
		local r, ri = Biomes.Regions[selected], regionInfo(selected)
		if ri and ri.Discovered then
			local lines = { ("<b>%s</b> · complétée à %d %%"):format(r.Label, ri.Completion), r.Text,
				ri.CanFish and "<font color='#7CFF9A'>Pêche ouverte</font>" or ("<font color='#FF9A7C'>Pêche verrouillée : " .. ri.Conditions .. "</font>") }
			infoText.Text = table.concat(lines, "\n")
		else
			infoText.Text = ("<b>Région inconnue</b>\nNage jusqu'à elle pour la découvrir.\nPêche : %s"):format(Biomes.Regions[selected] and (regionInfo(selected) and regionInfo(selected).Conditions or "") or "")
		end
		destButton.Visible = true
		travelButton.Visible = true
		travelButton.BackgroundColor3 = (ri and ri.CanTravel) and Color3.fromRGB(120, 220, 150) or GREY
	end
end
destButton.Activated:Connect(function()
	if selected == "City" then
		destination = cityDestination()
	elseif selected then
		local sp = Biomes.Regions[selected].Spots[2]
		destination = { id = selected, label = Biomes.Regions[selected].Label, pos = Vector3.new(sp.X, O.Surface, sp.Z) }
	end
	refreshMap()
end)
travelButton.Activated:Connect(function()
	if not selected then return end
	RequestRemote:FireServer("travel", selected == "City" and "city" or selected)
	toggleMap(false)
end)
function toggleMap(force)
	local show = force
	if show == nil then show = not mapFrame.Visible end
	mapFrame.Visible = show
	if show then refreshMap() end
end

-- Boutons de la colonne de droite (sous MA VILLE et PLAGE)
btn({ Name = "MapButton", Size = UDim2.fromOffset(118, 24), Position = UDim2.new(1, -132, 0, 276), Text = "CARTE", BackgroundColor3 = Color3.fromRGB(200, 230, 255) }, gui, function() toggleMap() end)

-- ===== Observation de la ville : camera dediee, orientable et zoomable =====
local observing = false
local yaw, pitch, dist = 0, 30, 36 -- la camera reste dans la bulle d'air du terrarium (rayon 52)
local dragging = false
local obsBar = make("Frame", { Name = "ObserveBar", Size = UDim2.fromOffset(420, 40), Position = UDim2.new(0.5, -210, 1, -96), BackgroundTransparency = 1, Visible = false }, gui)
local function obsButton(text, x, w, color, fn)
	return btn({ Size = UDim2.new(w, -6, 1, 0), Position = UDim2.new(x, 3, 0, 0), Text = text, BackgroundColor3 = color or LIGHT }, obsBar, fn)
end
obsButton("GAUCHE", 0, 0.18, nil, function() yaw -= 30 end)
obsButton("DROITE", 0.18, 0.18, nil, function() yaw += 30 end)
obsButton("+", 0.36, 0.12, nil, function() dist = math.max(15, dist - 12) end)
obsButton("-", 0.48, 0.12, nil, function() dist = math.min(46, dist + 12) end)
local function stopObserve()
	if not observing then return end
	observing = false
	player:SetAttribute("FAHObserve", false)
	obsBar.Visible = false
	RunService:UnbindFromRenderStep("FAHObserve")
	camera.CameraType = Enum.CameraType.Custom
end
obsButton("QUITTER", 0.6, 0.4, Color3.fromRGB(255, 170, 80), stopObserve)
local function startObserve()
	local p = plotPos()
	if not p or busy then return end
	observing = true
	player:SetAttribute("FAHObserve", true)
	obsBar.Visible = true
	toggleMap(false)
	camera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("FAHObserve", Enum.RenderPriority.Camera.Value + 2, function(dt)
		-- manette : stick droit pour tourner, gachettes pour zoomer
		for _, st in ipairs(UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)) do
			if st.KeyCode == Enum.KeyCode.Thumbstick2 and st.Position.Magnitude > 0.2 then
				yaw += st.Position.X * 120 * dt
				pitch = math.clamp(pitch - st.Position.Y * 60 * dt, 10, 80)
			elseif st.KeyCode == Enum.KeyCode.ButtonR2 and st.Position.Z > 0.2 then
				dist = math.max(15, dist - 60 * dt)
			elseif st.KeyCode == Enum.KeyCode.ButtonL2 and st.Position.Z > 0.2 then
				dist = math.min(46, dist + 60 * dt)
			end
		end
		local center = plotPos() + Vector3.new(0, 6, 0)
		local offset = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(-math.rad(pitch), 0, 0) * Vector3.new(0, 0, dist)
		camera.CFrame = CFrame.lookAt(center + offset, center)
	end)
end
local observeButton = btn({ Name = "ObserveButton", Size = UDim2.fromOffset(118, 24), Position = UDim2.new(1, -132, 0, 302), Text = "OBSERVER", BackgroundColor3 = Color3.fromRGB(180, 240, 200) }, gui, function()
	if observing then stopObserve() else startObserve() end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not observing or processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then dragging = true end
	if input.KeyCode == Enum.KeyCode.ButtonB then stopObserve() end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
	if not observing then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		dist = math.clamp(dist - input.Position.Z * 8, 15, 46)
	elseif dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		yaw -= input.Delta.X * 0.4
		pitch = math.clamp(pitch + input.Delta.Y * 0.3, 10, 80)
	end
end)
UserInputService.TouchPinch:Connect(function(_, scale, _, _, processed)
	if observing and not processed then dist = math.clamp(dist / math.max(0.5, scale) ^ 0.05, 15, 46) end
end)

-- ===== Mise a jour par image : boussole, endurance, point sur la carte =====
RunService.RenderStepped:Connect(function()
	local r = root()
	local look = camera.CFrame.LookVector
	local heading = bearing(Vector3.new(look.X, 0, look.Z))
	for _, m in pairs(marks) do placeOnCompass(m.ui, m.angle, heading) end
	local parts = {}
	if r then
		if destination then
			local v = destination.pos - r.Position
			placeOnCompass(destMark, bearing(v), heading)
			local d = math.floor(Vector3.new(v.X, 0, v.Z).Magnitude)
			table.insert(parts, ("<font color='#FF9A5A'>%s · %d m</font>"):format(destination.label, d))
			if d < 25 then
				destination = nil
				destMark.Visible = false
			end
		else
			destMark.Visible = false
		end
		local home = plotPos()
		if home then
			local v = home - r.Position
			placeOnCompass(homeMark, bearing(v), heading)
			table.insert(parts, ("<font color='#9ADFFF'>Ma ville · %d m</font>"):format(math.floor(Vector3.new(v.X, 0, v.Z).Magnitude)))
		else
			homeMark.Visible = false
		end
		meDot.Position = toMap(r.Position)
	end
	compassText.Text = table.concat(parts, "   ")
	destDot.Visible = destination ~= nil
	if destination then destDot.Position = toMap(destination.pos) end
	local st, mx = player:GetAttribute("Stamina"), player:GetAttribute("StaminaMax")
	if st and mx and mx > 0 then
		staminaFill.Size = UDim2.fromScale(math.clamp(st / mx, 0, 1), 1)
		staminaBack.Visible = st < mx - 0.5 and not busy
		staminaFill.BackgroundColor3 = st < mx * 0.25 and Color3.fromRGB(255, 120, 90) or Color3.fromRGB(90, 220, 255)
	end
	sprintButton.Visible = not busy
	observeButton.Text = observing and "NAGER" or "OBSERVER"
end)

StateRemote.OnClientEvent:Connect(function(s)
	if s.phase == "profile" then
		profile = s
		if mapFrame.Visible then refreshMap() end
	elseif s.phase == "region" then
		local r = Biomes.Regions[s.id]
		if r then showBanner(r.Label:upper()) end
	elseif s.phase == "approach" or s.phase == "examine" or s.phase == "tension" then
		busy = true
		setSprint(false)
		stopObserve()
		toggleMap(false)
	elseif s.phase == "idle" then
		busy = false
	end
end)
