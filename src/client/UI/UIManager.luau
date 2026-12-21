-- Fish a Human! · UIManager : HUD (01), menu (02), appats (03), sous-menus (04-09), combat (10), carte, observation,
-- notifications. Remplace les anciennes interfaces de Client, Explore et Panels ; toutes les decisions restent au serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local shared = ReplicatedStorage:WaitForChild("FishAHuman")
local Config = require(shared:WaitForChild("Config"))
local Catalog = require(shared:WaitForChild("Catalog"))
local Biomes = require(shared:WaitForChild("Biomes"))
local FC = require(shared:WaitForChild("FishingCatalog"))
local T = require(script.Parent.UITheme)
local I = require(script.Parent.UIIcons)
local A = require(script.Parent.UIAnimations)
local C = require(script.Parent.UIComponents)
local Screens = require(script.Parent.UIScreens)
local ObserveCam = require(script.Parent.ObserveCam)
local Preferences=require(script.Parent.Preferences)
local Markers = require(script.Parent.WorldMarkers)
local Album=require(script.Parent.Collection)
local Atlas=require(shared:WaitForChild("Atlas"))
local Explorer=require(script.Parent.Explorer)
local arrival=require(script.Parent.Arrival)
local Sfx=require(script.Parent.Sfx)
local CaptureToast = require(script.Parent.CaptureToast)

local M = {}
local new = C.new
local started = false

