-- Vitrine 3D generique (dioramas, animaux, maisons) a partir des maillages deja charges : aucune image a telecharger.
local C=require(script.Parent.UIComponents)
local P=require(script.Parent.Preferences)
local make=require(script.Parent.Parent.LagoonMesh)
-- o = { size, pos, yaw, pitch, spin, zoom, silhouette, sky } ; build(model, make) remplit la scene
return function(parent,o,build)
	local vp=C.new("ViewportFrame",{Name="Vitrine",Size=o.size,Position=o.pos or UDim2.new(),BackgroundTransparency=1,
		Ambient=o.ambient or Color3.fromRGB(176,196,222),LightColor=o.light or Color3.fromRGB(255,240,214),LightDirection=Vector3.new(-.5,-.8,-.7)},parent)
	local cam=Instance.new("Camera",vp)
	cam.FieldOfView=30 vp.CurrentCamera=cam
	local model=Instance.new("Model")
	task.spawn(function()
		build(model,function(key,x,y,z,s,yaw,color)
			local p=make(model,key,CFrame.new(x or 0,y or 0,z or 0)*CFrame.Angles(0,yaw or 0,0),s or 1)
			if color then p.Color=color end
			return p
		end)
		if not vp.Parent then model:Destroy() return end
		model.Parent=vp
		if o.silhouette then vp.ImageColor3=Color3.fromRGB(16,40,58) vp.ImageTransparency=.25 end
		local cf,size=model:GetBoundingBox()
		local aspect=math.max(.6,vp.AbsoluteSize.X/math.max(1,vp.AbsoluteSize.Y))
		local dist=math.max(size.Y,math.max(size.X,size.Z)/math.max(1,aspect*.9))/(2*math.tan(math.rad(15)))*(o.zoom or 1.12)+size.Z*.3
		local center=cf.Position+Vector3.new(0,(o.lift or 0)*size.Y,0)
		local t0=os.clock()
		local function aim()
			local yaw=(o.yaw or .5)+(P.reduced and 0 or o.spin and (os.clock()-t0)*o.spin or .16*math.sin((os.clock()-t0)*.6))
			cam.CFrame=CFrame.new(center)*CFrame.Angles(0,yaw,0)*CFrame.Angles(-(o.pitch or .24),0,0)*CFrame.new(0,0,dist)
		end
		aim()
		if P.reduced then return end
		local acc=0
		local conn
		conn=game:GetService("RunService").RenderStepped:Connect(function(dt)
			if not vp.Parent then conn:Disconnect() return end
			acc+=dt if acc<.04 then return end acc=0
			aim()
		end)
		vp.Destroying:Once(function() conn:Disconnect() end)
	end)
	return vp
end
