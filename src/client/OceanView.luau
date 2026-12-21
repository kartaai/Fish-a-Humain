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
local function scatter()
 for i=-2,2 do
  add(V(311+i*19,-168,75+i*5),"TidePlant4",1.65,i,"plant")
  add(V(338+i*19,-168,116),"Prisms",1,i,"rock")
  add(V(614+i*24,-168,164),"Spire"..(i%3),.64,i,"rock")
  add(V(134+i*22,-168,-386),"Prisms",1.46,i,"rock")
  add(V(234+i*22,-168,310),"Roots",.84,i,"rock")
 end
 local rng=Random.new(771)
 local r=function(a,b) return rng:NextNumber(a,b) end
 for _,s in ipairs(A.sites) do add(s.p,s.key,s.s,s.yaw,"site",1,s) end
 local geo={"Boulders","StoneGate","Mesa","Grotto","Seamount","Ravine","Prisms","Escarpment"}
 for x=-844,732,38 do
  for z=-739,735,38 do
   local p=V(x+r(-14,14),-168,z+r(-14,14))
   if not A.safe(p,12) then continue end
   local n=math.noise(x/145,z/145,.17)
   local reg=A.zone(p)
   local k=n>.13 and 0 or n<-.2 and 8 or rng:NextInteger(1,7)
   if reg=="Ice" then k=rng:NextInteger(4,5) elseif reg=="Metropolis" then k=rng:NextInteger(4,8) end
   local dust=r(0,1)
   if dust<.17 and A.safe(p,39) then
    add(p,geo[rng:NextInteger(1,#geo)],r(.6,1.18),r(0,6),"rock")
   else
    add(p,n<.03 and "Atoll"..rng:NextInteger(0,4) or "TidePlant"..k,r(.87,1.79),r(0,6),n<.03 and "reef" or "plant")
   end
   for j=1,3 do
    local q=p+V(r(-19,19),0,r(-19,19))
    if not A.safe(q,11) then continue end
    if j==3 and dust>.48 then add(q,dust>.74 and "Conch" or "SeaStar",r(.45,1.37),r(0,6),"shell",2)
    else add(q,"TidePlant"..(j==1 and k or rng:NextInteger(1,8)),r(.62,1.34),r(0,6),"plant",j) end
   end
  end
 end
end
local function load()
 scatter()
 local tickN=0
 while task.wait(.29) do
  local eye=workspace.CurrentCamera.CFrame.Position
  local quality=P.effective
  local radius=({176,234,290,344})[quality]
  local build={}
  for _,t in pairs(tiles) do
   local d=(t.p-eye).Magnitude
   if d<radius+70 or t.on then
    local lod=d>radius+64 and 0 or d>radius and -1 or d<radius*.65 and quality or 1
    t.on=lod~=0
    for _,v in ipairs(t.items) do
     local wanted=lod>=v.l or (lod~=0 and v.site)
     if wanted and not v.o and kit:FindFirstChild(v.k) then
      v.dist=d table.insert(build,v)
     elseif not wanted and v.o then
      O.beds[v.o]=nil v.o:Destroy() v.o=nil
     end
    end
   end
  end
  table.sort(build,function(a,b) return a.dist<b.dist end)
  for i,v in ipairs(build) do
   local p=O.floor(v.p)
   local cf=C(p-V(0,.27,0))*R(0,v.y,0)
   local o=make(root,v.k,cf,v.s)
   v.o=o v.cf=cf
   if v.k=="SeaTube" then tunnel(o,cf,v.s) end
   if v.kind=="plant" or v.kind=="reef" then
    o.Color=Color3.fromHSV((v.y*.13)%1,.14,1)
   end
   if v.kind=="plant" or v.kind=="reef" or v.kind=="rock" or v.site then O.beds[o]=v end
   if v.site then o:SetAttribute("Info",v.site.name) end
   if i%12==0 then task.wait() end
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
end
return O
