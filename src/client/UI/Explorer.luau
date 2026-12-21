-- P7.9 : fiches de biome illustrees, carnet d'exploration et variantes regionales (24 = 4 biomes x 6 metiers).
local shared=game.ReplicatedStorage.FishAHuman
local A=require(shared.Atlas)
local B=require(shared.Biomes)
local cfg=require(shared.Config)
local FC=require(shared.FishingCatalog)
local R=require(shared.RarityCatalog)
local M=require(shared.MutationCatalog)
local T=require(script.Parent.UITheme)
local C=require(script.Parent.UIComponents)
local I=require(script.Parent.UIIcons)
local view=require(script.Parent.ModelViewport)
local portrait=require(script.Parent.HumanViewport)
local Buildings=require(script.Parent.Parent.BuildingAppearance)
local X={region=nil,page=1,book="Animals",pick=nil,age=1}

-- ===== Dioramas : l'illustration originale de chaque biome =====
local scenes={
	Start=function(_,add)
		add("Atoll0",-7,0,1,1.1) add("CoralGarden0",3,0,-2,.62) add("TidePlant0",-11,0,-5,.42) add("Coffer",9,0,4,.7,-.6)
		add("Swimmer3",-2,9,3,1.4,1.2) add("Fluke3",-4.6,9,2,1.4,1.2) add("Swimmer4",7,13,-3,1.3,2) add("Fin4L",6,13,-3,1.3,2) add("Fin4R",8,13,-3,1.3,2)
		add("Meadow0",0,0,3,.62)
	end,
	Ice=function(_,add)
		add("SnowRange",0,0,-20,.62) add("SnowDiner",-9,0,0,.82,.2) add("Igloo",8,0,3,.9,-.3) add("PolarLight",20,0,-4,.62)
		for i=-2,2 do add("Fir",i*7+2,0,-9,.9) end
		add("Penguin",-1,0,8,1.2,math.pi) add("Penguin",3,0,9.5,1,math.pi+.4) add("Snowman",13,0,8,.8,-.3) add("IceGround",0,-.2,0,.4)
	end,
	Jungle=function(_,add)
		add("SunTemple",0,0,-18,.72) add("TreeHouse",-15,0,-2,.62) add("Falls",14,0,-12,.62) add("Totem",6,0,6,.62) add("JungleMarket",-3,0,7,.6,.2)
		for i=0,3 do add("GiantFern",-20+i*13,0,8+i%2*3,.6,i) end
		add("GiantBloom",16,0,5,.8) add("Toucan",3,17,4,1.4,2.2) add("ToucanWingL",2.4,17,4,1.4,2.2) add("ToucanWingR",3.6,17,4,1.4,2.2) add("JungleGround",0,-.2,0,.36)
	end,
	Metropolis=function(_,add)
		add("Spire2",-13,0,-14,.55) add("Spire0",0,0,-17,.6) add("Spire1",13,0,-15,.56) add("HydroTower",-15,0,2,.42) add("NeonDiner",0,0,1,.72,.1) add("LabDome",15,0,2,.66)
		add("HoverCar",-6,.6,11,.8,1.57) add("HoverBus",7,.6,12,.8,1.57) add("NeonTree",9,0,8,.6) add("NeonTree",-10,0,9,.6) add("MetroGround",0,-.2,0,.34)
	end,
}
function X.diorama(parent,id,size,pos,o)
	o=o or {}
	o.size,o.pos=size,pos
	o.yaw=o.yaw or .32 o.pitch=o.pitch or .26 o.zoom=o.zoom or .86
	return view(parent,o,scenes[id] or scenes.Start)
end
function X.hasSheet(id) return scenes[id]~=nil end
local function info(p,id) for _,v in ipairs(p.explore.Regions) do if v.Id==id then return v end end end
local function clean(n) return (n:gsub("&","&amp;"):gsub("<","&lt;")) end

