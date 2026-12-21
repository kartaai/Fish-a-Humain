-- One local line update, independent of the authoritative bait target.
local P=require(script.Parent.UI.Preferences)
local looks=require(script.Parent.HumanAppearance)
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={workspace.Terrain}
ground.IgnoreWater=true
local player=game.Players.LocalPlayer
local active={}
local tension,surge,warning=0,false,false
local function start()
	game.ReplicatedStorage:WaitForChild("FAHRemotes"):WaitForChild("State").OnClientEvent:Connect(function(s)
		if s.phase=="tension" then tension,surge,warning=s.tension,s.surge,s.surgeWarn
		elseif s.phase=="idle" then tension,surge,warning=0,false,false end
	end)
	local world=workspace:WaitForChild("FAH_World")
	local function register(p)
		if p.Name=="Bubble" then
			task.defer(function()
				if not p.Parent or P.reduced or not P.particles then return end
				local trail=Instance.new("Trail")
				for i=0,1 do
					local at=Instance.new("Attachment",p) at.Position=Vector3.new(0,2*i-1,0)
					trail["Attachment"..i]=at
				end
				trail.Color=ColorSequence.new(p.Color,Color3.new(1,1,1))
				trail.Transparency=NumberSequence.new(.35,1) trail.Lifetime=.46 trail.Parent=p
			end)
			return
		end
		if p.Name~="Bait" then return end
		task.defer(function()
			local beam=p:WaitForChild("Beam",3)
			if not beam or not p.Parent then return end
			local lure=p:Clone()
			lure:ClearAllChildren()
			lure.Name="Leurre"
			lure.CanQuery=false lure.CanCollide=false
			lure.Parent=workspace
			p.LocalTransparencyModifier=1
			local endPoint=Instance.new("Attachment",lure)
			beam.Attachment1=endPoint
			local foam=Instance.new("ParticleEmitter",lure)
			foam.Rate=0 foam.Texture="rbxasset://textures/particles/sparkles_main.dds"
			foam.Speed=NumberRange.new(3,8) foam.Lifetime=NumberRange.new(.2,.52) foam.SpreadAngle=Vector2.one*65
			foam.Acceleration=Vector3.new(0,-16,0) foam.Color=ColorSequence.new(Color3.fromRGB(128,223,255))
			active[p]={lure=lure,beam=beam,foam=foam,t=os.clock(),owner=p:GetAttribute("Owner")==player.UserId}
		end)
	end
	world.ChildAdded:Connect(register)
	game.RunService.Heartbeat:Connect(function()
		for p,a in pairs(active) do
			local beam=a.beam
			if not p.Parent or not beam.Parent then
				a.lure:Destroy() active[p]=nil continue
			end
			local start=beam.Attachment0
			if not start then continue end
			local t=os.clock()-a.t
			local u=P.reduced and 1 or math.min(t/.44,1)
			if a.point~=p.Position then
				a.point=p.Position
				local floor=workspace:Raycast(p.Position+Vector3.yAxis*10,-Vector3.yAxis*14,ground)
				a.landing=floor and Vector3.new(p.Position.X,math.max(floor.Position.Y+.84,p.Position.Y),p.Position.Z) or p.Position
			end
			local contact=p:FindFirstChild("AnglerTarget")
			local grip=contact and contact.Value and looks.grip[contact.Value]
			if grip and not a.held then
				a.held=t
				a.lure.Size=p.Size*.58
			end
			local goal=grip and a.landing:Lerp(grip,math.min(1,(t-a.held)*4.5)) or a.landing
			local pos=start.WorldPosition:Lerp(goal,u)+Vector3.yAxis*(math.sin(u*math.pi)*5+(grip and .036 or .17)*math.sin(7*t))
			a.lure.CFrame=CFrame.new(pos)*CFrame.Angles(t*2,t*4,0)
			local pull=a.owner and tension or .35
			local flash=a.owner and (surge or warning)
			beam.Width0=.066+.076*pull beam.Width1=.04+.05*pull
			beam.CurveSize0=math.min(4,(pos-start.WorldPosition).Magnitude*.072)*(1-pull)
			beam.CurveSize1=-beam.CurveSize0
			beam.Color=ColorSequence.new(flash and Color3.fromRGB(255,97,46) or Color3.fromRGB(230,246,255))
			if u==1 and not a.landed then
				a.landed=true
				if P.particles and not P.reduced then a.foam:Emit(9) end
			end
			if a.owner and player.Character then
				local root=player.Character.PrimaryPart
				if root and P.particles and not P.reduced and (surge or t<.24) and not a.splash then
					a.splash=true
					local spray=a.foam:Clone() spray.Parent=root spray:Emit(12)
					game.Debris:AddItem(spray,.7)
				elseif not surge and t>.24 then a.splash=false end
			end
		end
	end)
end
return start
