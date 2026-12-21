local B=require(game.ReplicatedStorage.FishAHuman.Biomes)
local A=require(game.ReplicatedStorage.FishAHuman.Atlas)
local cfg=require(game.ReplicatedStorage.FishAHuman.Config)
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local layouts={}
local function layout(id,def) layouts[id]=def end
local function each(fn) for i,job in ipairs(cfg.JobOrder) do fn(i,job) end end
layout("Ice",function(add)
 add("IceCoast",0,-89,0,1) add("IceGround",0,0,0,1)
 for j=-1,1 do add("SnowRange",j*46,0,-43,1.1+j*.16,j*.17) end
 local shops={"SnowGarden","SnowDiner","SnowStudio","SnowForge","SnowOptic","SnowDome"}
 each(function(i,job)
  local x=(i-3.5)*22
  add(shops[i],x,0,-5,i==1 and 1.1 or 1.12)
  add("Emblem"..job,x+8.6,0,4.6,.72)
  add(job,x-3,.46,5.4,1.56)
  add(i%2==1 and "SnowInn" or "Igloo",x+6,i%2==1 and 2 or 0,-25,1.12)
 end)
 for i=-6,6 do
  add("Berg",i*11,-3.3,57+math.sin(i)*2,.3+.07*math.cos(i*3),i)
  add("Fir",i*10,0,-15+(i%3)*2,1+math.sin(i)*.27,i)
 end
 for _,j in ipairs({-1,1}) do
  for i=0,4 do add("Fir",j*71,0,i*10,.89+math.sin(i)*.26,i) end
  add("Snowman",j*33,0,8.4,.95,-j*.3)
  add("Trawler",j*25,-3.6,96,1,j*1.1,"sail")
 end
 add("Snowman",3,0,9,1.15)
 for i=-1,1 do add("Pier",i*46-6,-2,57,1) end
 for _,j in ipairs({-1,1}) do for i=1,4 do add("Berg",j*(84+i*10),-4,10+i*20,1+i*.12,i,"bob") end end
 add("PolarLight",102,-1.6,4,1.25)
end)

