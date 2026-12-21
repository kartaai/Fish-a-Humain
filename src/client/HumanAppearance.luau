-- Rigid Blender components use the same local joint frames in town, on the R6 proxy and in viewports.
local make=require(script.Parent.LagoonMesh)
local cfg=require(game.ReplicatedStorage.FishAHuman.Config)
local ranks=require(game.ReplicatedStorage.FishAHuman.RarityCatalog)
local mutations=require(game.ReplicatedStorage.FishAHuman.MutationCatalog)
local FX=require(script.Parent.RarityEffects)
local P=require(script.Parent.UI.Preferences)
local H={grip=setmetatable({},{__mode="k"})}
local C,R=CFrame.new,CFrame.Angles
local skins={"FFD2A0","CE845B","96573F","FFE2C9"}
function H.new(parent,f,scale)
	local id=(f.SkinId or 1)-1
	local job=f.Job
	local style=id%3
	local skin=Color3.fromHex(skins[math.floor(id/27)%4+1])
	local model=Instance.new("Model")
	model.Name="Portrait_"..job
	local s=scale*(f.Mutation=="Giant" and 1.36 or 1)
	local a={model=model,s=s,f=f,groups={},k=table.find(cfg.JobOrder,job) or 1}
	function a.add(key,bone,color)
		local part=make(model,key,C(),s)
		if color then part.Color=color end
		a.groups[bone]=a.groups[bone] or {}
		table.insert(a.groups[bone],part)
		return part
	end
	a.add("Coat"..job..style,1)
	a.add("Skin",2,skin)
	a.face=a.add("Face"..math.floor(id/9)%3,2)
	a.add("Hair"..math.floor(id/3)%3,2)
	a.add("Hat"..job,2)
	for i=3,4 do
		a.add("Sleeve",i,style==1 and Color3.fromRGB(71,92,129) or (style==0 and cfg.Jobs[job].Color:Lerp(Color3.new(1,1,1),.16) or Color3.fromRGB(241,235,219)))
		a.add("Hand",i,skin)
		a.add("Boot"..style,i+2)
	end
	a.add("Prop"..job,7)
	if f.Region=="Ice" or f.Region=="Jungle" or f.Region=="Metropolis" then
		a.add(f.Region..job,1)
		a.tool=a.add(f.Region.."Tool"..job,7)
	end
	local rank=ranks.ById[f.Rarity] or ranks.List[1]
	a.rank=rank
	if rank.Stars>=2 then a.add("Braid",1,rank.Accent) end
	if rank.Stars>=4 then a.add("Mantle",1,rank.Color) end
	if rank.Stars>=7 then a.add("Crown",8,rank.Accent) end
	local mut=mutations.ById[f.Mutation]
	local idm=f.Mutation
	if mut and idm~="None" then
		local fabric=a.groups[1][1]
		local prop=a.groups[7][1]
		if idm=="Golden" then
			for _,p in ipairs({fabric,prop,a.groups[3][1],a.groups[4][1]}) do p.Color=mut.Color p.Material=Enum.Material.Metal end
			a.add("Halo",9,mut.Color).Material=Enum.Material.Neon
		elseif idm=="Ghost" then
			for _,p in ipairs(model:GetChildren()) do if p~=a.face then p.Transparency=.37 p.Color=p.Color:Lerp(mut.Color,.34) end end
		elseif idm=="Crystal" then
			for i=1,3 do a.add("Shard",9+i,i==2 and Color3.fromHex("B379FF") or mut.Color).Material=Enum.Material.Ice end
		elseif idm=="Cosmic" or idm=="Singularity" then
			fabric.Color=Color3.fromHex(idm=="Cosmic" and "7F6ED6" or "392E5E")
			a.add("Halo",9,mut.Color).Material=Enum.Material.Neon
			for i=1,3 do a.add(idm=="Cosmic" and "Orb" or "Shard",9+i,i==2 and Color3.fromHex("FFAC59") or mut.Color) end
		end
	end
	FX.attach(a)
	model.Parent=parent
	return a
end
local function joint(a,j,cf)
	for _,p in ipairs(a.groups[j]) do p:PivotTo(cf) end
