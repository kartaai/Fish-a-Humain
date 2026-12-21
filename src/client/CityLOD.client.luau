-- The server owns the simulation. Only nearby visual layers are instantiated.
local shared=game.ReplicatedStorage:WaitForChild("FishAHuman")
local config=require(shared.Config)
local cat=require(shared.Catalog)
local cc=require(shared.CivCatalog)
local make=require(script.Parent.LagoonMesh)
local P=require(script.Parent.UI.Preferences)
local player=game.Players.LocalPlayer
local world=workspace:WaitForChild("FAH_World")
local cities=world:WaitForChild("Cities")
local plots=world:WaitForChild("Plots")
local visuals=Instance.new("Folder")
visuals.Name="Lagoon"
visuals.Parent=workspace
local tau=math.pi*2
local C,V,R=CFrame.new,Vector3.new,CFrame.Angles
local function polar(r,a) return V(math.cos(a)*r,0,math.sin(a)*r) end
local function facing(c,p) return CFrame.lookAt(c+p,c+p*2) end
local function folder(parent,name)
	local model=Instance.new("Model")
	model.Name=name
	model.Parent=parent
	return model
end
local slots,works={},{}
for _,district in ipairs(cat.Districts) do
	for _,p in ipairs(district.Slots) do table.insert(slots,p) end
end
for i,bid in ipairs(cc.BuildingOrder) do
	local def=cat.Buildings[i] or cc.Buildings[bid]
	works[bid]={pos=def.Offset or cat.CivSpots[i-3],label=def.Label}
end
local jobs={Farmer="Farm",Cook="Restaurant",Architect="Chantier",Worker="Workshop",Scientist="ResearchCenter",Optician="Labo"}
local function role(job)
	return table.find(config.JobOrder,job) or 1
end
local function light(part)
	local l=Instance.new("PointLight")
	l.Color=Color3.fromRGB(255,215,132)
	l.Range,l.Brightness=11,.73
	l.Parent=part
end
local function growth(model,delayTime)
	local start=model:GetScale()
	model:ScaleTo(.06*start)
	task.spawn(function()
		task.wait(delayTime)
		if not model.Parent then return end
		if P.particles and P.effective>1 then
			local p=model:FindFirstChildWhichIsA("BasePart",true)
			if p then
				local sparks=Instance.new("ParticleEmitter")
				sparks.Rate=0
				sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
				sparks.Lifetime=NumberRange.new(.35,.8)
				sparks.Color=ColorSequence.new(Color3.fromRGB(255,204,62),Color3.fromRGB(77,255,225))
				sparks.LightEmission=.9
				sparks.Speed=NumberRange.new(2,7)
				sparks.Parent=p
				sparks:Emit(13)
				game.Debris:AddItem(sparks,1.3)
			end
		end
		local t=0
		while t<1 and model.Parent do
			t=math.min(1,t+task.wait()/.68)
			if model.Parent then model:ScaleTo(start*(1-.94*(1-t)^3)) end
		end
	end)
end
local Buildings=require(script.Parent.BuildingAppearance)
local Looks=require(script.Parent.HumanAppearance)
Looks.beach()
local function actor(parent,h)
	local f={Job=h[2],Mutation=h[3],Rarity=h[5],SkinId=h[6],FirstName=h[7],Region=h[8]}
	return {look=Looks.new(parent,f,.63),job=role(f.Job)-1}
