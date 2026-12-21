-- P7.11 : gestionnaire audio central. Groupes imbriques, filtres eau/verre/profondeur, couches fondues, voix 3D reutilisees et limitees.
local H=game:GetService("SoundService")
local P=require(script.Parent.UI.Preferences)
local Sfx=require(script.Parent.UI.Sfx)
local Theme=require(script.Parent.Theme)
local bank=require(script.Parent.SoundBank)
local shared=game.ReplicatedStorage.FishAHuman
local Rar=require(shared.RarityCatalog)
local cfg=require(shared.Config)
local B=require(shared.Biomes)
local player=game.Players.LocalPlayer
local V=Vector3.new
local S={bank=bank,groups={},loops={},clock=0,duck=0,duckLevel=.25,active=0,padLevel=.3}
-- groupe technique -> reglage du joueur
local setting={master="sound",ambience="ambience",sea="ambience",air="ambience",swim="fishing",fauna="fauna",fishing="fishing",reveal="fishing",interface="interface",others="others",theme="music",town="ambience"}
local function newGroup(k,parent)
 local g=Instance.new("SoundGroup") g.Name="Mix_"..k g.Volume=0 g.Parent=parent or H S.groups[k]=g return g
end
local function effect(class,group,props)
 local e=Instance.new(class) for k,v in pairs(props or {}) do e[k]=v end e.Parent=S.groups[group] return e
end
function S.off(k) return (P[setting[k]] or 1)<=.01 or P.sound<=.01 end

-- ===== Voix ponctuelles : un petit reservoir par son, jamais plus de N voix secondaires a la fois =====
local pools={}
local priority={fishing=true,interface=true,reveal=true,theme=true}
local rng=Random.new()
local function voice(name,spatial)
 local key=name..(spatial and "@" or "")
 local pool=pools[key] if not pool then pool={} pools[key]=pool end
 for _,v in ipairs(pool) do if not v.busy then return v end end
 local d=bank[name]
 local most=d[1]=="theme" and 7 or 3
 if #pool>=most then
  local old=pool[1] for _,v in ipairs(pool) do if v.at<old.at then old=v end end
  old.s:Stop() return old
 end
 local s=Instance.new("Sound") s.Name="FAH_"..name s.SoundGroup=S.groups[d[1]]
 local v={s=s,at=0,group=d[1]}
 if spatial then
  local at=Instance.new("Attachment") at.Name="Voix" at.Parent=workspace.Terrain
  s.RollOffMode=Enum.RollOffMode.InverseTapered
  s.RollOffMinDistance,s.RollOffMaxDistance=d[4] and d[4].min or 10,d[4] and d[4].max or 80
  s.Parent=at v.at3=at
 else s.Parent=H end
 table.insert(pool,v)
 return v