end
function H.pose(a,base,t,stride,action)
	local s=a.s
	local wave=math.sin(t*(3+.28*a.k+.06*a.rank.Stars))
	local fight=action=="fight" or action=="surge"
	local notice=action=="notice" or action=="examine"
	local work=action=="work" or fight or action=="examine"
	if (notice or fight) and not a.surprise then
		a.surprise=a.add("Surprise",2)
	end
	if a.surprise then
		a.surprise.Transparency=(notice or fight) and 0 or 1
		a.face.Transparency=(notice or fight) and 1 or 0
	end
	if fight then
		local kick=action=="surge" and 1.4 or .72
		local force=(.16+.027*a.rank.Stars)*kick
		base*=R(-force*math.abs(wave),wave*.13,force*.37*math.sin(t*7+a.k))
		stride=force*math.sin(t*9)
	elseif action=="caught" then
		base*=R(.19,t*2,.13)
	elseif notice then base*=R(-.12,0,0) end
	local mut=a.f.Mutation
	if mut=="Ghost" then base*=C(0,(.22+.16*math.sin(2*t))*s,0) end
	if mut=="Rainbow" then
		if P.reduced then t=0 end
		for i=1,7 do
			if i~=2 then a.groups[i][1].Color=Color3.fromHSV((t*.12+i*.117)%1,.74,1) end
		end
	end
	if a.rank.Stars==8 and not P.reduced then
		local u=math.min(1,(os.clock()-a.fx.start)/.7)
		base*=C(0,.82*(1-u)^2,0)*R(0,(1-u)^2*math.pi,0)
	end
	local root=base*R(0,math.pi,0)
	local hip=root*C(0,s*(1.4+math.abs(stride)*.115+math.sin(t*2)*.018),0)
	local chest=hip*R(work and wave*.09 or 0,0,stride*.055)
	joint(a,1,chest)
	if a.groups[9] then joint(a,9,chest*C(0,s*.71,0)*R(.29,t,.29)) end
	if a.groups[10] then
		for i=1,3 do
			local offset=if mut=="Crystal" then C((i-2)*.73*s,1.18*s,-.39*s)*R(0,0,(2-i)*.51) else R(0,i*2.094+t,0)*C(1.34*s,s*(.57+.55*math.sin(t*2+i)),0)*R(0,0,t)
			joint(a,9+i,chest*offset)
		end
	end
	if a.groups[8] then joint(a,8,chest*C(0,(a.k==2 and 3.43 or 2.92)*s,0)) end
	joint(a,2,chest*C(0,1.27*s,0)*R(notice and -.32 or .05*wave,notice and .31*wave or .12*math.sin(t*1.6),0))
	for i=3,4 do
		local d=i==3 and -1 or 1
		local arm=chest*C(d*.79*s,1.16*s,0)*R(d*stride*.56-(i==4 and (.36+(work and .52+.44*wave or 0)+(fight and a.k*.099 or 0)) or 0),0,d*.09)
		if i==3 and (fight or action=="examine") then
			arm*=R(-1.25+.19*wave,0,-.08)
			a.grip=(arm*C(0,-1.23*s,.16*s)).Position
		elseif i==3 then a.grip=nil end
		joint(a,i,arm)
		joint(a,i+2,hip*C(d*.29*s,0,0)*R(-d*stride,0,0))
		if i==4 then
			local hand=arm*C(.08*s,-s,.12*s)*R(.34,0,0)
			joint(a,7,hand)
			if a.tool and a.f.Region=="Metropolis" and not P.reduced then
				a.tool:PivotTo(hand*R(0,t*1.4,0))
			end
			FX.pose(a,root,hand,t,stride)
		end
	end
end

function H.beach()
	local pool={}
	local tags=game:GetService("CollectionService")
	local function register(m) pool[m]={} end
	for _,m in ipairs(tags:GetTagged("FAHHuman")) do register(m) end
	tags:GetInstanceAddedSignal("FAHHuman"):Connect(register)
	tags:GetInstanceRemovedSignal("FAHHuman"):Connect(function(m)
		local v=pool[m]
		if v and v.look then v.look.model:Destroy() end
		H.grip[m]=nil
		pool[m]=nil
	end)
	local dt=0
	game.RunService.Heartbeat:Connect(function(step)
		dt+=step
		if dt<.04 then return end
		local now=os.clock()
		dt=0
		local eye=workspace.CurrentCamera.CFrame.Position
		for m,v in pairs(pool) do
			local r=m:FindFirstChild("HumanoidRootPart")
			if not r then continue end
			local distance=(r.Position-eye).Magnitude
			if distance>(P.effective==1 and 150 or 210) then
				if not v.hidden then
					for _,d in ipairs(m:GetDescendants()) do
						if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=1 end
					end
					v.hidden=true
				end
				if v.look then v.look.model.Parent=nil H.grip[m]=nil end
				continue
			end
			local raw=m:GetAttribute("Look")
			if v.look and v.raw~=raw then
				v.look.model:Destroy() v.look,v.loading=nil,false
			end
			if not v.look and not v.loading and raw then
				v.loading=true
				task.spawn(function()
					v.raw=raw
					local f=game.HttpService:JSONDecode(raw)
					local look=H.new(nil,f,1.22)
					if not pool[m] or not m.Parent then look.model:Destroy() return end
					for _,d in ipairs(m:GetDescendants()) do
						if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=1 end
					end
					v.look=look
				end)
			end
			if v.look and (distance<85 or now>(v.next or 0)) then
				v.next=now+.14
				local vel=r.AssemblyLinearVelocity
				local walk=math.clamp(Vector3.new(vel.X,0,vel.Z).Magnitude/7,0,1)
				local base=r.CFrame*C(0,-3*m:GetScale(),0)
				local target=m:GetAttribute("Target")
				if m:GetAttribute("Action") and target and m:GetAttribute("Action")~="caught" then
					local delta=(target-base.Position)*Vector3.new(1,0,1)
					if delta.Magnitude>.01 then base=CFrame.lookAt(base.Position,base.Position+delta) end
				end
				H.pose(v.look,base,now,walk*.64*math.sin(now*8),m:GetAttribute("Action"))
				H.grip[m]=v.look.grip
				v.look.model.Parent=workspace
			end
		end
	end)
end
return H
