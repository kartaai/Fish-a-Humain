local Looks=require(script.Parent.Parent.HumanAppearance)
local P=require(script.Parent.Preferences)
local C=require(script.Parent.UIComponents)
return function(parent,f,size,pos,reveal)
	local vp=C.new("ViewportFrame",{Name="Portrait",Size=size,Position=pos,Ambient=Color3.fromRGB(191,205,223),
		LightColor=Color3.fromRGB(240,226,194),LightDirection=Vector3.new(-.38,-.6,-1),BackgroundTransparency=1},parent)
	local cam=Instance.new("Camera",vp)
	vp.CurrentCamera=cam
	cam.FieldOfView=34
	local giant=f.Mutation=="Giant" and 1.36 or 1
	local a=Looks.new(vp,f,1)
	local start=os.clock()
	local clock=0
	local conn
	local function step(dt)
		local node=vp.Parent
		while node do
			if node:IsA("GuiObject") and not node.Visible then return end
			node=node.Parent
		end
		clock+=dt
		if clock<.033 then return end
		clock=0
		local t=os.clock()-start
		local u=not P.reduced and reveal and math.clamp(t/reveal,0,1) or 1
		local mix=math.clamp((u-.56)/.44,0,1)
		vp.ImageColor3=Color3.new(.035+.965*mix,.06+.94*mix,.14+.86*mix)
		local y=giant*2.15
		cam.CFrame=CFrame.lookAt(Vector3.new(0,y+1.24,giant*(9.6+1.8*(1-u))),Vector3.new(0,y,0))
		local yaw=P.reduced and .18 or .28*math.sin(1.5*t)+math.pi*1.6*(1-u)^2
		Looks.pose(a,CFrame.Angles(0,math.pi+yaw,0),P.reduced and 0 or t,0,u<1 and "caught" or "idle")
	end
	step(1)
	conn=game.RunService.RenderStepped:Connect(step)
	vp.Destroying:Once(function() conn:Disconnect() end)
	return vp
end
