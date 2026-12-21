-- Driven by the shared pose clock. No per-particle tasks or dynamic lights.
local make=require(script.Parent.LagoonMesh)
local P=require(script.Parent.UI.Preferences)
local mobile=game.UserInputService.TouchEnabled
local FX={}
local C,R=CFrame.new,CFrame.Angles
function FX.limit()
	return math.min(P.fx or P.effective,P.effective+1,mobile and 3 or 4)
end
local function spawn(a,key,color,scale)
	local p=make(a.model,key,C(),scale*a.s)
	p.Color=color p.Material=Enum.Material.Neon
	return p
end
function FX.attach(a)
	local r,m=a.rank,a.f.Mutation
	local n=r.Stars
	local accent=r.Accent
	local color=if m=="Golden" then Color3.fromHex("FFBD31") elseif m=="Ghost" then Color3.fromHex("AEF6FC") else accent
	local x={start=os.clock(),stars={}}
	a.fx=x
	if n>=3 then
		local outline=Instance.new("Highlight")
		outline.FillColor=r.Color outline.OutlineColor=accent
		outline.FillTransparency=.94 outline.OutlineTransparency=.31
		outline.DepthMode=Enum.HighlightDepthMode.Occluded
		outline.Adornee=a.model outline.Parent=a.model
		x.aura=outline
	end
	if n>=5 or m=="Giant" then x.ring=spawn(a,"Halo",accent,1.24) end
	if n>=6 then
		x.hand=spawn(a,"Star",accent,.81)
		x.second=spawn(a,"Halo",r.Color,.68)
	end
	if n>=7 then
		for i=1,3 do
			local p=spawn(a,n==8 and "Shard" or "Star",i==2 and accent or r.Color,1.22)
			table.insert(x.stars,p)
		end
	end
	if n>=2 or m~="None" then
		local p=a.groups[1][1]
		local spark=Instance.new("ParticleEmitter")
		spark.Name="Pollen"
		spark.Texture=m=="Ghost" and "rbxasset://textures/particles/smoke_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
		spark.Color=ColorSequence.new(color,n==7 and r.Color or Color3.new(1,1,1))
		spark.Lifetime=NumberRange.new(.47,1.18)
		spark.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.01),NumberSequenceKeypoint.new(.45,a.s*(m=="Ghost" and 1.12 or .31)),NumberSequenceKeypoint.new(1,0)})
		spark.Transparency=NumberSequence.new(m=="Ghost" and .76 or .28)
		spark.LightEmission=.65 spark.Speed=NumberRange.new(.58,2.1)
		spark.SpreadAngle=Vector2.new(37,34)
		spark.Enabled=false spark.Parent=p x.spark=spark
		if n>=4 or m=="Rainbow" then
			local trail=Instance.new("Trail")
			for i=0,1 do
				local at=Instance.new("Attachment",p) at.Position=Vector3.new(0,(i-.5)*a.s,-.41*a.s)
				trail["Attachment"..i]=at
			end
			trail.Color=m=="Rainbow" and ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,73,170)),ColorSequenceKeypoint.new(.35,Color3.fromRGB(255,219,72)),ColorSequenceKeypoint.new(.67,Color3.fromRGB(51,255,162)),ColorSequenceKeypoint.new(1,Color3.fromRGB(86,137,255))}) or ColorSequence.new(accent,r.Color)
			trail.Transparency=NumberSequence.new(.69,1) trail.Lifetime=.29 trail.Enabled=false trail.Parent=p x.trail=trail
		end
		if n>=4 or m=="Crystal" or m=="Cosmic" or m=="Rainbow" then
			for i=1,math.min(4,n-1+(m~="None" and 2 or 0)) do table.insert(x.stars,spawn(a,m=="Crystal" and "Shard" or "Star",color,.46+i*.065)) end
		end
	end
end
function FX.pose(a,base,hand,t,walk)
	local x=a.fx
	local n=a.rank.Stars
	local q=FX.limit()
	local near=not a.model:IsDescendantOf(workspace) or (workspace.CurrentCamera.CFrame.Position-base.Position).Magnitude<28+q*19
	local on=near and P.particles and P.motion and not P.reduced
	local s=a.s
	local wave=math.sin(t*2)
	if x.aura then
		x.aura.Enabled=near
		x.aura.FillTransparency=(n>=4 and on) and .89+.06*wave or .96
	end
	if x.spark then
		x.spark.Enabled=on
		x.spark.Rate=math.min(q*2,1+n)
		if x.trail then x.trail.Enabled=on and q>=2 and math.abs(walk)>.2 end
	end
	if n>=7 and on and q>=2 then
		if not x.rays then
			x.rays={}
			for i=1,3 do
				local p=spawn(a,"Star",a.rank.Accent,.34)
				p.Size=Vector3.new(.047,1.19,.047)*s
				x.rays[i]=p
			end
		end
		for i,part in ipairs(x.rays) do
			part.Transparency=on and .46 or 1
			part:PivotTo(base*R(0,t+i*2.094,0)*C(1.11*s,(1.8+.47*math.cos(i+t))*s,0))
		end
	elseif x.rays then for _,part in ipairs(x.rays) do part.Transparency=1 end end
	if x.ring then
		local u=(t*(a.f.Mutation=="Giant" and 1.6 or .44))%1
		x.ring.Transparency=on and (n>=6 and .27 or .26+.74*u) or 1
		x.ring:PivotTo(base*C(0,s*(.12+u*.36),0)*R(0,t,0))
		if a.f.Mutation=="Giant" then x.ring.Size=Vector3.new(1+u*2,.05,1+u*2)*s end
	end
	if x.hand then
		x.hand.Transparency=on and .21 or 1 x.second.Transparency=on and .18 or 1
		x.hand:PivotTo(hand*C(.14*s,0,.32*s)*R(0,t,t))
		x.second:PivotTo(base*C(0,s*(4.68+.12*wave),0)*R(.24,t,.08))
	end
	for i,part in ipairs(x.stars) do
		local active=on and i<=q*2
		part.Transparency=active and .11 or 1
		if active then
			local angle=i*2.39+t*(n>=6 and .93 or .54)
			local r=s*(1.58+(n==8 and math.sin(t*2+i)*.3 or 0))
			local dx=math.cos(angle)*r
			local y=(2.27+math.sin(i*3.23+t)*1.46)*s
			if math.abs(dx)<1.02*s and y>2.42*s and math.sin(angle)<0 then
				part.Transparency=.9
			end
			part:PivotTo(base*C(dx,y,math.sin(angle)*r)*R(0,0,t+i))
		end
	end
end
return FX
