local A=require(game.ReplicatedStorage.FishAHuman.Atlas)
local P=require(script.Parent.UI.Preferences)
local make=require(script.Parent.LagoonMesh)
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local O={A=A,P=P,make=make,beds={},swim={},clock=0,light=1}
local kit=game.ReplicatedStorage:WaitForChild("LagoonKit")
local root=Instance.new("Folder",workspace)
root.Name="Pelagic"
O.root=root
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.Terrain}
params.IgnoreWater=true
function O.floor(p)
 local hit=workspace:Raycast(V(p.X,-61,p.Z),V(0,-135,0),params)
 return hit and hit.Position or p
end
local tiles={}
local function add(p,k,s,yaw,kind,level,site)
 local x,z=math.floor(p.X/84),math.floor(p.Z/84)
 local key=x*100+z
 local t=tiles[key] or {p=V((x+.5)*84,-146,(z+.5)*84),items={}}
 tiles[key]=t
 table.insert(t.items,{p=p,k=k,s=s,y=yaw,kind=kind,l=level or 1,site=site})
end
O.add=add
local function tunnel(o,cf,s)
 for i=-4,4 do
  local glass=Instance.new("Part")
  glass.Name="Verrière" glass.Material=Enum.Material.Glass glass.Transparency=.74 glass.Color=Color3.fromRGB(105,225,249)
  glass.Anchored=true glass.CanCollide=false glass.CanTouch=false glass.CanQuery=false
  glass.Size=V(4.72,.24,25)*s glass.CFrame=cf*C(0,7*s,0)*R(0,0,i*math.pi/6)*C(0,8.48*s,0)
  glass.Parent=o
 end
