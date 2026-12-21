-- Gestion centralisee des panneaux du monde : proximite, regard, occlusion et budget.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local T = require(script.Parent.UITheme)
local C = require(script.Parent.UIComponents)
local A = require(script.Parent.UIAnimations)

local M = { enabled = true, suspended = false }
local entries = {}
local running = false
local MAX_DISTANCE = 85
local MAX_DOTS, MAX_LABELS = 3, 1

local function register(gui)
	if not gui:IsA("BillboardGui") or entries[gui] then return end
	local source = gui:FindFirstChildWhichIsA("TextLabel")
	if not source or not gui.Adornee then return end
	gui.Enabled, gui.AlwaysOnTop = false, false
	gui.MaxDistance = MAX_DISTANCE + 15
	source.Visible = false
	local group = C.new("CanvasGroup", { Name = "ContextMarker", Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, GroupTransparency = 1 }, gui)
	local dot = C.new("Frame", { Name = "MarkerDot", Size = UDim2.fromOffset(10, 10),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = T.Turq, BorderSizePixel = 0 }, group)
	C.corner(dot)
	C.stroke(dot, T.Navy, 2)
	local card = C.new("Frame", { Name = "Information", BackgroundColor3 = T.Navy, BackgroundTransparency = 0.14,
		Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), Visible = false }, group)
	C.corner(card, 11)
	C.stroke(card, T.Turq, 1.5, 0.25)
	local title = C.text(card, { Text = source.Text, TextSize = 14, TextColor3 = source.TextColor3, RichText = false,
		Position = UDim2.fromOffset(7, 3), Size = UDim2.new(1, -14, 1, -6),
		TextXAlignment = Enum.TextXAlignment.Center, FontFace = T.FontHeavy })
	entries[gui] = { source = source, group = group, dot = dot, card = card, title = title, mode = 0 }
end

local function display(gui, entry, mode)
	if entry.mode == mode then
		if mode == 2 and entry.title.Text ~= entry.source.Text then entry.title.Text = entry.source.Text end
		return
	end
	local previous = entry.mode
	entry.mode = mode
	if mode == 0 then
		if not gui.Enabled then return end
		local tw = A.tween(entry.group, { GroupTransparency = 1 }, 0.17)
		tw.Completed:Once(function() if entry.mode == 0 and gui.Parent then gui.Enabled = false end end)
		return
	end
	entry.title.Text = entry.source.Text
	entry.dot.Visible, entry.card.Visible = mode == 1, mode == 2
	if previous ~= 0 then entry.group.GroupTransparency = 0.68 end
	gui.Enabled = true
	A.tween(entry.group, { GroupTransparency = 0 }, 0.18)
end

local function canSee(origin, target, adornee, character)
	local excluded = { adornee }
	if character then table.insert(excluded, character) end
	local model = adornee:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then table.insert(excluded, model) end
	local params = RaycastParams.new()
	params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
	for _ = 1, 4 do
		params.FilterDescendantsInstances = excluded
		local hit = workspace:Raycast(origin, target - origin, params)
		if not hit then return true end
		-- La vitre du terrarium et les volumes transparents ne cachent pas le contenu.
		if hit.Instance:IsA("BasePart") and hit.Instance.Transparency >= 0.65 then
			table.insert(excluded, hit.Instance)
		else
			return hit.Distance >= (target - origin).Magnitude - 0.8
		end
	end
	return false
end

local function refresh()
	local camera = workspace.CurrentCamera
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local candidates = {}
	if M.enabled and not M.suspended and not M.cityTarget and camera and root then
		local origin, look = camera.CFrame.Position, camera.CFrame.LookVector
		for gui, entry in pairs(entries) do
			local target = gui.Adornee
			if not gui.Parent or not target or not target:IsA("BasePart") then
				entries[gui] = nil
			else
				local position = target.Position + gui.StudsOffset
				local distance = (root.Position - target.Position).Magnitude
				local delta = position - origin
				if distance < MAX_DISTANCE and delta.Magnitude > 0.1 then
					local dot = look:Dot(delta.Unit)
					local _, visible = camera:WorldToViewportPoint(position)
					if visible and dot > 0.64 then
						table.insert(candidates, { gui = gui, entry = entry, pos = position, distance = distance,
							dot = dot, score = dot * 105 - distance * 0.24, target = target })
					end
				end
			end
		end
		table.sort(candidates, function(a, b) return a.score > b.score end)
	end
	local wanted, dots, labels = {}, 0, 0
	for index, v in ipairs(candidates) do
		if dots >= MAX_DOTS or index > 18 then break end
		if canSee(camera.CFrame.Position, v.pos, v.target, char) then
			dots += 1
			local reading = v.dot >= 0.94 and labels < MAX_LABELS
			if reading then labels += 1 end
			wanted[v.gui] = reading and 2 or 1
		end
	end
	for gui, entry in pairs(entries) do
		if gui.Parent then display(gui, entry, wanted[gui] or 0) else entries[gui] = nil end
	end
end

function M.start()
	if running then return end
	running = true
	local world = workspace:WaitForChild("FAH_World")
	for _, child in ipairs(world:GetDescendants()) do register(child) end
	world.DescendantAdded:Connect(function(child)
		if child:IsA("BillboardGui") then task.defer(register, child) end
		if child:IsA("TextLabel") and child.Parent and child.Parent:IsA("BillboardGui") then task.defer(register, child.Parent) end
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed >= 0.15 then elapsed = 0 refresh() end
	end)
end

function M.setEnabled(on)
	M.enabled = on
	refresh()
end

return M