end
-- Walk the concentric streets via the nearest radial intersection, then back home.
local function itinerary(home,work,slot,active)
	local a=math.atan2(home.Z,home.X)
	local b=math.atan2(work.Z,work.X)
	local r=home.Magnitude<20 and 9 or home.Magnitude<40 and 23 or 39
	local cross=math.round(a*4/tau)*tau/4
	local dest=active and math.round(b*4/tau)*tau/4 or cross
	local path,total={},0
	local function add(p,waitTime,kind)
		local prev=path[#path]
		local dt=waitTime or (prev and (p-prev.p).Magnitude/5.4 or 0)
		total+=dt
		table.insert(path,{p=p,t=total,kind=kind})
	end
	local function arc(radius,from,to)
		local d=(to-from+math.pi)%tau-math.pi
		local steps=math.max(1,math.ceil(math.abs(d)*6))
		for j=1,steps do add(polar(radius,from+d*j/steps)) end
	end
	local door=home-home.Unit*3.7
	add(door)
	add(polar(r,a))
	arc(r,a,cross)
	add(polar(7,cross))
	local stop=polar(6.6,cross+((slot%5)-2)*.19)
	add(stop) add(stop,3+slot%4,"meet")
	arc(7,cross,dest)
	if not active then
		-- Before a workshop opens, work at the storefront on the home street.
		dest,b=cross,a
	end
	local workRadius=active and 56 or r
	add(polar(workRadius,dest))
	arc(workRadius,dest,b)
	local bench=work-work.Unit*6+V(-math.sin(b),0,math.cos(b))*(slot%5-2)*1.25
	if not active then bench=home-home.Unit*5.7 end
	add(bench) add(bench,10+slot%8,"work")
	for i=#path-2,1,-1 do
		if not path[i].kind then add(path[i].p) end
	end
	add(door,3,"home")
	return path,total
end
local function move(a,t)
	local tick=(t-a.start)%a.duration
	local path=a.path
	local i=2
	while path[i].t<tick do i+=1 end
	local nextPoint,prev=path[i],path[i-1]
	local work=nextPoint.kind=="work"
	local moving=not nextPoint.kind and P.motion
	local p=prev.p:Lerp(nextPoint.p,(tick-prev.t)/math.max(.001,nextPoint.t-prev.t))
	local dir=nextPoint.p-prev.p
	if dir.Magnitude<.01 then dir=(work and p or -p) end
	local swing=moving and math.sin(t*9+a.index)*.68 or 0
	local job=work and P.motion and math.sin(t*(3+a.job*.55)) or 0
	local base=CFrame.lookAt(a.c+p,a.c+p+dir)*C(0,.66+math.abs(swing)*.2,0)*R(job*.14,0,0)
	if nextPoint.kind=="home" then base*=C(0,-6,0) end
	Looks.pose(a.look,base*C(0,-.66,0),t,swing,work and "work" or "idle")
	if a.door then
		local open=math.clamp(1.7-math.min(tick,a.duration-tick-3),0,1)
		if nextPoint.kind=="home" then open=0 end
		if open~=a.open then a.door:PivotTo(a.hinge*R(0,-open*1.41,0)) a.open=open end
	end
end
local function decorate(m,cf,name,age,lod,animated)
	local function add(key,x,y,z,scale,kind)
		local base=cf*C(x,y,z)
		local obj=make(m,key,base,scale,P.shadows and P.effective>=3)
		if kind then table.insert(animated,{obj,base,kind}) end
		return obj
	end
	if name=="Park" then
		add("Fountain"..age,0,.7,0,1.04)
		for j=0,3 do
			local a=(j+.5)*tau/4
			local origin=cf*C(polar(7.7,a))*R(0,-a,0)
			make(m,"Bench",origin*C(0,.66,0)*R(0,math.pi/2,0),.78)
			local lamp=make(m,"Lamp"..age,origin*C(0,.65,2.4),.84)
			if P.lights and P.effective>=3 then light(lamp) end
		end
		if age==3 then
			add("Drone",0,10,0,1,"drone")
			if P.lights then
				local holo=add("Statue",0,7,0,.72,"holo")
				holo.Material=Enum.Material.Neon
				holo.Transparency=.4
				holo.Color=Color3.fromRGB(66,242,255)
			end
		end
		for j=0,31 do
			local a=tau*(j+.41)/32
			local q=polar(76,a)
			if q.X<70 or math.abs(q.Z)>13 then add("Tree"..(j%3),q.X,.41,q.Z,1+j%4*.19) end
		end
		for j=0,11 do
			local a=(j+.5)*tau/12
			local q=polar(31,a+tau/24)
			if j%3~=2 then
				add("Tree"..(j%2),q.X,.5,q.Z,.75+j%3*.16,"tree")
				add("Hedge",q.X+1,.5,q.Z+2,1)
			end
			local u=polar(26,a)
			add("Lamp"..age,u.X,.44,u.Z,.82)
		end
		for j=0,7 do
			local a=tau*(j+.5)/8
			local q=polar(16,a)
			add(j%2==0 and "Tree0" or "Tree1",q.X,.5,q.Z,.71,"tree")
			add("Hedge",q.X+1,.5,q.Z+1.6,.9)
		end
		add(age==1 and "Well" or "Statue",19,.51,-7,1)
		add("Crate",19,.51,6,1)
	elseif name=="Street" then add("Road"..age,0,0,0,1)
	end
end
local function rebuild(state,s,lod)
	local c=state.c
	local age=s.age
	local near=lod==3
	local animated,walkers,live={},{},{}
	local transition=state.age and state.age~=age
	local changed=state.age and state.lod==lod
	local function piece(id,key,base,build,delayTime)
		local old=state.items[id]
		live[id]=true
		key=key..":"..lod..":"..P.effective..":"..tostring(P.lights)..tostring(P.shadows)..tostring(P.particles)..tostring(P.reduced)..tostring(P.motion)..tostring(P.fx)
		if old and old.key==key then
			for _,v in ipairs(old.motion) do table.insert(animated,v) end
			if old.actor then table.insert(walkers,old.actor) end
			return
		end
		local m=folder(nil,id)
		local motion={}
		local person=build(m,motion)
		m.WorldPivot=base
		if old then old.m:Destroy() end
		m.Parent=state.model
		if delayTime and not P.reduced and near and changed and state.quality==state.nextQuality and P.motion then growth(m,transition and delayTime or 0) end
		for _,v in ipairs(motion) do table.insert(animated,v) end
		if person then table.insert(walkers,person) end
		state.items[id]={m=m,key=key,actor=person,motion=motion}
	end
	local origin=C(c)
	piece("Dock","sea",origin,function(m)
		make(m,"Rim",origin)
		local glass=make(m,"Shell",origin)
		glass.Transparency=.905
		glass.Name="Canopy"
		make(m,"Gate",origin)
		if P.lights then make(m,"Beacons",origin).Material=Enum.Material.Neon end
	end)
	if lod>=2 then
		for _,k in ipairs({"Street","Park"}) do
			piece(k,tostring(age),origin,function(m,an)
				if k=="Street" or near then decorate(m,origin,k,age,lod,an)
				else make(m,"Fountain"..age,origin*C(0,.7,0)) end
			end,k=="Park" and .25 or 0)
		end
	end
	for i,bid in ipairs(cc.BuildingOrder) do
		local level=s.levels[bid] or 0
		local site=works[bid]
		local cf=facing(c,site.pos)*C(0,.55,0)
		if level>0 then
			piece(bid,age.."."..level,cf,function(m,an)
				local body=make(m,near and "Hall"..age or "Outline"..age,cf,1.28,P.shadows and near)
				m:SetAttribute("Info",site.label.."  •  Niveau "..level.."/5")
				body.CanQuery=true
				if near then
					make(m,bid.."Top",cf*C(0,8.84,0),1.25)
					for n=2,level do make(m,"Tier"..n,cf,1.28) end
					local scope=bid=="Labo" or bid=="ResearchCenter"
					local base=scope and cf*C(0,12.58,0) or cf*C(3.64,4,4.27)*R(math.pi/2,0,0)
					local machine=make(m,scope and "Scope" or "Wheel",base,.84)
					table.insert(an,{machine,base,scope and "scope" or "wheel"})
					if level>=4 and P.lights then light(body) end
				end
			end,.1+i*.086)
		elseif near then
			piece("Green"..i,tostring(age),cf,function(m)
				make(m,"Hedge",cf*C(-3,0,3))
				make(m,"Tree"..(i%3),cf*C(1,0,-1),1.4)
				make(m,age==1 and "Fence" or "Bench",cf*C(2,0,3))
			end)
		end
	end
	for i,h in ipairs(s.homes) do
		local n,job=h[1],h[2]
		local pos=slots[n]
		if not pos then continue end
		local base=facing(c,pos)*C(0,.58,0)
		local site=jobs[job] or "Workshop"
		local active=(s.levels[site] or 0)>0
		local id="House_"..n
		piece(id,age..":"..tostring(h[4])..h[5]..h[3]..tostring(active),base,function(m,an)
			local k=role(job)
			local variant=(n+math.floor(n/5))%3
			local scale=n<=4 and 1.15 or 1.05
			local body=make(m,near and "Home"..age..variant or "Outline"..age,base,scale,P.shadows and near)
			body.CanQuery=true
			local label=config.Jobs[job] and config.Jobs[job].Label or job
			local rank=Buildings.apply(m,body,an,base,scale,h,age,variant,near)
			if near then
				local front=make(m,config.JobOrder[k],base,scale)
				if job=="Farmer" then table.insert(an,{front,base,"farm"}) end
				if P.lights and (rank.Stars>=3 or P.effective==4 or n<=4) then
					local glow=Instance.new("Part")
					glow.Name="Fenêtre"
					glow.Size=V(.77,.85,.08)
					glow.CFrame=base*C(-2.15*scale,2.2*scale,3.04*scale)
					glow.Anchored=true
					glow.CanCollide,glow.CanTouch,glow.CanQuery,glow.CastShadow=false,false,false,false
					glow.Color=rank.Stars>=3 and rank.Accent or Color3.fromRGB(255,194,81)
					glow.Material=Enum.Material.Neon
					glow.Parent=m
					table.insert(an,{glow,glow.CFrame,"lit"})
				end
				if age==1 and P.particles and not P.reduced and P.motion and n%3==1 then
					local p=base*C(2*scale,7.21*scale,-1.4*scale)
					table.insert(an,{make(m,"Puff",p,.67),p,"smoke"})
				end
				local hinge=base*C(-.68*scale,.52*scale,3*scale)
				local door=make(m,"Door",hinge,scale)
				local a=actor(m,h)
				a.hinge,a.door,a.c,a.index=hinge,door,c+V(0,.76,0),n
				a.path,a.duration=itinerary(pos,works[site].pos,n,active)
				a.start=os.clock()-(changed and not transition and 0 or (n*9.39)%a.duration)
				move(a,os.clock())
				return a
			end
		end,.044*n)
		if i%5==0 and near then task.wait() end
	end
	if near then
		local showcase=s.display or {}
		if player:GetAttribute("MyPlot")==c then
			showcase=game.HttpService:JSONDecode(player:GetAttribute("PrivateVitrine") or "[]")
		end
		for i,f in ipairs(showcase) do
			local base=C(c+V(-3.85+(i-1)*3.85,.79,10.6))*R(0,math.pi,0)
			piece("Prestige"..i,game.HttpService:JSONEncode(f),base,function(m,an)
				local stand=make(m,"Halo",base*C(0,.1,0),1.49)
				stand.Material=Enum.Material.Neon
				stand.Color=require(shared.RarityCatalog).ById[f.Rarity].Accent
				local a=Looks.new(m,f,.82)
				Looks.pose(a,base,0,0,"idle")
				local title=f.FirstName.."  •  "..config.Jobs[f.Job].Label.."  •  "..require(shared.RarityCatalog).ById[f.Rarity].Label
				a.model:SetAttribute("Info",title)
				a.groups[1][1].CanQuery=true
				a.model.WorldPivot=base
				table.insert(an,{a,base,"display"})
			end)
		end
		for i,id in ipairs(s.decor) do
			local base=C(c+cat.DecorSpots[i])*C(0,.48,0)
			piece("Decor"..i,id..age,base,function(m)
				make(m,(id=="Fountain" or id=="Lamp") and id..age or id,base,.8)
			end,i*.05)
		end
	end
	for k,v in pairs(state.items) do
		if not live[k] then v.m:Destroy() state.items[k]=nil end
	end
	state.walkers,state.motion,state.age,state.lod=walkers,animated,age,lod
end
local zones={}
for i,c in ipairs(config.Plots) do zones[i]={c=c,items={}} end
local ocean=folder(visuals,"Récifs")
local activeKelp={}
local function underwater()
	local reefs=world:WaitForChild("Ambiance"):WaitForChild("Reefs")
	local sectors={}
	local function add(key)
		local info=reefs:GetAttribute(key)
		if info then
			local list=game.HttpService:JSONDecode(info)
			sectors[key]={points=list,pos=V(list[1][1],config.Ocean.Floor,list[1][2])}
		end
	end
	reefs.AttributeChanged:Connect(add)
	for key in pairs(reefs:GetAttributes()) do add(key) end
	while task.wait(.53) do
		local eye=workspace.CurrentCamera.CFrame.Position
		local kelp={}
		for key,s in pairs(sectors) do
			local dist=(s.pos-eye).Magnitude
			local radius=({245,340,426,535})[P.effective]
			if P.effective==1 then radius=radius*.86 end
			if dist<radius and not s.model then
				s.model=folder(ocean,key)
				s.kelp={}
				for i,v in ipairs(s.points) do
					local cf=C(v[1],config.Ocean.Floor,v[2])*R(0,i*1.6,0)
					local k=v[3]
					local part=make(s.model,k==0 and "Kelp" or "Reef"..k,cf,v[4]/100)
					if k==0 then table.insert(s.kelp,{part,cf}) end
					if i%12==0 then task.wait() end
				end
			elseif dist>radius+65 and s.model then
				s.model:Destroy()
				s.model,s.kelp=nil,nil
			end
			if s.kelp and dist<230 then
				for _,it in ipairs(s.kelp) do
					if (it[1].Position-eye).Magnitude<55+P.effective*29 then table.insert(kelp,it) end
				end
			end
		end
		activeKelp=kelp
	end
end
task.spawn(underwater)
local elapsed=0
game.RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt
	if elapsed<1/({9,16,23,30})[P.effective] then return end
	elapsed=0
	local t=os.clock()
	if P.motion then
		local char=player.Character
		local root=char and char:FindFirstChild("HumanoidRootPart")
		for i,it in ipairs(activeKelp) do
			if it[1].Parent then
				local d=root and (root.Position-it[1].Position) or Vector3.one*500
				local push=math.clamp(1-V(d.X,0,d.Z).Magnitude/12,0,1)*.067
				it[1]:PivotTo(it[2]*R(math.sin(t+i)*.017+push,0,math.cos(t*.8+i)*.02))
			end
		end
	end
	for _,s in ipairs(zones) do
		if not s.walkers or s.building then continue end
		for i,a in ipairs(s.walkers) do
			if P.motion and not P.reduced and ((workspace.CurrentCamera.CFrame.Position-(a.c+a.path[1].p)).Magnitude<135 or P.effective>=3) then move(a,t) end
		end
		if not P.motion or P.reduced then continue end
		for i,it in ipairs(s.motion) do
			local obj,base,kind=it[1],it[2],it[3]
			local w=t+i*1.73
			if kind=="display" then Looks.pose(obj,base*R(0,math.sin(t+i)*.3,0),t,0,"idle")
			elseif kind=="sign" then obj:PivotTo(base*R(0,0,w*.71))
			elseif kind=="orbit" then obj:PivotTo(base*R(0,t,0)*C(2.17,math.sin(w)*.4,0)*R(0,0,w))
			elseif kind=="halo" then obj:PivotTo(base*R(.12,t,.13))
			elseif kind=="spectrum" then obj.Color=Color3.fromHSV(t*.19%1,.86,1)
			elseif kind=="drone" then obj:PivotTo(base*R(0,w*.42,0)*C(14,math.sin(w)*2,0))
			elseif kind=="holo" then obj:PivotTo(base*C(0,.27*math.sin(w),0)*R(0,w*.7,0))
			elseif kind=="scope" then obj:PivotTo(base*R(0,math.sin(w*.44)*1.46,0))
			elseif kind=="wheel" then obj:PivotTo(base*R(0,w,0))
			elseif kind=="tree" then obj:PivotTo(base*R(math.sin(w)*.033,0,.02*math.cos(w)))
			elseif kind=="farm" then obj:PivotTo(base*C(0,.044*math.sin(2*w),0))
			elseif kind=="lit" then obj.Transparency=math.clamp(.38+math.sin(w*.38)*.7,0,1)
			elseif kind=="smoke" then
				local u=w%3/3
				obj.Transparency=.62+.38*u
				obj:PivotTo(base*C(u*1.6,u*3,0))
			end
		end
	end
end)
require(script.Parent.Soundscape).zones=zones -- habitants audibles
local blank={age=1,homes={},levels={},decor={}}
while task.wait(.32) do
	local eye=workspace.CurrentCamera.CFrame.Position
	local target=player:GetAttribute("CityFocus")
	local q=P.effective
	for i,s in ipairs(zones) do
		local d=(s.c-eye).Magnitude
		local observing=target==s.c
		local lod=if observing or d<110+q*24+(s.lod==3 and 12 or 0) then 3
			elseif d<215+q*33+(s.lod==2 and 15 or 0) then 2
			elseif d<430+(s.lod==1 and 14 or 0) then 1 else 0
		local physical=plots:FindFirstChild("Terrarium_"..i)
		local dome=physical and physical:FindFirstChild("Terrarium"..i)
		if dome then dome.LocalTransparencyModifier=(observing or lod>0) and 1 or 0 end
		local shell=s.model and s.model:FindFirstChild("Canopy",true)
		if shell then shell.LocalTransparencyModifier=observing and 1 or 0 end
		local f=cities:FindFirstChild("City_"..i)
		local raw=f and f:GetAttribute("CityState")
		local quality=(player:GetAttribute("MyPlot")==s.c and player:GetAttribute("PrivateVitrine") or "")..tostring(q)..tostring(P.shadows)..tostring(P.lights)..tostring(P.particles)..tostring(P.reduced)..tostring(P.motion)..tostring(P.fx)
		if not s.building and (lod~=s.lod or raw~=s.raw or quality~=s.quality) then
			s.nextQuality=quality
			s.building=true
			task.spawn(function()
				if lod==0 then
					if s.model then s.model:Destroy() end
					s.model,s.items,s.walkers,s.motion,s.age,s.lod=nil,{},nil,nil,nil,0
				else
					if not s.model then s.model=folder(visuals,"City_"..i) end
					local ok,err=pcall(rebuild,s,raw and game.HttpService:JSONDecode(raw) or blank,lod)
					if not ok then warn("[Lagon] "..tostring(err)) end
				end
				s.raw,s.quality,s.building=raw,quality,false
			end)
		end
	end
end