end
-- Chaque biome a ses propres jardins. Une piece = un parterre entier modelise dans Blender (un seul appel de dessin).
local beds={
 Start={forest={"KelpGrove0","KelpGrove1","Meadow1"},reef={"CoralGarden0","CoralGarden1","CoralGarden2","AnemoneBed","SpongeTowers","SeaFanGrand"},field={"Meadow0","Meadow1","Meadow2","Meadow0","ShellGarden"}},
 Ice={forest={"BloomGrove","SpiralGarden","Meadow3"},reef={"Geode0","CoralGarden2","Geode1","GlowCaps"},field={"Meadow3","Meadow1","BoulderField","GlowCaps","Geode0"}},
 Jungle={forest={"KelpGrove0","KelpGrove1","KelpGrove0"},reef={"CoralGarden0","CoralGarden1","SeaFanGrand","AnemoneBed","SpongeTowers"},field={"Meadow1","Meadow2","Meadow1","SpiralGarden","ShellGarden"}},
 Metropolis={forest={"BloomGrove","SpiralGarden","BloomGrove"},reef={"CoralGarden3","Geode1","Geode2","GlowCaps"},field={"Meadow3","GlowCaps","Meadow3","BoulderField","SpiralGarden"}},
}
local relief={"CliffWall0","CliffWall1","Pinnacle0","Pinnacle1","Plateau","Arch1","Boulders","Mesa","Seamount","Escarpment"}
local single={Start={"TidePlant1","TidePlant2","TidePlant3","TidePlant6","TidePlant7"},Ice={"TidePlant4","TidePlant5","TidePlant8"},Jungle={"TidePlant0","TidePlant1","TidePlant7","TidePlant5"},Metropolis={"TidePlant4","TidePlant5","TidePlant8"}}
local big={Geode0=true,Geode1=true,Geode2=true,BoulderField=true}
local function scatter()
 for i=-2,2 do
  add(V(338+i*19,-168,116),"Prisms",1,i,"rock")
  add(V(614+i*24,-168,164),"Spire"..(i%3),.64,i,"rock")
  add(V(134+i*22,-168,-386),"Prisms",1.46,i,"rock")
  add(V(234+i*22,-168,310),"Roots",.84,i,"rock")
 end
 local rng=Random.new(771)
 local r=function(a,b) return rng:NextNumber(a,b) end
 local function pick(t) return t[rng:NextInteger(1,#t)] end
 for _,s in ipairs(A.sites) do
  add(s.p,s.key,s.s,s.yaw,"site",1,s)
  -- ecrin de vegetation autour de chaque lieu remarquable (zone exclue du semis general)
  local set=beds[s.region]
  local ringR=(s.r or 17)+3
  local n=math.floor(ringR/4.2)
  for i=1,n do
   local a=i/n*6.283+s.p.X
   local kind=i%3==0 and "reef" or "field"
   local k=pick(set[kind])
   if i%5~=0 then add(s.p+V(math.cos(a)*ringR,0,math.sin(a)*ringR),k,r(.7,1.05),r(0,6.28),big[k] and "rock" or kind=="reef" and "reef" or "bed") end
  end
 end
 for x=-850,738,33 do
  for z=-748,746,33 do
   local p=V(x+r(-9,9),-168,z+r(-9,9))
   if not A.safe(p,13) then continue end
   local reg=A.zone(p)
   local n=math.noise(x/150,z/150,.17)
   -- passages degages : rubans ou rien ne depasse, pour circuler librement
   local lane=math.abs(math.noise(x/210,z/210,7.3))<.055
   local kind=lane and "field" or n>.15 and "forest" or n<-.08 and "reef" or "field"
   if not lane and r(0,1)<.105 and A.safe(p,34) then
    add(p,pick(relief),r(.7,1.25),r(0,6.28),"rock")
   else
    local k=lane and (r(0,1)<.5 and "ShellGarden" or "Meadow0") or pick(beds[reg][kind])
    add(p,k,r(.82,1.3),r(0,6.28),big[k] and "rock" or kind=="reef" and "reef" or "bed")
   end
   for j=1,2 do
    local q=p+V(r(-17,17),0,r(-17,17))
    if A.safe(q,11) then
     local dust=r(0,1)
     if dust>.86 then add(q,dust>.93 and "Conch" or "SeaStar",r(.6,1.4),r(0,6.28),"shell",2)
     elseif dust>.74 then add(q,"Atoll"..rng:NextInteger(0,4),r(.7,1.3),r(0,6.28),"reef",2)
     elseif not lane or j==1 then add(q,pick(single[reg]),r(.62,1.4),r(0,6.28),"plant",j) end
    end
   end
  end
 end
end
local function load()
 scatter()
 while task.wait(.29) do
  local eye=workspace.CurrentCamera.CFrame.Position
  local quality=P.effective
  local radius=({168,226,286,340})[quality]
  local fine=({62,96,136,184})[quality] -- au-dela : version lointaine (suffixe _L)
  local build={}
  for _,t in pairs(tiles) do
   local d=(t.p-eye).Magnitude
   if d<radius+90 or t.on then
    t.on=false
    for _,v in ipairs(t.items) do
     local e=(v.p-eye).Magnitude-(v.site and 70 or 0)
     local reach=v.l>1 and (quality>1 and fine*1.1 or 0) or radius
     local wanted=e<reach or (v.o~=nil and e<reach+34)
     if not wanted then
      if v.o then O.beds[v.o]=nil v.o:Destroy() v.o=nil v.cut=nil end
      continue
     end
     t.on=true
     local cut=e>fine+(v.cut==false and 18 or 0)
     if kit:FindFirstChild(v.k) and (not v.o or v.cut~=cut) then
      if v.o and not kit:FindFirstChild(v.k.."_L") then v.cut=cut continue end
      v.dist=e v.next=cut table.insert(build,v)
     end
    end
   end
  end
  table.sort(build,function(a,b) return a.dist<b.dist end)
  for i,v in ipairs(build) do
   if i>110 then break end -- le reste au prochain passage, le plus proche d'abord
   v.cf=v.cf or C(O.floor(v.p)-V(0,v.site and .6 or .3,0))*R(0,v.y,0)
   local key=v.next and kit:FindFirstChild(v.k.."_L") and v.k.."_L" or v.k
   local o=make(root,key,v.cf,v.s,not v.next and P.shadows and quality>2)
   if v.o then O.beds[v.o]=nil v.o:Destroy() end
   v.o=o v.cut=v.next
   if v.k=="SeaTube" then tunnel(o,v.cf,v.s) end
   if v.kind=="plant" or v.kind=="reef" or v.kind=="bed" then
    v.tint=Color3.fromHSV((v.y*.13)%1,.13,1)
    o.Color=v.tint
   end
   O.beds[o]=v
   if v.site then o:SetAttribute("Info",v.site.name) end
   if i%10==0 then task.wait() end
  end
 end
end
function O.start()
 O.flow=A.flow
 task.spawn(require(script.Parent.WaterLight),O)
 require(script.Parent.Soundscape).start(O)
 task.spawn(require(script.Parent.Tides),O)
 task.spawn(require(script.Parent.Coasts),O)
 task.spawn(load)
 task.spawn(require(script.Parent.Shoals),O)
 task.spawn(require(script.Parent.Skylife),O)
 task.spawn(require(script.Parent.Sightings),O)
end
return O