end
function S.play(name,o)
 o=o or {}
 local d=bank[name]
 if not d or S.off(d[1]) then return end
 local eye=workspace.CurrentCamera.CFrame.Position
 if o.at then
  if (o.at-eye).Magnitude>(d[4] and d[4].max or 80) then return end
  if not priority[d[1]] and S.active>=({7,10,14,18})[P.effective] then return end
 end
 local v=voice(name,o.at~=nil)
 local s=v.s
 local ids=d[3]
 local id="rbxassetid://"..ids[o.pick or rng:NextInteger(1,#ids)]
 if s.SoundId~=id then s.SoundId=id end
 s.Volume=d[2]*(o.vol or 1)*(o.exact and 1 or rng:NextNumber(.86,1.08))
 s.PlaybackSpeed=(o.pitch or 1)*(o.exact and 1 or rng:NextNumber(.94,1.07))
 local x=d[4]
 if x and x.from then s.PlaybackRegionsEnabled=true s.PlaybackRegion=NumberRange.new(x.from,x.to) end
 if v.at3 then v.at3.WorldPosition=o.at end
 v.busy,v.at=true,os.clock()
 local stamp=v.at
 if not priority[d[1]] then S.active+=1 v.counted=true end
 s:Play()
 local span=x and x.from and (x.to-x.from) or s.TimeLength>0 and s.TimeLength or 4
 task.delay(math.min(16,span/math.max(.1,s.PlaybackSpeed))+.05,function()
  if v.at~=stamp then return end
  v.busy=false
  if v.counted then S.active-=1 v.counted=nil end
 end)
 return v
end

-- ===== Couches continues : creees a l'approche, fondues, liberees quand elles se taisent =====
function S.layer(name,goal,pitch,at)
 local L=S.loops[name]
 local d=bank[name]
 if not L then
  if goal<.02 or S.off(d[1]) then return end
  local s=Instance.new("Sound") s.Name="FAH_"..name s.SoundGroup=S.groups[d[1]] s.SoundId="rbxassetid://"..d[3][1] s.Looped=true s.Volume=0
  L={s=s,quiet=0}
  if at then
   L.at=Instance.new("Attachment") L.at.Name="Couche" L.at.Parent=workspace.Terrain
   s.RollOffMode=Enum.RollOffMode.InverseTapered s.RollOffMinDistance,s.RollOffMaxDistance=d[4].min,d[4].max s.Parent=L.at
  else s.Parent=H end
  s.TimePosition=rng:NextNumber(0,8) s:Play() S.loops[name]=L
 end
 if at then L.at.WorldPosition=at end
 L.s.Volume+=(goal*d[2]-L.s.Volume)*math.min(1,S.step*1.35)
 if pitch then L.s.PlaybackSpeed+=(pitch-L.s.PlaybackSpeed)*math.min(1,S.step*3) end
 L.quiet=(goal<.02 and L.s.Volume<.006) and L.quiet+S.step or 0
 if L.quiet>7 then (L.at or L.s):Destroy() S.loops[name]=nil end
end
local function duck(level,seconds) S.duckLevel=level S.duck=math.max(S.duck,S.clock+seconds) end
S.setDuck=duck

-- ===== Signatures de rarete : { delai, son, volume, hauteur } ; « n » = note du theme jouee au carillon =====
local function phrase(list,scale,soft)
 for _,e in ipairs(list) do
  task.delay(e[1]*(scale or 1),function()
   local vol=(e[3] or 1)*(soft and .55 or 1)
   if type(e[2])=="number" then Theme.note(e[5] or "mallet",e[2],vol*1.5) else S.play(e[2],{vol=vol,pitch=e[4] or 1,exact=true}) end
  end)
 end
end
local signature={
 Common={{0,77,.7}},
 Uncommon={{0,72,.7},{.1,77,.8}},
 Rare={{0,72,.8},{.1,77,.8},{.2,81,.9},{.22,"ring",.7}},
 Epic={{0,72,.8},{.09,77,.8},{.18,81,.9},{.3,84,1},{.3,"boom",.5,1.2},{.32,"sparkle",.8}},
 Legendary={{0,65,1},{0,72,1},{.16,77,1},{.32,81,1},{.5,84,1.1},{.5,89,.9},{.5,"gong",.6,1.25},{.52,"sparkle",1},{.62,"coins",.8},{.95,84,.7},{1.1,89,1}},
 Mythic={{0,"boom",1,.8},{.02,"gong",1,.8},{.1,65,1},{.24,72,1},{.38,77,1.1},{.52,81,1.1},{.7,89,1.1},{.7,84,1},{.72,"stinger",1},{.9,"shimmer",1},{1.4,"sparkle",.8}},
 Divine={{0,"angels",1.3,1.02},{.04,"boom",1.1,.7},{.1,"gong",.8,1.5},{.3,77,1},{.5,81,1},{.7,84,1.1},{.95,89,1.2},{.95,93,.8},{1,"sparkle",1,1.1},{1.5,"glow",1.1},{1.8,"angels",.7,1.27}},
 Secret={{0,"boom",1.3,.5},{.1,"cosmos",1.3,.6},{.55,58,1,nil,"bell"},{.8,64,1,nil,"bell"},{1.05,70,1,nil,"bell"},{1.3,76,1.1,nil,"bell"},{1.32,"stinger",1.1,.75},{1.7,"gong",1,.6},{2.05,77,1.2},{2.2,81,1.2},{2.35,84,1.2},{2.6,89,1.3},{2.62,"shimmer",1.2,.8}},
}
local mutationSound={
 Golden={{0,"coins",1},{.12,"ring",.8,1.5},{.24,"ring",.6,2}},Giant={{0,"boom",1.1,.55},{.35,"boom",.6,.45}},Crystal={{0,"ring",1,1.2},{.16,"glow",1,1.2},{.4,"ring",.6,1.8}},
 Rainbow={{0,72,.7,nil,"bell"},{.08,74,.7,nil,"bell"},{.16,76,.7,nil,"bell"},{.24,79,.7,nil,"bell"},{.32,81,.7,nil,"bell"},{.4,84,.8,nil,"bell"},{.45,"sparkle",.7,1.2}},
 Ghost={{0,"ghost",1.2,.7},{.5,"angels",.35,.7}},Cosmic={{0,"cosmos",1,.8},{.3,"shimmer",.7,1.4}},Singularity={{0,"suck",1.2,.55},{.7,"boom",1,.4},{.8,"cosmos",.8,.5}},
}
function S.reveal(d)
 local f=d.fiche
 local rank=Rar.ById[f.Rarity] or Rar.List[1]
 local n=rank.Stars
 local soft=P.soft or P.reduced
 local delayed=(not P.reduced and n>=6) and rank.Duration*.53*.79 or 0
 -- le suspense n'existe que pour les vraies prises exceptionnelles : aucun faux signal sur une prise ordinaire
 duck(n>=6 and (n==8 and .04 or .12) or n>=4 and .3 or .55,delayed+1.2+n*.42)
 if delayed>0 then
  if n==8 then S.play("suck",{vol=1.1,pitch=.6,exact=true}) else S.play("swell",{vol=soft and .4 or 1,pitch=n==7 and 1.25 or 1.05,exact=true}) end
  for i=0,3 do task.delay(delayed*(i/4),function() S.play("pulse",{vol=.5+.2*i,pitch=.8+.08*i,exact=true}) end) end
 end
 task.delay(delayed,function()
  phrase(signature[rank.Id] or signature.Common,1,soft)
  local m=mutationSound[f.Mutation]
  if m then task.delay(n>=6 and 1.5+n*.12 or .34+n*.07,function() phrase(m,1,soft or n>=6) end) end
  if d.isNew then task.delay(1+n*.16,function() S.play("good",{vol=.7}) end) end
 end)
end

-- ===== Interface et evenements =====
local ui={
 tap=function() S.play("tap",{pitch=1.5}) end,open=function() S.play("open",{pitch=1.35}) S.play("tap",{pitch=1.1}) end,close=function() S.play("close",{pitch=1.15}) end,
 place=function() phrase({{0,72,.7},{.12,77,.8},{.24,84,.9},{.26,"glow",.7}}) end,
 animal=function() phrase({{0,77,.6},{.1,81,.6},{.12,"good",.5}}) end,
 arrival=function() S.calm=S.clock+4 duck(.3,4) phrase({{0,"swell",.5,1.5},{.5,65,1},{.5,72,.9},{.75,77,1},{1,81,1},{1.3,84,1.1},{1.32,"sparkle",.9},{1.34,"gong",.35,1.5}}) end,
}
Sfx.play=function(name,data) if ui[name] then ui[name](data) elseif bank[name] then S.play(name) end end

local fishing={phase="idle",tension=0,pulse=0,creak=0}
local function listen()
 local remotes=game.ReplicatedStorage:WaitForChild("FAHRemotes")
 local last
 local function total(p)
  local lv=0 for _,b in pairs(p.buildings or {}) do lv+=type(b)=="table" and (b.Level or b.level or 0) or tonumber(b) or 0 end
  local tech=0 for _ in pairs(p.civ and (p.civ.Tech or p.civ.Techs or p.civ.techs) or {}) do tech+=1 end
  local mis=0 for _,m in pairs(p.missions or {}) do if type(m)=="table" and (m.Claimed or m.Done) then mis+=1 end end
  return {level=p.fisher and p.fisher.Level or 1,coins=p.coins or 0,homes=p.installed or 0,build=lv,age=p.civ and (p.civ.Age or p.civ.age) or 1,tech=tech,mission=mis,bait=p.special or p.bait}
 end
 remotes:WaitForChild("State").OnClientEvent:Connect(function(s)
  local ph=s.phase
  if ph=="approach" then
   fishing.phase=ph S.play("cast") S.play("line",{vol=.9})
   task.delay(.46,function() S.play("land") end)
  elseif ph=="examine" then fishing.phase=ph S.play("notice",{pitch=.75}) task.delay(.12,function() S.play("notice",{pitch=1}) end)
  elseif ph=="tension" then
   if fishing.phase~="tension" then S.play("bite") S.play("surge",{vol=.7}) duck(.45,1.2) fishing.stage=nil end
   if s.surgeWarn and not fishing.warn then phrase({{0,72,.9},{.09,77,1},{.18,84,1.1}}) end
   if s.surge and not fishing.surge then S.play("surge") S.play("flee",{vol=.5}) end
   if fishing.stage~=s.stage and s.stage=="tired" then S.play("tired",{vol=.8}) end
   if fishing.danger and s.tension<.72 then fishing.danger=false S.play("relief") end
   if s.tension>.85 then fishing.danger=true end
   fishing.phase,fishing.tension,fishing.stage,fishing.warn,fishing.surge,fishing.progress=ph,s.tension,s.stage,s.surgeWarn,s.surge,s.progress
  elseif ph=="captureCard" then fishing.won=os.clock() S.play("haul") task.delay(.18,S.reveal,s)
  elseif ph=="idle" then
   local before,t=fishing.phase,fishing.tension
   fishing.phase,fishing.tension,fishing.warn,fishing.surge,fishing.danger="idle",0,false,false,false
   if before=="tension" then task.delay(.16,function()
    if fishing.won and os.clock()-fishing.won<.6 then return end
    if t>.8 then S.play("snap") S.play("flee",{vol=.6}) phrase({{.12,70,.6},{.3,65,.6}})
    else S.play("flee") phrase({{.1,72,.5},{.26,67,.5}}) end
   end) end
  elseif ph=="profile" then
   local now=total(s)
   if last then
    if now.age>last.age then duck(.15,4) phrase({{0,"swell",.8,1.6},{.7,65,1},{.8,72,1},{.95,77,1},{1.1,81,1},{1.35,89,1.2},{1.35,"gong",.8,1.2},{1.4,"sparkle",1}})
    elseif now.level>last.level then phrase({{0,"level",1},{.1,72,.8},{.2,77,.8},{.3,81,.9},{.42,84,1}})
    elseif now.build>last.build then S.play("build") task.delay(.35,function() S.play("build",{pitch=1.12}) S.play("good",{vol=.8}) end)
    elseif now.tech>last.tech then S.play("tech") S.play("good")
    elseif now.mission>last.mission then phrase({{0,"good",1},{.1,77,.8},{.22,84,.9}})
    elseif now.homes>last.homes then S.play("door",{}) phrase({{.1,"build",.7},{.3,72,.7},{.42,77,.8}})
    elseif now.coins<last.coins-4 then S.play("buy")
    elseif now.coins>last.coins+8 and not (fishing.won and os.clock()-fishing.won<3) then S.play("coin")
    elseif now.bait~=last.bait then S.play("bait") end
   end
   last=now
  end
 end)
 remotes:WaitForChild("Msg").OnClientEvent:Connect(function(t)
  if type(t)=="string" and S.clock>(S.calm or 0) and fishing.phase~="tension" then
   local low=t:lower()
   for _,w in ipairs({"verrouill","requis","manque","impossible","indisponible","pas assez","d'abord","d’abord","aucune ","trop loin","pleine"}) do if low:find(w,1,true) then S.play("no",{pitch=.8}) break end end
  end
 end)
 -- lignes des autres joueurs : dans l'espace, a volume reduit, jamais plein ecran
 workspace:WaitForChild("FAH_World").ChildAdded:Connect(function(p)
  if p.Name~="Bait" then return end
  task.defer(function()
   if not p.Parent or p:GetAttribute("Owner")==player.UserId then return end
   local pos=p.Position
   S.play("other",{at=pos})
   p.Destroying:Once(function() S.play("otherwin",{at=pos,vol=.6}) end)
  end)
 end)
end

-- ===== Boucle centrale =====
local function near(id,p,reach)
 local r=B.Regions[id]
 local dx=math.max(0,math.abs(p.X-r.Center.X)-r.Size.X/2)
 local dz=math.max(0,math.abs(p.Z-r.Center.Z)-r.Size.Z/2)
 local u=1-math.clamp(math.sqrt(dx*dx+dz*dz)/reach,0,1)
 return u*u*(3-2*u)
end
local caves={Grotto=true,CavernPass=true,IceCave=true,SeaTube=true}
local jobsound={{"dig","dig"},{"fry","spoon"},{"paper","keys"},{"hammer","saw"},{"glass","servo"},{"flask","beeps"}}
function S.start(O)
 newGroup("master")
 for _,k in ipairs({"ambience","fishing","interface","fauna","others","theme","reveal","swim","town"}) do newGroup(k,S.groups.master) end
 newGroup("sea",S.groups.ambience) newGroup("air",S.groups.ambience)
 local airEq=effect("EqualizerSoundEffect","air") local seaEq=effect("EqualizerSoundEffect","sea") local themeEq=effect("EqualizerSoundEffect","theme")
 local faunaEq=effect("EqualizerSoundEffect","fauna") local townEq=effect("EqualizerSoundEffect","town")
 local hall=effect("ReverbSoundEffect","sea",{DecayTime=3.6,Density=1,Diffusion=1,DryLevel=0,WetLevel=-60})
 effect("ReverbSoundEffect","theme",{DecayTime=2.4,Density=1,Diffusion=.9,DryLevel=0,WetLevel=-13})
 effect("ReverbSoundEffect","fauna",{DecayTime=4,Density=1,Diffusion=1,DryLevel=0,WetLevel=-9})
 effect("CompressorSoundEffect","master",{Threshold=-14,Ratio=5,Attack=.02,Release=.25,GainMakeup=0})
 Theme.start(S)
 listen()
 -- sons essentiels au jeu charges en premier ; les ambiances de biome attendent l'approche
 task.spawn(function()
  local list={}
  for name,d in pairs(bank) do if d[1]=="fishing" or d[1]=="interface" or d[1]=="reveal" or d[1]=="theme" or d[1]=="swim" then
   for _,id in ipairs(d[3]) do local s=Instance.new("Sound") s.Name="FAH_pre" s.SoundId="rbxassetid://"..id table.insert(list,s) end
  end end
  game:GetService("ContentProvider"):PreloadAsync(list)
  S.ready=true
  task.wait(20) for _,s in ipairs(list) do s:Destroy() end
 end)
 local speed,heading,was,lastStroke,sprint,rustle=0,Vector3.zAxis,nil,0,false,0
 local nextEvent={}
 local function every(key,a,b,t) if (nextEvent[key] or 0)>t then return false end local first=nextEvent[key]==nil nextEvent[key]=t+rng:NextNumber(a,b) return not first end
 local cool=setmetatable({},{__mode="k"})
 local heard=0
 local cave,muffle=0,0
 local acc=0
 local function tick(t,step)
  S.step=step
  local eye=workspace.CurrentCamera.CFrame.Position
  local uw=math.clamp((9-eye.Y)/4,0,1) -- 1 = sous la surface
  local depth=math.clamp((8-eye.Y)/160,0,1)
  local above=1-uw
  local zone,dist=O.A.zone(eye)
  local stream=O.flow(eye).Magnitude
  local night=1-O.light
  muffle+=(uw-muffle)*math.min(1,step*4)
  local duckNow=S.duck>S.clock and S.duckLevel or 1
  local fight=fishing.phase=="tension"
  for k,g in pairs(S.groups) do
   local v=P[setting[k]] or 1
   if k=="sea" or k=="air" then v=1 end
   if k=="ambience" or k=="theme" or k=="town" or k=="fauna" then v*=duckNow end
   if fight and (k=="ambience" or k=="fauna" or k=="town") then v*=.5 end
   if k=="theme" then v*=1.05-.2*depth end
   if k=="reveal" and P.soft then v*=.6 end
   g.Volume+=(v-g.Volume)*math.min(1,step*(duckNow<1 and 9 or 2.2))
  end
  -- filtres : l'eau etouffe l'exterieur, la profondeur assombrit tout
  airEq.HighGain=-42*muffle airEq.MidGain=-17*muffle airEq.LowGain=2*muffle
  seaEq.HighGain=-4-26*depth seaEq.MidGain=-9*depth seaEq.LowGain=4*depth
  themeEq.HighGain=-3*muffle-13*depth themeEq.MidGain=-3*depth
  faunaEq.HighGain=-14*depth
  local w={} for _,id in ipairs(O.A.order) do w[id]=near(id,eye,id=="Metropolis" and 330 or 240) end
  -- eau
  S.layer("under",uw*(.55+.45*depth),1-.22*depth) S.layer("abyss",uw*depth*depth*1.1) S.layer("bubbles",uw*(.35+.3*math.sin(t*.07)))
  S.layer("rush",uw*math.clamp(stream/11,0,1.4),.62+stream*.03)
  S.layer("surf",math.clamp(1-math.abs(eye.Y-8)/46,0,1)*(.3+.7*math.max(w.Start,w.Jungle*.8,w.Ice*.5)))
  -- grottes
  local inCave=0
  for _,s in ipairs(O.A.sites) do if caves[s.key] then inCave=math.max(inCave,1-math.clamp(((s.p-eye).Magnitude-(s.r or 18)*.7)/34,0,1)) end end
  cave+=(inCave-cave)*math.min(1,step*2)
  hall.WetLevel=-60+58*math.sqrt(cave) S.layer("drip",cave)
  -- biomes
  local day=O.light
  S.layer("gulls",w.Start*day*(.25+.75*above)) S.layer("palms",above*(w.Start*.8+w.Jungle)) S.layer("diner",w.Start*(.4+.6*above),1,B.Regions.Start.Center+V(0,14,10))
  S.layer("wind",w.Ice*(.3+.7*above)*(1+.35*math.sin(t*.13))+above*.12) S.layer("birds",w.Jungle*day) S.layer("parrots",w.Jungle*day*.7) S.layer("crickets",night*(w.Jungle+.4*w.Start))
  S.layer("falls",w.Jungle>.02 and 1 or 0,1,B.Regions.Jungle.Center+V(0,16,26)) S.layer("rain",w.Jungle*math.clamp(math.sin(t*.021)*2-1,0,1))
  S.layer("city",w.Metropolis*(1-.35*night)) S.layer("plaza",w.Metropolis*above*(1-.5*night)) S.layer("plant",w.Metropolis>.02 and 1 or 0,1,B.Regions.Metropolis.Center+V(10,12,30)) S.layer("grid",w.Metropolis*.8) S.layer("field",w.Metropolis*night)
  S.layer("pad",S.off("theme") and 0 or S.padLevel,.98)
  local function around(r,y) local a=rng:NextNumber(0,6.283) return eye+V(math.cos(a)*r,y or rng:NextNumber(-10,12),math.sin(a)*r) end
  local function on(id,y) local r=B.Regions[id] return r.Center+V(rng:NextNumber(-.4,.4)*r.Size.X,y,rng:NextNumber(-.4,.4)*r.Size.Z) end
  if w.Ice>.1 and every("ice",7,19,t) then S.play("icecrack",{at=around(70),pitch=rng:NextNumber(.55,.95),vol=w.Ice}) end
  if w.Ice>.3 and every("storm",40,90,t) then S.play("thunder",{at=around(300,80),pitch=.8}) end
  if w.Jungle>.15 and day>.3 and every("chirp",5,13,t) then S.play(rng:NextNumber()<.75 and "chirp" or "monkey",{at=on("Jungle",30)}) end
  if w.Jungle>.15 and night>.4 and every("frog",3,9,t) then S.play("frog",{at=on("Jungle",11)}) end
  if w.Metropolis>.12 then
   if every("train",26,52,t) then S.play("train",{at=on("Metropolis",38)}) end
   if every("hover",4,10,t) then S.play("hover",{at=on("Metropolis",12)}) end
   if every("door",7,17,t) then S.play("door",{at=on("Metropolis",12)}) end
  end
  if (w.Start>.2 or w.Ice>.2) and every("horn",60,140,t) then S.play("horn",{at=around(220,0),pitch=.8}) end
  if uw>.5 and depth>.45 and every("creak",22,55,t) then S.play("creak",{at=around(110),pitch=rng:NextNumber(.3,.45),vol=depth}) end
  if uw>.5 and every("blip",3,9,t) then S.play("blip",{at=around(16)}) end
  -- faune : au plus une nouvelle voix par battement, avec repos par animal
  if t>heard then
   heard=t+.35
   for a in pairs(O.swim) do
    if a.cf and (cool[a] or 0)<t then
     local p=a.cf.Position local d=(p-eye).Magnitude local k=a.k
     local n,lo,hi,pitch
     if k==12 and d<470 then n,lo,hi,pitch="whale",13,30,rng:NextNumber(.42,.62)
     elseif k==11 and d<150 then n,lo,hi="dolphin",5,14
     elseif k==16 and d<140 then n,lo,hi,pitch="dolphin",9,20,.6
     elseif k==13 and d<120 then n,lo,hi,pitch="seal",6,16,rng:NextNumber(.55,.75)
     elseif (k==5 or k==10 or k==14 or k==16) and d<34 then n,lo,hi,pitch="hulk",6,14,k==5 and .8 or .6
     elseif k==8 and d<26 then n,lo,hi="crab",2.5,7
     elseif k==6 and d<26 then n,lo,hi="jelly",3,9
     elseif (k<4 or k==17) and d<24 then n,lo,hi,pitch="shoal",3,8,1.5 end
     if n then cool[a]=t+rng:NextNumber(lo,hi) S.play(n,{at=p,pitch=pitch}) break end
    end
   end
   for _,b in ipairs(O.birds or {}) do
    if b.o and b.cf and (cool[b] or 0)<t then
     local n=b.kind=="Gull" and "gull" or b.kind=="Penguin" and "penguin" or b.kind=="Toucan" and "chirp" or b.kind=="Parrot" and "chirp" or b.kind=="SkyDrone" and "buzz"
     cool[b]=t+rng:NextNumber(9,26)
     if n then S.play(n,{at=b.cf.Position,pitch=b.kind=="Toucan" and .7 or b.kind=="Penguin" and 1.3 or 1}) break end
    end
   end
  end
  -- nage, d'apres la vitesse reelle
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if root then
   local v=root.AssemblyLinearVelocity
   local now=v.Magnitude
   local inWater=root.Position.Y<8.5
   S.layer("glide",inWater and math.clamp(now/42,0,1.2) or 0,.72+math.clamp(now/70,0,.7))
   if inWater and now>5 and t-lastStroke>math.clamp(.95-now/62,.24,.95) then lastStroke=t S.play("stroke",{vol=.5+now/50,pitch=.9+now/80}) end
   local run=now>38
   if run and not sprint then S.play("boost") end sprint=run
   if speed-now>13 then S.play("brake") end
   if now>9 then local dir=v.Unit if heading:Dot(dir)<.72 and t>(nextEvent.turn or 0) then nextEvent.turn=t+.9 S.play("turn",{vol=now/40}) end heading=heading:Lerp(dir,.35) end
   if was~=nil and was~=inWater then
    if inWater then S.play(math.abs(v.Y)>16 and "dive" or "plop",{vol=.6+math.abs(v.Y)/40}) else S.play("surface",{vol=.6+math.abs(v.Y)/40}) end
   end
   was=inWater
   if O.grass and now>6 and t>rustle then rustle=t+rng:NextNumber(.9,1.8) S.play("weeds",{vol=math.min(1.2,now/28)}) end
   speed=now
  end
  -- peche : tout suit la tension mesuree par le serveur
  S.layer("reel",(fishing.phase=="tension" and .5+.6*fishing.tension) or 0,.75+1.1*fishing.tension)
  S.layer("nylon",fight and math.clamp((fishing.tension-.42)*2.1,0,1.2) or 0,.9+1.3*fishing.tension)
  if fight then
   local T=fishing.tension
   if t>fishing.pulse then fishing.pulse=t+math.clamp(.95-.72*T,.24,.95) S.play("pulse",{vol=.35+.9*T,pitch=.8+.35*T,exact=true}) end
   if T>.85 and t>(fishing.beep or 0) then fishing.beep=t+.34 S.play("alarm",{pitch=1+T*.3,exact=true}) end
  end
  -- terrariums : filtres par le verre tant qu'on est dehors
  local best,bd
  for i,c in ipairs(cfg.Plots) do local d=(c-eye).Magnitude if not bd or d<bd then best,bd=i,d end end
  local city=S.zones and S.zones[best]
  local inside=bd and bd<cfg.TerrariumRadius or player:GetAttribute("FAHObserve")
  local g=inside and 0 or 1
  townEq.HighGain+=((-24*g)-townEq.HighGain)*math.min(1,step*3) townEq.MidGain+=((-9*g)-townEq.MidGain)*math.min(1,step*3)
  local crowd=city and city.walkers and #city.walkers or 0
  local present=crowd>0 and bd<150 and math.clamp(.35+crowd/14,0,1) or 0
  local age=city and city.age or 1
  local center=best and cfg.Plots[best]+V(0,8,0) or eye
  S.layer("hearth",age==1 and present or 0,1,center) S.layer("mill",age==2 and present or 0,1,center) S.layer("core",age==3 and present or 0,.8,center)
  if present>0 and t>(nextEvent.job or 0) then
   nextEvent.job=t+rng:NextNumber(.5,1.9)*(12/math.clamp(crowd,4,16))
   local a=city.walkers[rng:NextInteger(1,crowd)]
   local part=a.look and a.look.groups and a.look.groups[1] and a.look.groups[1][1]
   local pair=jobsound[(a.job or 0)+1]
   if part and pair then S.play(pair[rng:NextInteger(1,2)],{at=part.Position,pitch=age==3 and 1.2 or age==2 and .95 or 1}) end
  end
  S.info={zone=zone,uw=uw,depth=depth,voices=S.active,night=night,cave=cave}
 end
 game.RunService.Heartbeat:Connect(function(dt)
  S.clock+=dt acc+=dt
  Theme.step(dt,(O.A.zone(workspace.CurrentCamera.CFrame.Position)),O.light<.4,fishing.phase=="tension",fishing.tension,false)
  if acc<.06 then return end
  local step=math.min(.3,acc) acc=0
  tick(S.clock,step)
 end)
end
return S