-- ===== Fiche de biome =====
function X.sheet(p,ui)
	local id=X.region or "Start"
	ui.chips(A.order,function(k) local r=info(p,k) return r and r.Discovered and B.Regions[k].Short or "???" end,function(k) return k==id end,function(k) X.region=k ui.top() end)
	local r,ri=B.Regions[id],info(p,id)
	local box=ui.panel(206)
	box.BackgroundColor3,box.BackgroundTransparency=T.Navy,0
	C.corner(box,18) C.stroke(box,r.Color:Lerp(T.Turq,.3),2)
	C.new("UIGradient",{Color=ColorSequence.new(r.Color:Lerp(T.Navy,.35),T.Navy),Rotation=70},box)
	local known=ri.Discovered
	X.diorama(box,id,UDim2.new(.46,0,1,-8),UDim2.fromOffset(6,4),{silhouette=not known})
	local function line(text,y,size,color,h) return C.text(box,{Text=text,TextSize=size,TextColor3=color or T.White,Position=UDim2.new(.48,0,0,y),Size=UDim2.new(.5,0,0,h or 22),FontFace=size>17 and T.FontHeavy or T.Font}) end
	line(known and r.Label or "Biome inconnu",10,25,T.White,30)
	line("Niveau de pêche conseillé : "..r.Level,42,16,T.Yellow)
	line(known and r.Text or "Nage jusqu’à ses côtes pour le découvrir.",64,14,T.Muted,36)
	line(ri.CanFish and "Pêche ouverte" or "Pour y pêcher : "..clean(ri.Conditions),102,14,ri.CanFish and T.Green or T.Red,36)
	line(("Découverte %d %%   •   %d prises"):format(ri.Completion,ri.Captures),143,15,T.Turq)
	C.meter(box,ri.Completion/100,UDim2.new(.48,0,0,7),UDim2.new(.48,0,0,168),T.Yellow)
	if known then
		ui.row({icon="Carte",title="S’y rendre",sub="Boussole ou voyage rapide",height=56,actionWidth=124,actions={
			{text="Boussole",style="card",fn=function() ui.setDestination(id) end},
			{text=ri.CanTravel and "Voyager" or "Verrouillé",style=ri.CanTravel and "turq" or "grey",lock=not ri.CanTravel,fn=ri.CanTravel and function() ui.travel(id) end or nil}}})
	end
	ui.note("Métiers et tenues exclusives",24,T.Turq)
	local grid=ui.grid(3,118)
	local names=A[id]
	for i,job in ipairs(cfg.JobOrder) do
		local got=ri.Jobs and ri.Jobs[job]
		local card,hit=C.button(grid,{style="card",radius=16,order=i,onClick=function() X.pick=id.."|"..job ui.openScreen("HumanDex","Variantes") end})
		C.stroke(hit,got and T.Yellow or T.CardStroke,got and 2.5 or 1.5)
		local vp=portrait(hit,{Job=job,Region=id,Rarity="Common",Mutation="None",SkinId=i*7},UDim2.new(.44,0,1,-6),UDim2.fromOffset(3,3))
		if not got then vp.ImageTransparency=.35 vp:SetAttribute("Voile",true) end
		C.text(hit,{Text=names and names[i] or cfg.Jobs[job].Label,TextSize=15,FontFace=T.FontHeavy,Position=UDim2.new(.46,0,0,24),Size=UDim2.new(.52,0,0,38)})
		C.text(hit,{Text=got and "Capturé" or "À capturer",TextSize=14,TextColor3=got and T.Green or T.Muted,Position=UDim2.new(.46,0,0,66),Size=UDim2.new(.52,0,0,20)})
	end
	ui.note("Appâts et canne conseillés",24,T.Turq)
	local lure=r.Lure and FC.Consumables[r.Lure]
	local rod for rid,v in pairs(FC.Rods) do if v.Region==id then rod=v end end
	if lure then ui.row({icon="Pizza",title=lure.Label,sub=lure.Hint,height=56,actions={{text="Boutique",style="yellow",fn=function() ui.openScreen("Boutique") end}}}) end
	if rod then ui.row({icon="Peche",title=rod.Label,sub="Faite pour ce biome : traction réduite et remontée plus vive",height=56,actions={{text="Boutique",style="yellow",fn=function() ui.openScreen("Boutique") end}}}) end
	if not lure then ui.row({icon="Pizza",title="Tous les appâts de métier",sub="La plage est idéale pour apprendre : chaque appât attire son métier.",height=56}) end
	ui.note("Meilleure capture ici",24,T.Turq)
	local b=ri.Best
	if b then
		local rank=R.ById[b.Rarity]
		local f=ui.panel(120) f.BackgroundTransparency=0 f.BackgroundColor3=T.Card C.corner(f,16) C.stroke(f,rank.Accent,2)
		portrait(f,b,UDim2.fromOffset(120,116),UDim2.fromOffset(4,2))
		C.text(f,{Text=(b.FirstName or "Inconnu").."  •  "..cfg.Jobs[b.Job].Label,TextSize=21,FontFace=T.FontHeavy,Position=UDim2.fromOffset(134,22),Size=UDim2.new(1,-146,0,28)})
		C.text(f,{Text=("%s   •   ×%.2f"):format(rank.Label,b.Mult),TextSize=17,TextColor3=rank.Accent,Position=UDim2.fromOffset(134,56),Size=UDim2.new(1,-146,0,24)})
	else ui.note("Aucune prise pour l’instant.") end
	ui.note("Objectifs",24,T.Turq)
	for _,o in ipairs(ri.Objectives) do
		ui.row({icon=o.Done and "Coquillage" or "Exploration",title=known and o.Text or "???",sub=o.Progress or "",height=50,actions=o.Done and {{text="Accompli",style="turq"}} or nil})
	end
