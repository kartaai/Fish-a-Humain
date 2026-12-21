local Cam=require(script.Parent.ObserveCam)
local C=require(script.Parent.UIComponents)
local T=require(script.Parent.UITheme)
local markers=require(script.Parent.WorldMarkers)
local player=game.Players.LocalPlayer
local cfg=require(game.ReplicatedStorage.FishAHuman.Config)
local UIS=game:GetService("UserInputService")
local M={}
function M.start(root,bar,st,own,visit,manage)
	local camera=workspace.CurrentCamera
	local cities=workspace:WaitForChild("FAH_World"):WaitForChild("Cities")
	local ret=C.new("Frame",{Size=UDim2.fromOffset(6,6),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.one*.5,BackgroundColor3=Color3.new(1,1,1)},root)
	C.corner(ret,8)
	C.stroke(ret,T.Navy,1)
	local scale=C.new("UIScale",{},bar)
	local card=C.new("TextButton",{Name="CityCard",Visible=false,Size=UDim2.fromOffset(310,66),AnchorPoint=Vector2.new(.5,0),
		Position=UDim2.new(.5,0,0,92),BackgroundColor3=T.Navy,TextColor3=Color3.fromRGB(253,245,206),
		Font=Enum.Font.GothamBold,TextSize=15,TextWrapped=true,Text="",AutoButtonColor=true},root)
	C.corner(card,18)
	C.stroke(card,Color3.fromRGB(52,221,214),2)
	local target,selected,focus
	local params=RaycastParams.new()
	params.IgnoreWater=true
	local function pick(pos)
		local ray=camera:ViewportPointToRay(pos.X,pos.Y)
		params.FilterDescendantsInstances={player.Character}
		local hit=workspace:Raycast(ray.Origin,ray.Direction*180,params)
		local p=hit and hit.Instance
		local m=p and p.Parent
		if m and m:GetAttribute("Info") then return m end
	end
	local function selectBuilding(m)
		selected=m
		Cam.focus(m and m:GetPivot().Position-focus or nil)
		if m then Cam.zoom(-17) else Cam.zoom(17) end
	end
	local function act()
		if not card.Visible then return end
		if not Cam.isOn() then
			if target then visit(target) end
		elseif selected and own()==focus then
			manage(selected.Name:match("^House_")~=nil)
		elseif selected then selectBuilding(nil)
		elseif target then selectBuilding(target) end
	end
	card.Activated:Connect(act)
	UIS.InputBegan:Connect(function(input,used)
		if used then return end
		if input.KeyCode==Enum.KeyCode.E or input.KeyCode==Enum.KeyCode.ButtonX then act() end
	end)
	local down
	UIS.InputBegan:Connect(function(i,used)
		if not used and Cam.isOn() and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then down=i.Position end
	end)
	UIS.InputEnded:Connect(function(i)
		if down and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
			if Cam.isOn() and focus and (down-i.Position).Magnitude<8 then
				selectBuilding(pick(i.Position))
			end
			down=nil
		end
	end)
	local t=0
	game.RunService.Heartbeat:Connect(function(dt)
		t+=dt
		if t<.14 then return end
		t=0
		local obs=Cam.isOn()
		local center=player:GetAttribute("CityFocus")
		if center~=focus then focus,selected=center,nil end
		scale.Scale=math.min(1,(root.AbsoluteSize.X-10)/470)
		ret.Visible=not st.busy and not st.window and not root.Toasts:FindFirstChild("CaptureCard")
		local copy=nil
		target=nil
		if ret.Visible and obs and focus then
			if selected and not selected.Parent then selectBuilding(nil) end
			target=selected or pick(camera.ViewportSize*.5)
			if target then
				local action=if not selected then "Centrer" elseif focus==own() then "Gérer" else "Vue générale"
				copy=target:GetAttribute("Info").."\n"..action
			end
		elseif ret.Visible and not obs and markers.enabled then
			local cam=camera.CFrame
			local char=player.Character
			params.FilterDescendantsInstances={char}
			local hit=workspace:Raycast(cam.Position,cam.LookVector*170,params)
			local part=hit and hit.Instance
			local i=part and tonumber(part.Name:match("^Terrarium(%d+)$"))
			if i and char and (char:GetPivot().Position-cfg.Plots[i]).Magnitude<207 then
				local town=cities:FindFirstChild("City_"..i)
				local raw=town and town:GetAttribute("CityState")
				if raw then
					local s=game.HttpService:JSONDecode(raw)
					target=cfg.Plots[i]
					copy=("Ville de %s  •  %d/30\n%s   ·   OBSERVER"):format(s.owner,#s.homes,({"Village","Ville industrielle","Métropole futuriste"})[s.age])
				end
			end
		end
		markers.cityTarget=copy~=nil
		card.Visible=copy~=nil
		if copy then
			card.Position=UDim2.new(.5,0,0,obs and 8 or 84)
			card.Text=copy
		end
	end)
end
return M
