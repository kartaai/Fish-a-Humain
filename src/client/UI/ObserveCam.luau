-- Fish a Human! · camera d'observation de sa ville (reprise de l'ancien Explore.client) : orientable, zoomable,
-- souris, tactile, pincement et manette. L'attribut FAHObserve bloque le lancer pendant l'observation.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cam = {}
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local observing, dragging = false, false
local yaw, pitch, dist = 0, 30, 46 -- la camera reste dans la bulle d'air du terrarium (rayon 86)
local MIN_D, MAX_D = 6, 79
local focus,goal=Vector3.zero,Vector3.zero
function Cam.focus(p) goal=p or Vector3.zero end
local intro, introT -- P5.3 : CFrame de depart d'un fondu d'entree (sas), progression 0..1
local centerOf -- fonction -> Vector3 (position de la parcelle)
local onChanged

function Cam.isOn() return observing end
function Cam.rotate(deg) yaw += deg end
function Cam.zoom(delta) dist = math.clamp(dist + delta, MIN_D, MAX_D) end
function Cam.setYaw(deg) yaw = deg end

function Cam.stop()
	if not observing then return end
	observing = false
	player:SetAttribute("CityFocus",nil)
	player:SetAttribute("FAHObserve", false)
	RunService:UnbindFromRenderStep("FAHObserve")
	camera.CameraType = Enum.CameraType.Custom
	if onChanged then onChanged(false) end
end

function Cam.start(getCenter, changed, fromCFrame)
	local p = getCenter()
	if not p or observing then return end
	player:SetAttribute("CityFocus",p)
	task.spawn(function() pcall(function() player:RequestStreamAroundAsync(p,4) end) end)
	focus,goal=Vector3.zero,Vector3.zero
	dist,pitch=51,32
	if player:GetAttribute("LagoonCamera")==false then fromCFrame=nil end
	intro, introT = fromCFrame, fromCFrame and 0 or 1
	centerOf, onChanged = getCenter, changed
	observing = true
	player:SetAttribute("FAHObserve", true)
	camera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("FAHObserve", Enum.RenderPriority.Camera.Value + 2, function(dt)
		for _, st in ipairs(UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)) do
			if st.KeyCode == Enum.KeyCode.Thumbstick2 and st.Position.Magnitude > 0.2 then
				yaw += st.Position.X * 120 * dt
				pitch = math.clamp(pitch - st.Position.Y * 60 * dt, 10, 80)
			elseif st.KeyCode == Enum.KeyCode.ButtonR2 and st.Position.Z > 0.2 then
				dist = math.max(MIN_D, dist - 60 * dt)
			elseif st.KeyCode == Enum.KeyCode.ButtonL2 and st.Position.Z > 0.2 then
				dist = math.min(MAX_D, dist + 60 * dt)
			end
		end
		local c = centerOf()
		if not c then return end
		focus=focus:Lerp(goal,player:GetAttribute("LagoonCamera")==false and 1 or 1-math.exp(-7*dt))
		local center=c+focus+Vector3.new(0,5,0)
		camera.Focus=CFrame.new(center)
		local offset = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(-math.rad(pitch), 0, 0) * Vector3.new(0, 0, dist)
		local delta=center+offset-c
		if delta.Magnitude>81 then delta=delta.Unit*81 end
		local target=CFrame.lookAt(c+delta,center)
		if intro and introT < 1 then -- fondu depuis la camera du sas
			introT = math.min(1, introT + dt / 1.3)
			local a = introT * introT * (3 - 2 * introT)
			camera.CFrame = intro:Lerp(target, a)
		else
			camera.CFrame = target
		end
	end)
	if onChanged then onChanged(true) end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not observing or processed then return end
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.Touch then dragging = true end
	if input.KeyCode == Enum.KeyCode.ButtonB then Cam.stop() end
end)
UserInputService.InputEnded:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.Touch then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
	if not observing then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		dist = math.clamp(dist - input.Position.Z * 8, MIN_D, MAX_D)
	elseif dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		yaw -= input.Delta.X * 0.4
		pitch = math.clamp(pitch + input.Delta.Y * 0.3, 10, 80)
	end
end)
UserInputService.TouchPinch:Connect(function(_, scale, _, _, processed)
	if observing and not processed then dist = math.clamp(dist / math.max(0.5, scale) ^ 0.05, MIN_D, MAX_D) end
end)

return Cam