function M.start()
	if started then return end
	started = true
	local remotes = ReplicatedStorage:WaitForChild("FAHRemotes")
	local StateRemote, MsgRemote, RequestRemote = remotes:WaitForChild("State"), remotes:WaitForChild("Msg"), remotes:WaitForChild("Request")
	local HoldRemote, AbandonRemote, BaitRemote = remotes:WaitForChild("Hold"), remotes:WaitForChild("Abandon"), remotes:WaitForChild("Bait")
	local SprintRemote = remotes:WaitForChild("Sprint")
	local player = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local O = Config.Ocean

	local st = { profile = nil, busy = false, fight = false, destination = nil, window = nil, screen = nil, tab = nil, mapSelected = nil }

	-- ===== Racine : zones sures (encoche, barre Roblox), echelle selon l'ecran =====
	local gui = new("ScreenGui", {
		Name = "FAHInterface", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ClipToDeviceSafeArea = true, DisplayOrder = 5,
	}, player:WaitForChild("PlayerGui"))
	local root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local rootScale = new("UIScale", {}, root)
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local hud = new("Frame", { Name = "HUD", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
	local fightLayer = new("Frame", { Name = "Fight", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, root)
	local toastLayer = new("Frame", { Name = "Toasts", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
	local showCapture = CaptureToast.create(toastLayer)
	local dim = new("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0.02, 0.05), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Selectable = false }, root)
	local winLayer = new("Frame", { Name = "Windows", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)

	local sprintHolder -- defini plus bas (position adaptee au tactile)
	local layout = {}
	local function rescale()
		local s = gui.AbsoluteSize
		if s.X < 10 then return end
		touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		local portraitMode = s.Y > s.X * 1.1
		local changed = layout.portrait ~= portraitMode
		layout.portrait = portraitMode
		local k = math.clamp(math.min(s.X / (portraitMode and 690 or T.Design.X), s.Y / T.Design.Y), 0.25, 1.35)
		rootScale.Scale = k
		root.Size = UDim2.fromScale(1 / k, 1 / k)
		if layout.baitBar then
			layout.baitBar.Position = UDim2.new(0.5, 0, 1, portraitMode and -145 / k or -16)
			A.scaleOf(layout.baitBar).Scale = portraitMode and 1.34 or 1
		end
		if layout.levelToast then layout.levelToast.Position = UDim2.fromOffset(12, portraitMode and 295 or 118) end
		if layout.menu then layout.menu.Size = UDim2.fromOffset(portraitMode and 500 or 470, portraitMode and 540 or 450) end
		if layout.screen then layout.screen.Size = UDim2.fromOffset(portraitMode and 656 or 808, portraitMode and 700 or 452) end
		if layout.bait then
			layout.bait.Size = UDim2.fromOffset(portraitMode and 656 or 808, portraitMode and 650 or 430)
			layout.baitGrid.CellSize = portraitMode and UDim2.new(0.5, -8, 1 / 3, -9) or UDim2.new(1 / 3, -10, 0.5, -7)
			layout.baitGrid.FillDirectionMaxCells = portraitMode and 2 or 3
		end
		if layout.map then layout.map.Size = UDim2.fromOffset(portraitMode and 656 or 860, portraitMode and 550 or 480) end
		if layout.menuButton then
			layout.menuButton.Size = UDim2.fromOffset(portraitMode and 80 or 68, portraitMode and 80 or 68)
			local utilitySize = touch and math.max(portraitMode and 56 or 47, 40 / k) or 47
			layout.mapButton.Size = UDim2.fromOffset(utilitySize, utilitySize)
			layout.mapButton.Position = UDim2.new(1, -16, 0, utilitySize * 0.5 + 6)
			layout.settingsButton.Size = layout.mapButton.Size
			layout.settingsButton.Position = UDim2.new(1, -26 - utilitySize, 0, utilitySize * 0.5 + 6)
		end
		if sprintHolder and touch then
			-- au-dessus et a gauche du bouton de saut tactile de Roblox
			local big = math.min(s.X, s.Y) > 500
			sprintHolder.Size = UDim2.fromOffset(portraitMode and 92 or 78, portraitMode and 92 or 78)
			sprintHolder.Position = UDim2.new(1, -(portraitMode and 50 or big and 160 or 120) / k, 1, -(portraitMode and 205 or big and 75 or 65) / k)
		elseif sprintHolder then
			sprintHolder.Size = UDim2.fromOffset(78, 78)
			sprintHolder.Position = UDim2.new(1, -22, 1, -22)
		end
		if layout.gauge then
			layout.gauge.Position = UDim2.new(0.5, 0, 1, portraitMode and -145 / k or -14)
			layout.pull.Position = UDim2.new(1, portraitMode and -62 / k or touch and -150 / k or -140,
				1, portraitMode and -245 / k or touch and -115 / k or -146)
			layout.abandon.Position = layout.pull.Position - UDim2.fromOffset(0, 104)
		end
		if changed and st.window == "sub" and layout.redraw then task.defer(layout.redraw, true) end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rescale)
	task.spawn(Markers.start)

	local function req(...) RequestRemote:FireServer(...) end
	local function root3()
		return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	end
	local function plotPos()
		local p = st.profile
		if p and p.plotX then return Vector3.new(p.plotX, p.plotY or O.Floor, p.plotZ) end
	end
	local function regionInfo(id)
		for _, r in ipairs(st.profile and st.profile.explore and st.profile.explore.Regions or {}) do
			if r.Id == id then return r end
		end
	end

	-- ===== Notifications =====
	local toast = new("Frame", { Name = "Message", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 102), Size = UDim2.fromOffset(420, 42), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.05, Visible = false }, toastLayer)
	C.corner(toast)
	C.stroke(toast, T.Turq, 2, 0.4)
	local toastText = C.text(toast, { TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -28, 1, -8), Position = UDim2.fromOffset(14, 4) })
	local toastToken = 0
	local function showToast(text)
		toastToken += 1
		local t = toastToken
		toastText.Text = text
		toast.Visible = true
		A.pop(toast, 1.08)
		task.delay(4, function() if t == toastToken then toast.Visible = false end end)
	end
	MsgRemote.OnClientEvent:Connect(function(message)
		-- La fiche de capture structuree remplace le grand texte de la meme prise.
		if type(message) == "string" and string.sub(message, 1, 8) == "Capture " then return end
		showToast(message)
	end)

	local banner = C.text(toastLayer, { Name = "RegionBanner", TextSize = 25, FontFace = T.FontHeavy, TextColor3 = T.Yellow, TextStrokeTransparency = 1, TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 88), Size = UDim2.fromOffset(390, 32) })
	banner.TextStrokeColor3 = T.Navy
	local bannerToken = 0
	local function showBanner(text)
		bannerToken += 1
		local t = bannerToken
		banner.Text = text
		A.fadeText(banner, true)
		A.pop(banner, 1.2)
		task.delay(4, function() if t == bannerToken then A.fadeText(banner, false, 0.25) end end)
	end

	local levelToast = new("Frame", { Name = "LevelUp", Position = UDim2.fromOffset(12, 118), Size = UDim2.fromOffset(232, 60), BackgroundColor3 = T.Yellow, Visible = false }, toastLayer)
	layout.levelToast = levelToast
	C.corner(levelToast, 16)
	C.stroke(levelToast, T.White, 2.5)
	C.icon(levelToast, "Peche", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(9, 8) })
	local levelTitle = C.text(levelToast, { TextSize = 23, FontFace = T.FontHeavy, TextColor3 = T.TextDark, Position = UDim2.fromOffset(61, 6), Size = UDim2.new(1, -70, 0, 26) })
	C.text(levelToast, { Text = "Niveau supérieur !", TextSize = 14, TextColor3 = T.TextDark, Position = UDim2.fromOffset(61, 32), Size = UDim2.new(1, -70, 0, 19) })
	local function showLevelUp(level)
		levelTitle.Text = "Niveau " .. level
		levelToast.Visible = true
		A.pop(levelToast, 0.6)
		task.delay(2.6, function() levelToast.Visible = false end)
	end

	-- ===== HUD haut centre : biome, boussole, distance, profondeur =====
	local locPill = new("Frame", { Name = "Location", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(218, 48), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.14 }, hud)
	C.corner(locPill, 15)
	C.stroke(locPill, T.CardStroke, 2, 0.35)
	local locTitle = C.text(locPill, { TextSize = 18, FontFace = T.FontHeavy, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -28, 0, 24), Position = UDim2.fromOffset(14, 4), Text = "…" })
	local locSub = C.text(locPill, { TextSize = 13, TextColor3 = T.Turq, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -28, 0, 17), Position = UDim2.fromOffset(14, 28) })
	-- bande de boussole : visible seulement avec une destination (cap, destination orange, ville turquoise)
	local compass = new("Frame", { Name = "Compass", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), Size = UDim2.fromOffset(218, 20), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.25, ClipsDescendants = true }, hud)
	C.corner(compass)
	new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = T.Yellow, BorderSizePixel = 0, ZIndex = 3 }, compass)
	local marks = {}
	for _, m in ipairs({ { "N", 0 }, { "E", 90 }, { "S", 180 }, { "O", 270 } }) do
		marks[m[1]] = { angle = m[2], ui = C.text(compass, { Text = m[1], TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18) }) }
	end
	local destMark = new("Frame", { Size = UDim2.fromOffset(8, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = T.Orange, ZIndex = 2 }, compass)
	C.corner(destMark, 3)
	local homeMark = new("Frame", { Size = UDim2.fromOffset(8, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = T.Turq, ZIndex = 2 }, compass)
	C.corner(homeMark, 3)
	-- indication contextuelle (seulement sur un point de peche)
	local hint = new("Frame", { Name = "Hint", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -88), Size = UDim2.fromOffset(350, 28), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.22, Visible = false }, hud)
	C.corner(hint)
	local hintText = C.text(hint, { TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -20, 1, -6), Position = UDim2.fromOffset(10, 3) })

	-- ===== Profil en haut a gauche =====
	local wallet = new("Frame", { Name = "Wallet", Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(205, 72), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.08 }, hud)
	C.corner(wallet, 18)
	C.stroke(wallet, T.CardStroke, 2.5, 0.08)
	local portrait = new("Frame", { Name = "FishAvatar", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(56, 56), BackgroundColor3 = T.Card }, wallet)
	C.corner(portrait, 16)
	C.stroke(portrait, T.Turq, 2)
	C.icon(portrait, "Poisson", { Size = UDim2.fromScale(0.92, 0.92), Position = UDim2.fromScale(0.04, 0.04) })
	C.icon(wallet, "Coquillage", { Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(75, 43) })
	local coinLabel = C.text(wallet, { Name = "Coins", Text = "0", TextSize = 20, FontFace = T.FontHeavy, TextColor3 = T.Yellow, Position = UDim2.fromOffset(103, 44), Size = UDim2.fromOffset(94, 22) })
	local levelLabel = C.text(wallet, { Name = "Level", Text = "Niv. 1", TextSize = 19, FontFace = T.FontHeavy, Position = UDim2.fromOffset(75, 7), Size = UDim2.fromOffset(120, 23) })
	local xpTrack = new("Frame", { Name = "XP", Position = UDim2.fromOffset(75, 32), Size = UDim2.fromOffset(120, 8), BackgroundColor3 = T.Tab }, wallet)
	C.corner(xpTrack)
	local xpFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Turq, BorderSizePixel = 0 }, xpTrack)
	C.corner(xpFill)
	local function coinsFormat(n)
		local s = tostring(n)
		local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
		return (out:gsub("^ ", ""))
	end

	-- ===== Raccourcis ronds, zones de jeu degagees =====
	local function roundButton(parent, name, icon, size, pos, onClick)
		local holder, hit = C.button(parent, { name = name, style = "navy", radius = 999, size = UDim2.fromOffset(size, size),
			pos = pos, anchor = Vector2.new(1, 0.5), onClick = onClick })
		C.stroke(hit, T.CardStroke, 2.5, 0.05)
		if icon == "Gear" then C.gear(hit)
		else C.icon(hit, icon, { Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.14, 0.14) }) end
		return holder, hit
	end
	local openMenu, openScreen, openBait, openMap, closeWindows -- definies plus bas
	local menuHolder = roundButton(hud, "MenuButton", "Menu", 68, UDim2.new(1, -16, 0.43, 0),
		function() if st.window == "menu" then closeWindows() else openMenu() end end)
	C.stroke(menuHolder.Hit, T.Turq, 2.5)
	local menuDot = C.dot(menuHolder.Hit)
	layout.menuButton = menuHolder
	layout.mapButton = roundButton(hud, "MapButton", "Carte", 47, UDim2.new(1, -16, 0, 32), function() if st.window == "map" then closeWindows() else openMap() end end)
	layout.settingsButton = roundButton(hud, "SettingsButton", "Gear", 47, UDim2.new(1, -73, 0, 32), function() openScreen("Parametres") end)
	local fishButton = roundButton(hud, "FishButton", "Peche", 54, UDim2.new(1, -23, 0.43, 82), function()
		local event = player:FindFirstChild("FAHCastCenter")
		if event then event:Fire() end
	end)
	fishButton.Visible = false
	local aimDot = new("Frame", { Name = "CastReticle", BackgroundColor3 = T.White, Size = UDim2.fromOffset(7, 7),
		Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, hud)
	C.corner(aimDot)
	C.stroke(aimDot, T.Navy, 1.5)

	-- ===== Sprint (bas droite) avec endurance =====
	local sprinting = false
	local function setSprint(on)
		if on == sprinting then return end
		sprinting = on
		SprintRemote:FireServer(on)
	end
	local sprintHit
	sprintHolder, sprintHit = roundButton(hud, "SprintButton", "Sprint", 78, UDim2.new(1, -22, 1, -22))
	sprintHolder.AnchorPoint = Vector2.new(1, 1)
	C.stroke(sprintHit, T.Turq, 3)
	local staminaFill = new("Frame", { Size = UDim2.new(1, -24, 0, 5), Position = UDim2.new(0, 12, 1, -14), BackgroundColor3 = T.Turq, BorderSizePixel = 0, Visible = false }, sprintHit)
	C.corner(staminaFill)
	sprintHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setSprint(true) end
	end)
	sprintHit.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setSprint(false) end
	end)

	-- ===== Ratelier horizontal : icones d'appats, selection et verrous =====
	local baitBar = new("Frame", { Name = "BaitBar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(404, 66), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.08 }, hud)
	C.corner(baitBar, 18)
	C.stroke(baitBar, T.CardStroke, 2.5, 0.05)
	layout.baitBar = baitBar
	local baitSlots = {}
	for index, name in ipairs(Config.BaitOrder) do
		local holder, hit = C.button(baitBar, { name = "Bait_" .. name, style = "card", size = UDim2.fromOffset(49, 50),
			pos = UDim2.fromOffset(7 + (index - 1) * 55, 7), onClick = function()
				local p = st.profile
				if p and p.baits[name] == false then openBait()
				else BaitRemote:FireServer(name) end
			end })
		local icon = C.icon(hit, I.Bait[name] or "Poisson", { Size = UDim2.fromScale(0.86, 0.86), Position = UDim2.fromScale(0.07, 0.07) })
		local lock = C.icon(hit, "Cadenas", { Size = UDim2.fromOffset(17, 17), AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1), Visible = false })
		baitSlots[name] = { holder = holder, icon = icon, lock = lock, stroke = C.stroke(hit, T.CardStroke, 2) }
	end
	local specialHolder, specialHit = C.button(baitBar, { name = "BaitSpecial", style = "navy", size = UDim2.fromOffset(54, 50),
		pos = UDim2.fromOffset(338, 7), onClick = function() openBait() end })
	C.icon(specialHit, "Fiole", { Size = UDim2.fromScale(0.75, 0.75), Position = UDim2.fromScale(0.125, 0.05) })
	local specialCount = C.text(specialHit, { Text = "+", TextSize = 13, TextColor3 = T.Turq, Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 1, -15), TextXAlignment = Enum.TextXAlignment.Center })
	local specialStroke = C.stroke(specialHit, T.CardStroke, 2)

	-- ===== Combat (10) =====
	local fightPill = new("Frame", { Name = "Stage", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(340, 48), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.04 }, fightLayer)
	C.corner(fightPill, 16)
	local fightStroke = C.stroke(fightPill, T.Turq, 2.5, 0.15)
	local fightText = C.text(fightPill, { TextSize = 18, FontFace = T.FontHeavy, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -88, 1, -10), Position = UDim2.fromOffset(12, 5) })
	local timerLabel = C.text(fightPill, { Text = "", TextSize = 19, FontFace = T.FontHeavy, TextColor3 = T.Yellow, TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromOffset(62, 36), Position = UDim2.new(1, -68, 0, 6), Visible = false })
	local gauge = new("Frame", { Name = "Gauge", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(400, 108), BackgroundColor3 = T.Navy, BackgroundTransparency = 0.04 }, fightLayer)
	C.corner(gauge, 18)
	C.stroke(gauge, T.CardStroke, 2, 0.2)
	C.text(gauge, { Text = "TENSION  •  ZONE VERTE", TextSize = 13, TextColor3 = T.Muted, Position = UDim2.fromOffset(22, 5), Size = UDim2.new(1, -44, 0, 17) })
	local track = new("Frame", { Name = "Tension", Position = UDim2.fromOffset(22, 26), Size = UDim2.new(1, -44, 0, 25), BackgroundColor3 = T.Tab }, gauge)
	C.corner(track, 8)
	local zoneFrame = new("Frame", { Size = UDim2.fromScale(Config.Zone.Max - Config.Zone.Min, 1), Position = UDim2.fromScale(Config.Zone.Min, 0), BackgroundColor3 = T.Green, BorderSizePixel = 0 }, track)
	local redEnd = new("Frame", { Size = UDim2.fromScale(0.08, 1), Position = UDim2.fromScale(0.92, 0), BackgroundColor3 = T.Red, BorderSizePixel = 0 }, track)
	C.corner(redEnd, 6)
	local needle = new("Frame", { Size = UDim2.new(0, 6, 1, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = T.White, BorderSizePixel = 0, ZIndex = 3 }, track)
	C.corner(needle, 3)
	C.text(gauge, { Text = "CAPTURE", TextSize = 13, TextColor3 = T.Muted, Position = UDim2.fromOffset(22, 62), Size = UDim2.fromOffset(120, 17) })
	local progTrack = new("Frame", { Name = "Progress", Position = UDim2.fromOffset(22, 84), Size = UDim2.new(1, -110, 0, 10), BackgroundColor3 = T.Tab }, gauge)
	C.corner(progTrack)
	local progFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Yellow, BorderSizePixel = 0 }, progTrack)
	C.corner(progFill)
	local progLabel = C.text(gauge, { Text = "0 %", TextSize = 19, TextColor3 = T.Yellow, FontFace = T.FontHeavy, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -22, 0, 71), Size = UDim2.fromOffset(70, 26) })
	layout.abandon = C.button(fightLayer, { name = "Abandon", text = "Abandonner", textSize = 18, style = "navy", size = UDim2.fromOffset(170, 44), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(1, -140, 1, -250), onClick = function() AbandonRemote:FireServer() end })
	C.stroke(layout.abandon.Hit, T.CardStroke, 2)
	local pullHolder, pullHit = C.button(fightLayer, { name = "Pull", text = "TIRER", textSize = 28, style = "orange", radius = 999, size = UDim2.fromOffset(118, 118), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(1, -140, 1, -146) })
	pullHit.Label.TextWrapped, pullHit.Label.TextScaled, pullHit.Label.TextSize = false, false, 30
	C.stroke(pullHit, Color3.fromRGB(255, 226, 140), 3)
	layout.gauge, layout.pull = gauge, pullHolder
	pullHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then HoldRemote:FireServer(true) end
	end)
	pullHit.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then HoldRemote:FireServer(false) end
	end)

	-- ===== Fenetres =====
	local function selectFirst(container)
		if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then return end
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("GuiButton") and d.Selectable and d.Visible then
				GuiService.SelectedObject = d
				return
			end
		end
	end
	local windows = {}
	local function show(name)
		setSprint(false)
		if st.window ~= name then Sfx.play("open") end
		for n, w in pairs(windows) do
			if n ~= name and w.box.Visible then w.box.Visible = false end
		end
		st.window = name
		A.open(windows[name].box, dim)
		if name == "menu" then
			local box = windows.menu.box
			box.Position = UDim2.new(1, 40, 0.5, 0)
			A.tween(box, { Position = UDim2.new(1, -92, 0.5, 0) }, 0.24, Enum.EasingStyle.Quart)
		end
		Markers.suspended = true
		task.defer(selectFirst, windows[name].box)
	end
	function closeWindows()
		if st.window then Sfx.play("close") end
		if st.window and windows[st.window] then A.close(windows[st.window].box, dim) end
		st.window, st.screen = nil, nil
		Markers.suspended = st.busy
		GuiService.SelectedObject = nil
	end
	dim.Activated:Connect(function() closeWindows() end)

	-- Menu (02)
	local menuWin = C.window(winLayer, { name = "Menu", title = "Menu de bord", icon = "Poisson", size = Vector2.new(470, 450), onClose = function() closeWindows() end })
	windows.menu = menuWin
	layout.menu = menuWin.box
	menuWin.box.AnchorPoint = Vector2.new(1, 0.5)
	menuWin.box.Position = UDim2.new(1, -92, 0.5, 0)
	menuWin.title.Size = UDim2.new(1, -150, 0, 40)
	menuWin.info.Visible = false
	new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -7, 0.25, -7), CellPadding = UDim2.fromOffset(10, 9), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 3 }, menuWin.body)
	local menuDots = {}
	local function travel(dest)
		req("travel", dest)
		closeWindows()
	end
	local observeStart -- definie plus bas
	local MENU = {
		{ "Inventaire", "Plans", "Inventaire" }, { "HumanDex", "HumanDex", "HumanDex" }, { "Boutique", "Boutique", "Boutique" },
		{ "Civilisation", "Civilisation", "Civilisation" }, { "Missions", "Peche", "Missions" }, { "Ville", "Ville", "Habitants" },
		{ "Exploration", "Exploration", "Exploration" }, { "Peche", "Peche", "Pêche" },
		{ "MaVille", "MaVille", "Ma ville" }, { "Plage", "Plage", "Plage" }, { "Carte", "Carte", "Carte" }, { "Observer", "Observer", "Observer" },
	}
	for i, m in ipairs(MENU) do
		local id = m[1]
		local _, hit = C.button(menuWin.body, { name = id, style = "card", radius = 16, order = i, onClick = function()
			if Screens[id] then
				openScreen(id)
			elseif id == "MaVille" then
				travel("city")
			elseif id == "Plage" then
				travel("Start")
			elseif id == "Carte" then
				openMap()
			elseif id == "Observer" then
				observeStart()
			end
		end })
		local stroke = C.stroke(hit, T.CardStroke, 2)
		local function lit(on) A.tween(stroke, { Color = on and T.Turq or T.CardStroke }, 0.12) end
		hit.MouseEnter:Connect(function() lit(true) end)
		hit.MouseLeave:Connect(function() lit(false) end)
		hit.SelectionGained:Connect(function() lit(true) end)
		hit.SelectionLost:Connect(function() lit(false) end)
		C.icon(hit, m[2], { Size = UDim2.new(0.62, 0, 0.62, 0), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8) })
		new("UIAspectRatioConstraint", { AspectRatio = 1 }, hit.Icon)
		C.text(hit, { Text = m[3], TextSize = 18, FontFace = T.FontHeavy, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -10, 0, 24), Position = UDim2.new(0, 5, 1, -32) })
		menuDots[id] = C.dot(hit)
	end
	function openMenu()
		ObserveCam.stop()
		show("menu")
	end

	-- Selecteur d'appat (03)
	local baitWin = C.window(winLayer, { name = "Baits", title = "Choisir un appât", icon = "Peche", size = Vector2.new(808, 430), onBack = function() openMenu() end, onClose = function() closeWindows() end })
	windows.bait = baitWin
	layout.bait = baitWin.box
	local baitGrid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -58) }, baitWin.body)
	layout.baitGrid = new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -10, 0.5, -7), CellPadding = UDim2.fromOffset(14, 14), SortOrder = Enum.SortOrder.LayoutOrder }, baitGrid)
	local baitFooter = C.text(baitWin.body, { Text = "Un appât verrouillé indique le bâtiment à ouvrir.", TextSize = 15, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(1, -440, 0, 34) })
	C.button(baitWin.body, { text = "Appâts spéciaux", textSize = 17, style = "turq", size = UDim2.fromOffset(212, 40), anchor = Vector2.new(1, 1), pos = UDim2.new(1, 0, 1, -4), onClick = function() openScreen("Peche", "Appâts spéciaux") end })
	local unequipHolder = C.button(baitWin.body, { text = "Retirer le spécial", textSize = 15, style = "red", size = UDim2.fromOffset(190, 40), anchor = Vector2.new(1, 1), pos = UDim2.new(1, -224, 1, -4), onClick = function() req("equipSpecial", false) end })
	local function renderBaits()
		for _, c in ipairs(baitGrid:GetChildren()) do
			if not c:IsA("UIGridLayout") then c:Destroy() end
		end
		local p = st.profile
		local current = p and not p.special and p.bait
		for i, name in ipairs(Config.BaitOrder) do
			local open = not p or p.baits[name] ~= false
			local job
			for _, j in ipairs(Config.JobOrder) do
				if Config.Jobs[j].Bait == name then job = j end
			end
			local equipped = name == current
			C.card(baitGrid, {
				name = name, order = i, icon = I.Bait[name], iconSize = 70, title = Config.Baits[name].Label, sub = job and Config.Jobs[job].Label or "",
				status = equipped and "Équipé" or (open and "Équiper" or "Verrouillé"), statusColor = equipped and T.Yellow or (open and T.Turq or T.White),
				statusIcon = not open and "Cadenas" or nil, strokeColor = equipped and T.Yellow or nil,
				onClick = function()
					if open then
						BaitRemote:FireServer(name)
					else
						local b = Catalog.building(Config.Baits[name].Unlock)
						baitFooter.Text = ("Ouvre le bâtiment %s pour débloquer %s."):format(b and b.Label or "?", Config.Baits[name].Label)
					end
				end,
			})
		end
		local special = p and p.special and FC.Consumables[p.special]
		unequipHolder.Visible = special ~= nil
		baitFooter.Size = UDim2.new(1, special and -440 or -230, 0, 34)
	end
	function openBait()
		baitFooter.Text = "Un appât verrouillé indique le bâtiment à ouvrir."
		renderBaits()
		show("bait")
	end

	-- Sous-menus (04-09)
	local subWin = C.window(winLayer, { name = "Screen", title = "", icon = "Peche", size = Vector2.new(808, 452), onBack = function() openMenu() end, onClose = function() closeWindows() end })
	windows.sub = subWin
	layout.screen = subWin.box
	local tabRow = new("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40) }, subWin.body)
	local list = new("ScrollingFrame", {
		Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 4, 1, -52),
		ScrollBarThickness = 6, ScrollBarImageColor3 = T.Turq, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
	}, subWin.body)
	new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2) }, list)

	local renderScreen
	local ui = {}
	ui.top=function() renderScreen(false) end
	ui.panel=function(h)
		return new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-8,0,h),LayoutOrder=C.nextOrder(list)},list)
	end
	ui.req = req
	ui.openBait = function() openBait() end
	ui.openScreen = function(id, tab) openScreen(id, tab) end
	ui.equipBait = function(id) BaitRemote:FireServer(id) end
	ui.openMap = function(id) openMap(id) end
	ui.travel = travel
	ui.redraw = function() renderScreen(true) end
	ui.row = function(o) return C.row(list, o) end
	ui.note = function(text, h, color) return C.note(list, text, h, color) end
	ui.grid = function(cols, h) return C.grid(list, layout.portrait and math.min(cols, 2) or cols, h) end
	ui.stats = function(entries) return C.statStrip(list, entries, layout.portrait and 3 or #entries) end
	ui.card = function(grid, o) return C.card(grid, o) end
	ui.distanceToCity = function()
		local p, r = plotPos(), root3()
		if not p then return nil end
		return r and math.floor(Vector3.new(p.X - r.Position.X, 0, p.Z - r.Position.Z).Magnitude) or 0
	end
	ui.track = function(label, pos)
		st.destination = { id = "Site", label = label, pos = pos }
		showToast("Destination : " .. label .. " (suis la boussole)")
		closeWindows()
	end
	ui.setDestination = function(id)
		local sp = Biomes.Regions[id].Spots[2]
		st.destination = { id = id, label = Biomes.Regions[id].Label, pos = Vector3.new(sp.X, O.Surface, sp.Z) }
		showToast("Destination : " .. Biomes.Regions[id].Label .. " (suis la boussole)")
		closeWindows()
	end
	ui.chips = function(kinds, labelOf, isOn, onClick)
		local r = new("Frame", { Name = "Chips", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 34), LayoutOrder = C.nextOrder(list) }, list)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, r)
		for i, kind in ipairs(kinds) do
			local holder = C.button(r, { text = labelOf(kind), textSize = 14, style = isOn(kind) and "yellow" or "card", order = i, size = UDim2.new(1 / #kinds, -7, 1, -4), onClick = function() onClick(kind) end })
			C.stroke(holder.Hit, T.CardStroke, 1.5)
		end
	end

	function renderScreen(keepScroll)
		local def = Screens[st.screen]
		local p = st.profile
		if not def then return end
		list.UIListLayout.Padding=UDim.new(0,st.screen=="Parametres" and 6 or 10)
		local keep = keepScroll and list.CanvasPosition or Vector2.zero
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		list:SetAttribute("N", 0)
		subWin.title.Text = def.title
		I.apply(subWin.icon, def.icon)
		if def.icon == "Gear" then
			subWin.icon.ImageTransparency = 1
			if not subWin.icon:FindFirstChild("Gear") then C.gear(subWin.icon) end
		else
			subWin.icon.ImageTransparency = 0
			local gear = subWin.icon:FindFirstChild("Gear")
			if gear then gear:Destroy() end
		end
		if not p then
			subWin.info.Text = ""
			C.note(list, "Chargement…")
			return
		end
		subWin.info.Text = def.info(p)
		local tabs = def.tabs(p)
		local valid = false
		for _, t in ipairs(tabs) do
			if t.key == st.tab then valid = true end
		end
		if not valid then st.tab = tabs[1].key end
		C.tabs(tabRow, tabs, st.tab, function(key)
			if st.screen == "Exploration" and key == "Carte" then
				openMap()
				return
			end
			st.tab = key
			renderScreen(false)
		end)
		def.render(st.tab, p, ui)
		task.defer(function() list.CanvasPosition = keep end)
	end
	function openScreen(id, tab)
		showCapture(nil)
		if id=="HumanDex" and not (st.screen=="HumanDex" and tab=="Album") then Album.request(ui) end
		st.screen = id
		if tab then st.tab = tab elseif st.lastScreen ~= id then st.tab = nil end
		st.lastScreen = id
		renderScreen(false)
		show("sub")
	end
	layout.redraw = renderScreen

	-- ===== Carte (Exploration > Carte, bouton Carte, touche M) =====
	local mapWin = C.window(winLayer, { name = "Map", title = "Carte de l'océan", icon = "Carte", size = Vector2.new(860, 480), onBack = function() openMenu() end, onClose = function() closeWindows() end })
	windows.map = mapWin
	layout.map = mapWin.box
	mapWin.info.Text = "Touche une région ou ta ville"
	local W, Hh = O.MaxX - O.MinX, O.MaxZ - O.MinZ
	local sea = new("Frame", { Name = "Sea", Size = UDim2.new(0.62, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(26, 104, 150) }, mapWin.body)
	C.corner(sea, 14)
	C.stroke(sea, T.CardStroke, 2)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(28, 101, 135), Color3.fromRGB(9, 55, 85)), Rotation = 35 }, sea)
	for i = 1, 7 do
		new("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromScale(0, i / 8),
			BackgroundColor3 = T.Turq, BackgroundTransparency = 0.88 }, sea)
		new("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromScale(i / 8, 0),
			BackgroundColor3 = T.Turq, BackgroundTransparency = 0.88 }, sea)
	end
	local info = new("Frame", { Name = "Info", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.36, 0, 1, 0), BackgroundColor3 = T.Card }, mapWin.body)
	C.corner(info, 14)
	C.stroke(info, T.CardStroke, 1.5)
	local infoIcon = C.icon(info, "Carte", { Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(14, 14) })
	local infoTitle = C.text(info, { TextSize = 19, FontFace = T.FontHeavy, Position = UDim2.fromOffset(76, 16), Size = UDim2.new(1, -88, 0, 48), Text = "Carte" })
	local infoText = C.text(info, { TextSize = 15, TextColor3 = T.Muted, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(14, 78), Size = UDim2.new(1, -28, 1, -190), Text = "Touche une région ou ta ville sur la carte." })
	local destHolder = C.button(info, { text = "Destination", textSize = 17, style = "yellow", size = UDim2.new(1, -28, 0, 42), anchor = Vector2.new(0.5, 1), pos = UDim2.new(0.5, 0, 1, -66) })
	local travelHolder = C.button(info, { text = "Voyager", textSize = 17, style = "turq", size = UDim2.new(1, -28, 0, 42), anchor = Vector2.new(0.5, 1), pos = UDim2.new(0.5, 0, 1, -14) })
	local function toMap(pos)
		return UDim2.fromScale((pos.X - O.MinX) / W, (pos.Z - O.MinZ) / Hh)
	end
	local regionCells, plotCells, siteCells = {}, {}, {}
	local refreshMap
	-- halos de biome, courants fleches et lieux remarquables
	for _, id in ipairs(Biomes.Order) do
		local r = Biomes.Regions[id]
		for ring = 1, 3 do
			local glow = new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(r.Center), BackgroundColor3 = r.Color,
				BackgroundTransparency = 0.93 - ring * 0.025, Size = UDim2.fromScale((r.Size.X + 330 - ring * 80) / W, (r.Size.Z + 330 - ring * 80) / Hh) }, sea)
			C.corner(glow, 999)
		end
	end
	local arrows = {}
	local function drawRoutes()
		local size = sea.AbsoluteSize
		if size.X < 50 then return end
		for _, a in ipairs(arrows) do a.line:Destroy() end
		table.clear(arrows)
		for _, route in ipairs(Atlas.routes) do
			local a = Vector2.new((route[2].X - O.MinX) / W * size.X, (route[2].Z - O.MinZ) / Hh * size.Y)
			local b = Vector2.new((route[3].X - O.MinX) / W * size.X, (route[3].Z - O.MinZ) / Hh * size.Y)
			local d, mid = b - a, (a + b) / 2
			local scale = root:FindFirstChildOfClass("UIScale")
			local k = 1 / (scale and scale.Scale or 1)
			local vertical = d.Magnitude < 6
			local line = new("Frame", { Name = "Courant", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(mid.X / size.X, mid.Y / size.Y), Size = UDim2.fromOffset(vertical and 14 or d.Magnitude * k, vertical and 14 or 2),
				Rotation = vertical and 0 or math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = T.Turq, BackgroundTransparency = vertical and 0.85 or 0.62, ZIndex = 2 }, sea)
			if vertical then C.corner(line) C.stroke(line, T.Turq, 1.5, 0.3) end
			local tip = C.text(line, { Text = vertical and (route[1] == "Vortex" and "@" or route[3].Y > route[2].Y and "▲" or "▼") or "»", TextSize = 16, TextColor3 = T.Turq, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), ZIndex = 3 })
			table.insert(arrows, { line = line, tip = tip, speed = route[5], still = vertical })
		end
	end
	for i, site in ipairs(Atlas.sites) do
		local cell = new("TextButton", { Name = "Site" .. i, Text = "?", TextSize = 12, FontFace = T.FontHeavy, TextColor3 = T.White, AutoButtonColor = false, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(site.p), Rotation = 45, BackgroundColor3 = T.Card, BackgroundTransparency = 0.35, ZIndex = 4 }, sea)
		C.corner(cell, 4)
		cell.Activated:Connect(function() st.mapSelected = "site" .. i refreshMap() end)
		siteCells[i] = { cell = cell, stroke = C.stroke(cell, T.CardStroke, 1.5) }
	end
	RunService.Heartbeat:Connect(function()
		if st.window ~= "map" or Preferences.reduced then return end
		local t = os.clock()
		for _, a in ipairs(arrows) do
			if not a.still then a.tip.Position = UDim2.fromScale((t * a.speed * 0.022) % 1, 0.5) end
		end
	end)
	for _, id in ipairs(Biomes.Order) do
		local r = Biomes.Regions[id]
		local cell = new("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = UDim2.fromScale(r.Size.X / W, r.Size.Z / Hh), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(r.Center), BackgroundColor3 = r.Color, ZIndex = 3 }, sea)
		C.corner(cell, 8)
		local stroke = C.stroke(cell, T.Yellow, 3)
		local tag = C.text(cell, { TextSize = 13, FontFace = T.FontHeavy, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(3, 0, 0, 18), Position = UDim2.new(-1, 0, 1, 2), ZIndex = 4, TextStrokeTransparency = 0.3 })
		cell.Activated:Connect(function()
			st.mapSelected = id
			refreshMap()
		end)
		for _, sp in ipairs(r.Spots) do
			local d = new("Frame", { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(sp), BackgroundColor3 = T.Orange, ZIndex = 4 }, sea)
			C.corner(d)
		end
		regionCells[id] = { cell = cell, tag = tag, stroke = stroke }
	end
	for i, pos in ipairs(Config.Plots) do
		local cell = new("TextButton", { Name = "Plot" .. i, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5), Position = toMap(pos), BackgroundColor3 = Color3.fromRGB(170, 220, 240), ZIndex = 3 }, sea)
		C.corner(cell)
		cell.Activated:Connect(function()
			st.mapSelected = "City"
			refreshMap()
		end)
		plotCells[i] = cell
	end
	local meDot = new("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = T.Orange, ZIndex = 6 }, sea)
	C.corner(meDot)
	C.stroke(meDot, T.White, 2)
	local destDot = new("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 5, Visible = false }, sea)
	C.stroke(destDot, T.Red, 3)
	C.corner(destDot)
	local function cityDestination()
		local p = plotPos()
		return p and { id = "City", label = "Ma ville", pos = p + Vector3.new(0, 40, Config.TerrariumRadius + 18) }
	end
	function refreshMap()
		for id, c in pairs(regionCells) do
			local r, ri = Biomes.Regions[id], regionInfo(id)
			local known = ri and ri.Discovered
			c.cell.BackgroundColor3 = known and r.Color or Color3.fromRGB(80, 96, 112)
			c.stroke.Enabled = st.mapSelected == id
			c.tag.Text = known and (r.Short .. " • " .. (ri.Completion or 0) .. " %") or "???"
		end
		local myPlot = plotPos()
		for i, cell in ipairs(plotCells) do
			local mine = myPlot and math.abs(Config.Plots[i].X - myPlot.X) < 1 and math.abs(Config.Plots[i].Z - myPlot.Z) < 1
			cell.BackgroundColor3 = mine and T.Yellow or Color3.fromRGB(170, 220, 240)
			cell.Size = mine and UDim2.fromOffset(15, 15) or UDim2.fromOffset(10, 10)
		end
		destHolder.Visible, travelHolder.Visible = false, false
		local sel = st.mapSelected
		local ex = st.profile and st.profile.explore
		local foundSites = 0
		for i, v in ipairs(siteCells) do
			local known = ex and ex.Places and ex.Places[Atlas.sites[i].name]
			if known then foundSites += 1 end
			v.cell.BackgroundColor3 = known and T.Yellow or T.Card
			v.cell.BackgroundTransparency = known and 0 or 0.45
			v.cell.Text = known and "" or "?"
			v.cell.Rotation = known and 45 or 0
			v.stroke.Color = sel == "site" .. i and T.White or known and T.Orange or T.CardStroke
			v.stroke.Thickness = sel == "site" .. i and 3 or 1.5
		end
		mapWin.info.Text = layout.portrait and ("%d / %d lieux"):format(foundSites, #siteCells) or ("Lieux %d / %d   •   » courants   ◆ lieux   ● terrariums"):format(foundSites, #siteCells)
		local siteIndex = type(sel) == "string" and tonumber(sel:match("^site(%d+)$"))
		if siteIndex then
			local site = Atlas.sites[siteIndex]
			local known = ex and ex.Places and ex.Places[site.name]
			I.apply(infoIcon, "Exploration")
			infoTitle.Text = known and site.name or "Lieu inconnu"
			infoText.Text = known and ("%s\nExploré le %s"):format(Biomes.Regions[site.region].Label, os.date("!%d/%m/%Y", known)) or "Quelque chose repose ici…\nNage jusqu'à ce point pour l'inscrire à ton carnet."
			destHolder.Visible = true
			return
		end
		if sel == "City" then
			I.apply(infoIcon, "MaVille")
			infoTitle.Text = "Ma ville"
			infoText.Text = "Ton terrarium sur le fond de l'océan." .. (myPlot and "" or "\nAucune parcelle libre sur ce serveur.")
			destHolder.Visible, travelHolder.Visible = myPlot ~= nil, myPlot ~= nil
			C.setStyle(travelHolder, "turq")
		elseif sel then
			local r, ri = Biomes.Regions[sel], regionInfo(sel)
			I.apply(infoIcon, sel == "Start" and "Plage" or "Carte")
			if ri and ri.Discovered then
				infoTitle.Text = r.Label
				infoText.Text = ("Complétée à %d %%\n%s\n%s"):format(ri.Completion, r.Text, ri.CanFish and ("<font color='" .. T.Hex.Green .. "'>Pêche ouverte</font>") or ("<font color='" .. T.Hex.Red .. "'>Pêche verrouillée : " .. ri.Conditions .. "</font>"))
			else
				infoTitle.Text = "Région inconnue"
				infoText.Text = "Nage jusqu'à elle pour la découvrir.\nPêche : " .. (ri and ri.Conditions or "")
			end
			destHolder.Visible, travelHolder.Visible = true, true
			C.setStyle(travelHolder, (ri and ri.CanTravel) and "turq" or "grey")
		else
			I.apply(infoIcon, "Carte")
			infoTitle.Text = "Carte"
			infoText.Text = "Touche une région ou ta ville sur la carte."
		end
	end
	destHolder.Hit.Activated:Connect(function()
		local siteIndex = type(st.mapSelected) == "string" and tonumber(st.mapSelected:match("^site(%d+)$"))
		if siteIndex then
			local site = Atlas.sites[siteIndex]
			local known = st.profile and st.profile.explore and st.profile.explore.Places[site.name]
			st.destination = { id = "Site", label = known and site.name or "Lieu inconnu", pos = site.p }
		elseif st.mapSelected == "City" then
			st.destination = cityDestination()
		elseif st.mapSelected then
			local sp = Biomes.Regions[st.mapSelected].Spots[2]
			st.destination = { id = st.mapSelected, label = Biomes.Regions[st.mapSelected].Label, pos = Vector3.new(sp.X, O.Surface, sp.Z) }
		end
		refreshMap()
	end)
	travelHolder.Hit.Activated:Connect(function()
		if not st.mapSelected then return end
		travel(st.mapSelected == "City" and "city" or st.mapSelected)
	end)
	function openMap(id)
		if id then st.mapSelected = id end
		refreshMap()
		show("map")
		task.defer(drawRoutes)
	end

	if RunService:IsStudio() then -- crochet de test : ouvrir un ecran sans cliquer
		local me = game:GetService("Players").LocalPlayer
		me:GetAttributeChangedSignal("FAHOpen"):Connect(function()
			local v = me:GetAttribute("FAHOpen")
			if type(v) ~= "string" then return end
			local id, tab, extra = table.unpack(v:split("|"))
			if id == "Close" then closeWindows() elseif id == "Map" then openMap(tab)
			else
				if tab == "Fiches" then Explorer.region = extra elseif tab == "Carnet" then Explorer.book = extra or "Animals" elseif tab == "Variantes" then Explorer.pick = extra and extra:gsub("/", "|") or nil end
				openScreen(id, tab)
			end
		end)
	end

	-- ===== Observation de la ville =====
	local obsBar = new("Frame", { Name = "ObserveBar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(470, 46), BackgroundTransparency = 1, Visible = false }, root)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, obsBar)
	local function obsButton(text, order, w, style, fn)
		local holder = C.button(obsBar, { text = text, textSize = 17, style = style or "navy", order = order, size = UDim2.fromOffset(w, 44), onClick = fn })
		C.stroke(holder.Hit, T.CardStroke, 2)
	end
	obsButton("Gauche", 1, 90, nil, function() ObserveCam.rotate(-30) end)
	obsButton("Droite", 2, 90, nil, function() ObserveCam.rotate(30) end)
	obsButton("+", 3, 54, nil, function() ObserveCam.zoom(-12) end)
	obsButton("−", 4, 54, nil, function() ObserveCam.zoom(12) end)
	obsButton("Nager", 5, 130, "yellow", function() ObserveCam.stop() end)

	local applyMode -- visibilite du HUD selon combat / observation
	function observeStart()
		if st.busy then return end
		if not plotPos() then
			showToast("Aucune parcelle libre : pas de ville à observer sur ce serveur.")
			return
		end
		closeWindows()
		ObserveCam.start(plotPos, function() applyMode() end)
	end

	-- ===== P5.3 : sas des bulles. Le poisson qui passe la porte d'un terrarium entre en vue interieure ;
	-- "Nager" (ou B) le fait ressortir par le sas avec une courte animation. Tout est local au client.
	local TD = require(shared:WaitForChild("TerrariumData"))
	local TweenService = game:GetService("TweenService")
	local gate = TD.Layout.Gate
	local function gateV(c, t) return c + Vector3.new(t[1], t[2], t[3]) end
	local gateVisit, gateArmed, gateAcc = nil, true, 0
	local function setFishHidden(hidden)
		local char = player.Character
		if not char then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = hidden and 1 or 0 end
		end
	end
	local function gateExit()
		local v = gateVisit
		gateVisit, gateArmed = nil, false
		local root = root3()
		if not v or not root then return end
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		local dir = Vector3.new(1, 0, 0) -- le sas regarde vers +X
		root.CFrame = CFrame.lookAt(v.door, v.door + dir)
		setFishHidden(false)
		local info = TweenInfo.new(Preferences.camera and 1.2 or .01, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		TweenService:Create(cam, info, { CFrame = CFrame.lookAt(v.outside - dir * 20 + Vector3.new(0, 7, 0), v.outside + dir * 10) }):Play()
		local tw = TweenService:Create(root, info, { CFrame = CFrame.lookAt(v.outside, v.outside + dir) })
		tw:Play()
		tw.Completed:Wait()
		root.Anchored = false
		cam.CameraType = Enum.CameraType.Custom
	end
	local function gateEnter(c)
		local root = root3()
		if not root then return end
		closeWindows()
		local door, outside = gateV(c, gate.Door), gateV(c, gate.Outside)
		gateVisit = { center = c, door = door, outside = outside }
		root.Anchored = true
		-- le poisson file dans le tube jusqu'a la membrane, puis la camera plonge dans la ville
		local tw = TweenService:Create(root, TweenInfo.new(Preferences.camera and 0.6 or .01, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { CFrame = CFrame.lookAt(door, door - Vector3.new(1, 0, 0)) })
		tw:Play()
		tw.Completed:Wait()
		setFishHidden(true)
		ObserveCam.setYaw(90)
		ObserveCam.start(function() return gateVisit and gateVisit.center end, function(on)
			applyMode()
			if not on then task.spawn(gateExit) end
		end, workspace.CurrentCamera.CFrame)
		if not ObserveCam.isOn() then -- refus (deja en observation) : on rend la main
			gateVisit = nil
			setFishHidden(false)
			root.Anchored = false
		end
	end
	RunService.Heartbeat:Connect(function(dt)
		gateAcc += dt
		if gateAcc < 0.15 then return end
		gateAcc = 0
		local root = root3()
		if not root or gateVisit or ObserveCam.isOn() or st.busy then return end
		local nearest, nd = nil, math.huge
		for _, c in ipairs(Config.Plots) do
			local d = (root.Position - gateV(c, gate.Door)).Magnitude
			if d < nd then nearest, nd = c, d end
		end
		if nd > 28 then gateArmed = true end -- il faut s'eloigner de la porte avant de pouvoir y rentrer a nouveau
		if gateArmed and nd < 8 and nearest then task.spawn(gateEnter, nearest) end
	end)

	function applyMode()
		local obs = ObserveCam.isOn()
		local busy = st.busy
		hud.Visible = not busy and not obs
		fightLayer.Visible = busy
		obsBar.Visible = obs and not busy
		gauge.Visible = st.fight
		pullHolder.Visible = st.fight
		timerLabel.Visible = st.fight
		Markers.suspended = obs or busy or st.window ~= nil
	end

	require(script.Parent.CitySight).start(root,obsBar,st,plotPos,function(c)
		closeWindows()
		ObserveCam.start(function() return c end,function() applyMode() end)
	end,function(house)
		ObserveCam.stop()
		openScreen(house and "Ville" or "Civilisation",house and "Habitants" or "Bâtiments")
	end)

	-- ===== Donnees du profil =====
	local lastCoins, lastLevel
	local function updateDots(p)
		local civReady = false
		for _, j in ipairs(p.civ and p.civ.Crafts or {}) do
			if j.Left <= 0 then civReady = true end
		end
		for _, e in ipairs(p.civ and p.civ.Events or {}) do
			if e.Repair then civReady = true end
		end
		local villeReady = (p.reserve or 0) > 0 and (p.installed or 0) < (p.slots or 0)
		local flags = { Civilisation = civReady, Ville = villeReady, MaVille = villeReady }
		local any = false
		for id, dot in pairs(menuDots) do
			local on = flags[id] == true
			if on and not dot.Visible then A.pop(dot, 1.6) end
			dot.Visible = on
			any = any or on
		end
		if any and not menuDot.Visible then A.pop(menuDot, 1.6) end
		menuDot.Visible = any
	end
	local function updateBait(p)
		local special
		for _, cdef in ipairs(p.consumables or {}) do
			if cdef.Id == p.special then special = cdef end
		end
		for name, slot in pairs(baitSlots) do
			local locked = p.baits and p.baits[name] == false
			local equipped = not special and name == (p.bait or "Pizza")
			slot.lock.Visible = locked
			slot.icon.ImageTransparency = locked and 0.52 or 0
			slot.stroke.Color = equipped and T.Yellow or T.CardStroke
			slot.stroke.Thickness = equipped and 3.5 or 2
			C.setStyle(slot.holder, equipped and "navy" or "card")
			if slot.wasLocked and not locked then A.pop(slot.holder, 1.16) end
			slot.wasLocked = locked
		end
		specialStroke.Color = special and T.Turq or T.CardStroke
		specialStroke.Thickness = special and 3.5 or 2
		specialCount.Text = special and ("×" .. special.Count) or "+"
	end
	local function setCoins(n)
		if lastCoins and n ~= lastCoins then
			A.count(coinLabel, lastCoins, n, coinsFormat)
			A.pop(coinLabel, n > lastCoins and 1.25 or 0.9)
			if n > lastCoins then
				local plus = C.text(toastLayer, { Text = "+" .. (n - lastCoins), TextSize = 20, FontFace = T.FontHeavy, TextColor3 = T.Yellow, TextStrokeTransparency = 0.4, TextStrokeColor3 = T.Navy,
					Position = UDim2.fromOffset(107, 78), Size = UDim2.fromOffset(90, 26), TextXAlignment = Enum.TextXAlignment.Right })
				plus.TextStrokeColor3 = T.Navy
				A.tween(plus, { Position = UDim2.fromOffset(107, 102), TextTransparency = 1, TextStrokeTransparency = 1 }, 0.25, Enum.EasingStyle.Quad).Completed:Connect(function()
					task.wait(0.6)
					plus:Destroy()
				end)
			end
		else
			coinLabel.Text = coinsFormat(n)
		end
		lastCoins = n
	end
	local function setProfile(p)
		st.profile = p
		Preferences.load(p.preferences or {})
		player:SetAttribute("PrivateVitrine",game.HttpService:JSONEncode(p.display or {}))
		player:SetAttribute("MyPlot",plotPos())
		setCoins(p.coins)
		local f = p.fisher or { Level = p.fisherLevel or 1, XP = 0, Next = 1 }
		levelLabel.Text = "Niv. " .. f.Level
		A.tween(xpFill, { Size = UDim2.fromScale(math.clamp(f.XP / math.max(1, f.Next), 0, 1), 1) }, 0.25)
		if lastLevel and f.Level > lastLevel then showLevelUp(f.Level) end
		lastLevel = f.Level
		menuWin.info.Text = ("Ville %d/%d • Réserve %d"):format(p.installed, p.slots, p.reserve)
		updateBait(p)
		updateDots(p)
		if st.window == "sub" then renderScreen(true) end
		if st.window == "bait" then renderBaits() end
		if st.window == "map" then refreshMap() end
	end

	-- ===== Etats du serveur =====
	local BUSY = { approach = true, examine = true, tension = true }
	StateRemote.OnClientEvent:Connect(function(s)
		if s.phase=="album" or s.phase=="private" then
			Album.receive(s)
			if st.window=="sub" and st.screen=="HumanDex" then renderScreen(false) end
			return
		elseif s.phase == "captureCard" then
			showCapture(s)
			if st.screen=="HumanDex" then Album.request(ui) end
			return
		elseif s.phase == "profile" then
			setProfile(s)
			return
		elseif s.phase == "settle" then
			if st.profile then
				st.profile.civ=s.civ
				updateDots(st.profile)
				if st.window=="sub" and st.screen=="Civilisation" then renderScreen(true) end
			end
			return
		elseif s.phase == "coins" then
			if st.profile then
				st.profile.coins, st.profile.rate = s.coins, s.rate
				if st.window == "sub" and st.screen == "Boutique" then subWin.info.Text = Screens.Boutique.info(st.profile) end
			end
			setCoins(s.coins)
			return
		elseif s.phase == "sight" then
			Sfx.play(s.kind == "place" and "place" or "animal")
			return
		elseif s.phase == "region" then
			local r = Biomes.Regions[s.id]
			if r and Explorer.hasSheet(s.id) then
				arrival(toastLayer, s.id, function(id) Explorer.region = id openScreen("Exploration", "Fiches") end)
			elseif r then
				local up = r.Label:upper():gsub("é", "É"):gsub("è", "È"):gsub("ê", "Ê"):gsub("à", "À"):gsub("ô", "Ô"):gsub("ç", "Ç")
				showBanner(up)
			end
			return
		elseif s.phase == "face" then
			return
		end
		local wasBusy = st.busy
		st.busy = BUSY[s.phase] == true
		st.fight = s.phase == "tension"
		if st.busy and not wasBusy then
			showCapture(nil)
			closeWindows()
			ObserveCam.stop()
			setSprint(false)
		end
		applyMode()
		if s.phase == "approach" then
			fightText.Text, fightText.TextColor3, fightStroke.Color = "L'humain s'approche de l'appât…", T.White, T.CardStroke
		elseif s.phase == "examine" then
			fightText.Text, fightText.TextColor3, fightStroke.Color = "Il examine l'appât…", T.White, T.CardStroke
		elseif st.fight then
			local left = ("%d s"):format(math.ceil(math.max(0, s.left or 0)))
			timerLabel.Text = left
			local text, color = "Combat", T.White
			if s.surge then
				text, color = "Il accélère ! Relâche", T.Red
			elseif s.surgeWarn then
				text, color = "Attention : relâche maintenant", T.Orange
			elseif s.stage == "resist" then
				text = "Résistance"
			elseif s.stage == "tired" then
				text, color = "Fatigué • remonte vite !", T.Green
			end
			if not s.surge and not s.surgeWarn and s.clean and (s.zone or 0) >= 0.7 then text, color = "Prise parfaite en vue", T.Turq end
			fightText.Text, fightText.TextColor3, fightStroke.Color = text, color, color == T.White and T.CardStroke or color
			needle.Position = UDim2.fromScale(math.clamp(s.tension or 0, 0, 1), 0.5)
			needle.BackgroundColor3 = s.warn and T.Red or T.White
			local prog = math.clamp(s.progress or 0, 0, 1)
			progFill.Size = UDim2.fromScale(prog, 1)
			progLabel.Text = math.floor(prog * 100) .. " %"
			if s.zoneMin then
				zoneFrame.Position, zoneFrame.Size = UDim2.fromScale(s.zoneMin, 0), UDim2.fromScale(s.zoneMax - s.zoneMin, 1)
			end
		end
	end)

	-- ===== Clavier et manette =====
	UserInputService.InputBegan:Connect(function(input, processed)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonX then
			if not st.busy and not st.window then setSprint(true) end
		end
		if input.KeyCode == Enum.KeyCode.ButtonB and st.window then
			closeWindows()
			return
		end
		if processed or st.busy then return end
		if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonSelect then
			if st.window == "map" then closeWindows() else openMap() end
		elseif input.KeyCode == Enum.KeyCode.Tab or input.KeyCode == Enum.KeyCode.ButtonY then
			if st.window == "menu" then closeWindows() else openMenu() end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonX then setSprint(false) end
	end)

	-- ===== Mise a jour periodique : lieu, boussole, indication, endurance =====
	local CARD = { "N", "NE", "E", "SE", "S", "SO", "O", "NO" }
	local function bearing(v)
		return (math.deg(math.atan2(v.X, -v.Z)) + 360) % 360
	end
	local function placeOnCompass(o, worldAngle, heading)
		local rel = ((worldAngle - heading + 540) % 360) - 180
		o.Visible = math.abs(rel) <= 90
		o.Position = UDim2.fromScale(0.5 + rel / 180, 0.5)
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.15 then return end
		acc = 0
		local r = root3()
		if not r or not hud.Visible then return end
		local pos = r.Position
		local look = camera.CFrame.LookVector
		local heading = bearing(Vector3.new(look.X, 0, look.Z))
		-- lieu
		local regionId = Biomes.spotAt(pos)
		local nearest, nd = nil, math.huge
		for _, id in ipairs(Biomes.Order) do
			local d = Biomes.distanceToRegion(id, pos)
			if d < nd then nearest, nd = id, d end
		end
		local place
		if regionId then
			place = Biomes.Regions[regionId].Label
		elseif nearest and nd < 220 then
			local ri = regionInfo(nearest)
			place = (ri and ri.Discovered) and Biomes.Regions[nearest].Label or "Région inconnue"
		elseif pos.Y < O.Floor + 60 and plotPos() and (plotPos() - pos).Magnitude < 700 then
			place = "Ville sous-marine"
		else
			place = "Océan"
		end
		locTitle.Text = place
		local target = st.destination or (plotPos() and { pos = plotPos() })
		local dist = target and math.floor(Vector3.new(target.pos.X - pos.X, 0, target.pos.Z - pos.Z).Magnitude)
		local depth = O.Surface - pos.Y
		local parts = { CARD[math.floor((heading + 22.5) / 45) % 8 + 1] }
		if dist then table.insert(parts, dist .. " m") end
		table.insert(parts, depth > 3 and ("Profondeur " .. math.floor(depth) .. " m") or "Surface")
		locSub.Text = table.concat(parts, " • ")
		-- boussole (avec destination)
		local d = st.destination
		compass.Visible = true
		for _, m in pairs(marks) do placeOnCompass(m.ui, m.angle, heading) end
		destMark.Visible = false
		homeMark.Visible = false
		if d then
			placeOnCompass(destMark, bearing(d.pos - pos), heading)
			local home = plotPos()
			if home then placeOnCompass(homeMark, bearing(home - pos), heading) else homeMark.Visible = false end
			if dist and dist < 25 then
				st.destination = nil
				showToast("Destination atteinte : " .. d.label)
			end
		end
		-- indication de peche
		fishButton.Visible = regionId ~= nil
		aimDot.Visible = regionId ~= nil and st.window == nil and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		if regionId then
			local ri = regionInfo(regionId)
			hint.Visible = ri ~= nil and not ri.CanFish
			if ri and not ri.CanFish then
				hintText.Text, hintText.TextColor3 = "Pêche verrouillée ici : " .. ri.Conditions, Color3.fromRGB(255, 170, 160)
			end
		else
			hint.Visible = false
		end
		-- endurance
		local stam, mx = player:GetAttribute("Stamina"), player:GetAttribute("StaminaMax")
		if stam and mx and mx > 0 then
			staminaFill.Visible = stam < mx - 0.5
			staminaFill.Size = UDim2.new(math.clamp(stam / mx, 0, 1) * 0.69, 0, 0, 5)
			staminaFill.BackgroundColor3 = stam < mx * 0.25 and T.Red or T.Turq
		end
		-- point sur la carte
		if st.window == "map" then
			meDot.Position = toMap(pos)
			destDot.Visible = st.destination ~= nil
			if st.destination then destDot.Position = toMap(st.destination.pos) end
		end
	end)

	-- Crochet de test Studio : l'attribut FAHOpen ("menu", "bait", "map" ou "Ecran/Onglet") ouvre une fenetre
	gui:GetAttributeChangedSignal("FAHOpen"):Connect(function()
		local v = gui:GetAttribute("FAHOpen")
		if not v or v == "" then
			closeWindows()
		elseif v == "menu" then
			openMenu()
		elseif v == "bait" then
			openBait()
		elseif v == "map" then
			openMap()
		else
			local id, tab = string.match(v, "^([^/]+)/?(.*)$")
			if Screens[id] then openScreen(id, tab ~= "" and tab or nil) end
		end
	end)

	rescale()
	applyMode()
	M.gui = gui
end

return M