end

-- ===== Carnet d'exploration =====
local parts={[4]={"Fin4L","Fin4R"},[5]={"Fin5L","Fin5R"},[8]={"Fin8L","Fin8R"},[6]={"Arms6"},[9]={"Arms9"}}
local offs={[14]=1.9,[15]=3.15,[16]=2.05,[17]=1.5,[18]=1.25}
local sky={[20]="Gull",[21]="Penguin",[22]="Toucan",[23]="Parrot",[24]="Butterfly",[25]="SkyDrone"}
function X.animal(parent,index,size,pos,hidden)
	return view(parent,{size=size,pos=pos,yaw=2.35,pitch=.2,zoom=1.02,silhouette=hidden},function(_,add)
		if sky[index] then
			local n=sky[index]
			local y=n=="Penguin" and 1.85 or .1
			local d=n=="Penguin" and .7 or n=="SkyDrone" and 0 or .34
			add(n) add(n.."WingL",-d,n=="SkyDrone" and 0 or y) add(n.."WingR",d,n=="SkyDrone" and 0 or y)
			return
		end
		local k=index-1
		add("Swimmer"..k)
		if parts[k] then
			for i,name in ipairs(parts[k]) do add(name,#parts[k]==2 and (i==1 and -.79 or .79) or 0,0,#parts[k]==2 and -.45 or 0) end
		elseif k~=7 then add("Fluke"..k,0,0,offs[k] or 1.94) end
	end)
end
function X.journal(p,ui)
	local ex=p.explore
	local animals,places=0,0
	for _ in pairs(ex.Animals or {}) do animals+=1 end
	for _ in pairs(ex.Places or {}) do places+=1 end
	ui.chips({"Animals","Places"},function(k) return k=="Animals" and ("Animaux  %d / %d"):format(animals,#A.animals) or ("Lieux  %d / %d"):format(places,#A.sites) end,
		function(k) return X.book==k end,function(k) X.book,X.page=k,1 ui.top() end)
	local isA=X.book=="Animals"
	local list=isA and A.animals or A.sites
	local per=9
	local pages=math.ceil(#list/per)
	X.page=math.clamp(X.page,1,pages)
	local grid=ui.grid(3,112)
	for i=(X.page-1)*per+1,math.min(#list,X.page*per) do
		local v=list[i]
		local date=isA and ex.Animals[tostring(i)] or not isA and ex.Places[v.name]
		local _,hit=C.button(grid,{style="card",radius=16,order=i,onClick=function()
			if isA then return end
			if date then ui.track(v.name,v.p) end
		end})
		C.stroke(hit,date and T.Turq or T.CardStroke,date and 2 or 1.2)
		if isA then X.animal(hit,i,UDim2.new(.5,0,1,-8),UDim2.fromOffset(2,4),not date)
		else view(hit,{size=UDim2.new(.5,0,1,-8),pos=UDim2.fromOffset(2,4),silhouette=not date,yaw=.5,pitch=.3,zoom=.9},function(_,add) add(game.ReplicatedStorage.LagoonKit:FindFirstChild(v.key.."_L") and v.key.."_L" or v.key) end) end
		C.text(hit,{Text=date and (isA and v or v.name) or "???",TextSize=15,FontFace=T.FontHeavy,Position=UDim2.new(.51,0,0,14),Size=UDim2.new(.47,0,0,40)})
		local where=""
		if isA then
			local t={}
			for _,id in ipairs(A.order) do
				if (i>=20 and table.find(A.sky[id],i)) or (i<20 and table.find(A.habitats[id],i-1)) then table.insert(t,B.Regions[id].Short) end
			end
			where=A.roaming[i-1] and "Tout l’océan" or table.concat(t,", ")
		else where=B.Regions[v.region].Short end
		C.text(hit,{Text=where,TextSize=12,TextColor3=T.Muted,Position=UDim2.new(.51,0,0,56),Size=UDim2.new(.47,0,0,30)})
		C.text(hit,{Text=date and (isA and os.date("!%d/%m/%Y",date) or "Y aller ›") or "À observer",TextSize=12,TextColor3=date and T.Yellow or T.Muted,Position=UDim2.new(.51,0,1,-26),Size=UDim2.new(.47,0,0,18)})
	end
	ui.chips({"‹  Précédent",("Page %d / %d"):format(X.page,pages),"Suivant  ›"},function(k) return k end,function() return false end,function(k)
		if k:find("Préc") then X.page=(X.page-2)%pages+1 elseif k:find("Suiv") then X.page=X.page%pages+1 end ui.top()
	end)
	ui.note("Approche-toi d’un animal ou d’un lieu et regarde-le pour remplir une page. Cadeaux tous les quelques croquis.",36)
end

-- ===== Variantes =====
function X.house(parent,f,age,size,pos)
	return view(parent,{size=size,pos=pos,yaw=.42,pitch=.2,zoom=1.02},function(model,add)
		local k=table.find(cfg.JobOrder,f.Job) or 1
		local body=add("Home"..age..(k%3))
		add(cfg.JobOrder[k])
		Buildings.apply(model,body,{},CFrame.new(),1,{1,f.Job,f.Mutation or "None",1,f.Rarity or "Common",0,f.FirstName or "",f.Region},age,k%3,true)
	end)
end
function X.variants(album,ui)
	local all=album.variants or {}
	if X.pick then
		local id,job=X.pick:match("^(.-)|(.+)$")
		local v=all[X.pick]
		local f=v and v.Best or {Job=job,Region=id,Rarity="Common",Mutation="None",SkinId=table.find(cfg.JobOrder,job)*7}
		local i=table.find(cfg.JobOrder,job)
		local rank=R.ById[f.Rarity] or R.List[1]
		local box=ui.panel(226) box.BackgroundTransparency=0 box.BackgroundColor3=T.Card C.corner(box,18) C.stroke(box,v and rank.Accent or T.CardStroke,2)
		portrait(box,f,UDim2.new(.28,0,1,-6),UDim2.fromOffset(4,3))
		X.house(box,f,X.age,UDim2.new(.36,0,1,-6),UDim2.new(.28,0,0,3))
		local function line(t,y,sz,col,h) C.text(box,{Text=t,TextSize=sz,TextColor3=col or T.White,Position=UDim2.new(.65,0,0,y),Size=UDim2.new(.33,0,0,h or 24),FontFace=sz>17 and T.FontHeavy or T.Font}) end
		line(A[id] and A[id][i] or cfg.Jobs[job].Label,14,21,T.White,52)
		line(B.Regions[id].Label,68,15,T.Turq)
		local found=0 if v then for _ in pairs(v.Found) do found+=1 end end
		line(v and (v.Count.." capture(s)  •  "..found.." / 64") or "Jamais capturé",92,15,T.Muted)
		line(v and ("Record : %s ×%.2f"):format(rank.Label,f.Mult or 1) or "Appât conseillé : "..(B.Regions[id].Lure and FC.Consumables[B.Regions[id].Lure].Label or "métier"),116,15,v and rank.Accent or T.Muted,40)
		ui.chips({1,2,3},function(k) return "Maison • "..B.AgeLabels[k] end,function(k) return X.age==k end,function(k) X.age=k ui.redraw() end)
		if v then
			ui.note("Raretés et mutations trouvées dans ce biome",24,T.Turq)
			local g=ui.grid(4,44)
			local rows={}
			for pair,n in pairs(v.Found) do local a,b=pair:match("^(.-)|(.+)$") if R.ById[a] and M.ById[b] then table.insert(rows,{R.ById[a],M.ById[b],n}) end end
			table.sort(rows,function(a,b) if a[1].Stars~=b[1].Stars then return a[1].Stars>b[1].Stars end return a[2].Id<b[2].Id end)
			for k=1,math.min(#rows,24) do
				local cell=C.new("Frame",{BackgroundColor3=T.Navy,LayoutOrder=k},g) C.corner(cell,10) C.stroke(cell,rows[k][1].Accent,1.5)
				C.text(cell,{Text=rows[k][1].Label.."\n"..rows[k][2].Label.."  ×"..rows[k][3],TextSize=12,TextColor3=rows[k][1].Accent,Size=UDim2.new(1,-10,1,0),Position=UDim2.fromOffset(6,0)})
			end
		end
		ui.chips({"‹  Toutes les variantes"},function(k) return k end,function() return false end,function() X.pick=nil ui.top() end)
		return
	end
	local have=0 for _ in pairs(all) do have+=1 end
	ui.note(("%d / 24 variantes  •  touche une carte pour voir le personnage et sa maison en 3D"):format(have),26,T.Turq)
	ui.chips(A.order,function(k) return B.Regions[k].Short end,function(k) return (X.region or "Start")==k end,function(k) X.region=k ui.top() end)
	local id=X.region or "Start"
	local grid=ui.grid(3,132)
	for i,job in ipairs(cfg.JobOrder) do
		local key=id.."|"..job
		local v=all[key]
		local rank=v and v.Best and R.ById[v.Best.Rarity]
		local _,hit=C.button(grid,{style="card",radius=16,order=i,onClick=function() X.pick=key ui.top() end})
		C.stroke(hit,rank and rank.Accent or T.CardStroke,v and 2.5 or 1.3)
		local vp=portrait(hit,v and v.Best or {Job=job,Region=id,Rarity="Common",Mutation="None",SkinId=i*7},UDim2.new(.46,0,1,-6),UDim2.fromOffset(3,3))
		if not v then vp.ImageTransparency=.45 end
		local found=0 if v then for _ in pairs(v.Found) do found+=1 end end
		C.text(hit,{Text=A[id] and A[id][i] or cfg.Jobs[job].Label,TextSize=15,FontFace=T.FontHeavy,Position=UDim2.new(.47,0,0,18),Size=UDim2.new(.51,0,0,40)})
		C.text(hit,{Text=v and rank.Label or "À capturer",TextSize=14,TextColor3=rank and rank.Accent or T.Muted,Position=UDim2.new(.47,0,0,62),Size=UDim2.new(.51,0,0,20)})
		C.text(hit,{Text=found.." / 64",TextSize=13,TextColor3=T.Turq,Position=UDim2.new(.47,0,0,86),Size=UDim2.new(.51,0,0,18)})
	end
end
return X