layout("Jungle",function(add)
 add("JungleCoast",0,-89,0,1) add("JungleGround",0,0,0,1)
 add("SunTemple",0,3,-23,1.33)
 for _,s in ipairs({-1,1}) do
  add("Karst",s*47,0,-36,1.19)
  add("Falls",s*41,0,-26,1.16,0,"fall")
  add("TreeHouse",s*31,0,-42,1.02,s)
  add("VineBridge",s*24,9,-9,1.23)
  add("Totem",s*7,0,3.4,.72)
  add("JungleMarket",s*66,0,5,1,-s*.2)
  add("Canoe",s*20,-3.1,92,1.1,s*1.2,"sail")
  add("GiantBloom",s*60,0,-6,1,s) add("GiantBloom",s*14,0,-2,.8,s*2)
  for j=0,5 do add("Canopy",s*(j==2 and 21 or 67),0,-39+j*9,.91+j*.09,j) end
  for i=1,3 do
   local x=s*(i*17+2)
   local z=2-math.abs(i-2)*5
   local job=cfg.JobOrder[i+(s==1 and 3 or 0)]
   add("Stilts",x,0,z,.86)
   add("Lodge",x,5,z,.86)
   add(job,x,5.3,z+5.51,1.12)
   add("Emblem"..job,x+s*7.4,0,z+8,.66)
  end
  for j=1,4 do add("Roots",s*73,-11,j*16-15,.66,j) end
  for j=0,4 do add("GiantFern",s*(70-(j%2)*4),0,-20+j*17,.7+j*.06,j) end
 end
 for j=-3,3 do add("TikiTorch",j*19+4,0,10.4,.9) end
 for j=-5,5 do
  if math.abs(j)%2==1 then add("Hibiscus",j*13,0,50,.73,j*.31) end
 end
 for j=-4,3 do add("Beachlet",j*18,0,53+math.cos(j)*2,1.08) end
 for _,s in ipairs({-1,1}) do
  for i=0,3 do add("Canopy",s*74,0,7+i*14,.77+i*.08,i) end
  add("VineBridge",s*38,4,8,1.12)
 end
end)
layout("Metropolis",function(add)
 add("MetroCoast",0,-89,0,1) add("MetroGround",0,0,0,1)
 local shops={"HydroTower","NeonDiner","Kiosk","RoboFactory","Kiosk","LabDome"}
 each(function(i,job)
  local x=(i-3.5)*24
  add(shops[i],x,.2,0,i==1 and .92 or .9)
  add(job,x-3,.4,8.6,1.82)
  add("Emblem"..job,x+9.5,.3,6.6,.8)
  if shops[i]=="Kiosk" then add("Holo",x,18,1,1,0,"holo") end
  add("Spire"..(i%3),x,0,-29,1+.2*math.sin(i))
  add("Spire"..((i+1)%3),x,0,-50,1.3)
  add("NeonTree",x+12,.2,2,.85,i)
 end)
 for i=-1,1 do
  add("Terminal",i*46,0,61,.93)
  add("Skywalk",i*42,37,-25,1)
  add("Skywalk",i*42,49,-29,1)
 end
 add("RailBeam",0,24.6,-13.6,1.2)
 for _,x in ipairs({-66,-22,22,66}) do add("RailPylon",x,0,-13.6,.86) end
 add("Railcar",0,27.4,-13.6,1,0,"train")
 for i=-3,3 do add("QuayLamp",i*24,.2,57.5,1,math.pi) end
 for _,s in ipairs({-1,1}) do
  add("HoloBoard",s*66,.2,-7,.9,-s*.25)
  add("Hydrofoil",s*23,-3.2,98,1.2,s*1.2,"sail")
  for i=1,3 do add(i==2 and "HoverBus" or "HoverCar",i*46,.75,14+s*2.7,.82,-s*math.pi/2,s>0 and "right" or "left") end
  for i=1,2 do add("HoverCar",i*70,.75,-11+s*2.4,.82,-s*math.pi/2,s>0 and "right" or "left") end
 end
end)
--NEXT
local lamps={QuayLamp={"6FE8FF",8},NeonTree={"5BFFDC",8},TikiTorch={"FFB04D",8},PolarLight={"FFE9A0",36},SnowDiner={"FFC66B",7},HoloBoard={"8B9BFF",13},NeonDiner={"FF7AA8",9},Lodge={"FFC66B",6},Trawler={"FFE0A0",9}}
return function(O)
 O.lamps={}
 local states={}
 local lit
 -- la nuit, la metropole et les lampadaires deviennent lumineux (materiau partage, pas une lumiere par fenetre)
 local function shine(state)
  for _,v in ipairs(state.town or {}) do v.Material=lit and Enum.Material.Neon or Enum.Material.SmoothPlastic v.Color=lit and Color3.fromRGB(150,154,176) or Color3.new(1,1,1) end
 end
 local function build(id,cf,state)
  local function add(key,x,y,z,s,yaw,kind)
   local f=cf*C(x,y,z)*R(0,yaw or 0,0)
   local obj=O.make(state.root,key,f,s,O.P.shadows)
   if key=="Holo" then obj.Material=Enum.Material.Neon obj.Transparency=.14 end
   local lamp=lamps[key]
   if (id=="Metropolis" and (key:find("^Spire") or key=="Skywalk" or key=="RailBeam" or key=="HoloBoard" or key=="NeonTree" or key=="Kiosk")) or key=="QuayLamp" or key=="TikiTorch" then
    state.town=state.town or {} table.insert(state.town,obj)
   end
   if lamp then O.lamps[obj]=lamp end
   if kind then table.insert(state,{obj,f,kind,V(x,y,z)}) end
   task.wait()
  end
  layouts[id](add)
  state.ready=true
  shine(state)
 end
 while task.wait(.095) do
  local eye=workspace.CurrentCamera.CFrame.Position
  local t=os.clock()
  local dark=O.light<.42 and O.P.lights and not O.P.reduced
  if dark~=lit then lit=dark for _,state in pairs(states) do if state.ready then shine(state) end end end
  for id in pairs(layouts) do
   local r=B.Regions[id]
   local d=(eye-r.Center).Magnitude
   local state=states[id]
   if d<350+O.P.effective*82 and not state then
    state={root=Instance.new("Folder",O.root)}
    state.root.Name=id states[id]=state
    local yaw=id=="Ice" and 0 or id=="Jungle" and math.pi or -math.pi/2
    state.cf=C(r.Center+V(0,10,0))*R(0,yaw,0)
    task.spawn(build,id,state.cf,state)
   elseif state and state.ready then
    if d>435+O.P.effective*82 then
     for obj in pairs(O.lamps) do if obj:IsDescendantOf(state.root) then O.lamps[obj]=nil end end
     state.root:Destroy() states[id]=nil
    elseif d<300 and O.P.motion and not O.P.reduced then
     for i,v in ipairs(state) do
      local obj,f,kind=v[1],v[2],v[3]
      if kind=="bob" then obj:PivotTo(f*C(0,math.sin(t*.62+i)*.76,0)*R(.025*math.cos(t+i),0,0))
      elseif kind=="sail" then obj:PivotTo(f*C(7*math.sin(t*.11+i),math.sin(t*.9+i)*.35,5*math.cos(t*.09+i))*R(.03*math.sin(t*.8+i),.2*math.sin(t*.1+i),.045*math.sin(t*.7+i*2)))
      elseif kind=="right" or kind=="left" then
       local dir=kind=="right" and 1 or -1
       local x=(v[4].X+dir*t*(11+i%3*2)+75)%150-75
       obj:PivotTo(state.cf*C(x,v[4].Y+.12*math.sin(t*3+i),v[4].Z)*R(0,dir*math.pi/2,0))
       obj.Transparency=math.abs(x)>71 and 1 or 0
     elseif kind=="fall" then obj:PivotTo(f*C(0,-(t*9)%4,0))
      elseif kind=="holo" then obj:PivotTo(f*C(0,math.sin(t*1.3+i)*.8,0)*R(0,.35*math.sin(t+i),0))
      elseif kind=="train" then obj:PivotTo(f*C(math.sin(t*.19)*59,0,0)) end
     end
    end
   end
  end
 end
end
