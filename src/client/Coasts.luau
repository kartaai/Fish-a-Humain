local B=require(game.ReplicatedStorage.FishAHuman.Biomes)
local A=require(game.ReplicatedStorage.FishAHuman.Atlas)
local cfg=require(game.ReplicatedStorage.FishAHuman.Config)
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local layouts={}
local function layout(id,def) layouts[id]=def end
layout("Ice",function(add)
 for j=-1,1 do add("SnowRange",j*46,0,-43,1.1+j*.16,j*.17) end
 for i=1,6 do
  local x=(i-3.5)*22
  add(({"SnowGarden","SnowInn","SnowLab","SnowInn","SnowLab","SnowLab"})[i],x,0,-5,1.15)
  add(cfg.JobOrder[i],x,.46,3.8,1.56)
  add(i%2==1 and "SnowInn" or "SnowLab",x+5,4,-24,1.19)
 end
 for i=-6,6 do
  add("Berg",i*11,-3.3,54+math.sin(i)*2,.36+.084*math.cos(i*3),i)
  add("Fir",i*10,0,-13+(i%3)*3,1+math.sin(i)*.27,i)
 end
 for _,j in ipairs({-1,1}) do
  for i=0,4 do add("Fir",j*71,0,i*10,.89+math.sin(i)*.26,i) end
 end
 for i=-1,1 do add("Pier",i*46-6,-2,56,1) end
 for _,j in ipairs({-1,1}) do for i=1,4 do add("Berg",j*(76+i*10),-4,10+i*20,1+i*.12,i,"bob") end end
end)

layout("Jungle",function(add)
 add("SunTemple",0,3,-23,1.33)
 for _,s in ipairs({-1,1}) do
  add("Karst",s*47,0,-36,1.19)
  add("Falls",s*41,0,-26,1.16,0,"fall")
  add("VineBridge",s*24,9,-9,1.23)
  for j=0,5 do add("Canopy",s*(j==2 and 21 or 67),0,-39+j*9,.91+j*.09,j) end
  for i=1,3 do
   local x=s*(i*17+2)
   local z=2-math.abs(i-2)*5
   add("Stilts",x,0,z,.86)
   add("Lodge",x,5,z,.86)
   add(cfg.JobOrder[i+(s==1 and 3 or 0)],x,5.3,z+5.51,1.12)
  end
  for j=1,4 do add("Roots",s*73,-11,j*16-15,.66,j) end
 end
 for j=-5,5 do
  add("Hibiscus",j*13,.05,11+math.sin(j)*1.3,1,j*.068)
  if math.abs(j)%2==1 then add("Hibiscus",j*13,0,49,.73,j*.31) end
 end
 for j=-4,3 do add("Beachlet",j*18,0,53+math.cos(j)*2,1.08) end
 for _,s in ipairs({-1,1}) do
  for i=0,3 do add("Canopy",s*74,0,7+i*14,.77+i*.08,i) end
  add("VineBridge",s*38,4,8,1.12)
 end
end)
layout("Metropolis",function(add)
 for i=1,6 do
  local x=(i-3.5)*24
  add("Kiosk",x,0,-1,1)
  add(cfg.JobOrder[i],x,1.1,8,1.82)
  add("Holo",x,20,1,1,0,"holo")
  add("Spire"..(i%3),x,0,-23,1+.22*math.sin(i))
  add("Spire"..((i+1)%3),x,0,-45,1.4)
 end
 for i=-1,1 do
  add("Terminal",i*46,0,58,.93)
  add("Skywalk",i*42,25,-13,1)
  add("Skywalk",i*42,37,-25,1)
 end
 add("Railcar",0,28,-13,1,0,"train")
end)
--NEXT
return function(O)
 local states={}
 local function build(id,cf,state)
  local function add(key,x,y,z,s,yaw,kind)
   local f=cf*C(x,y,z)*R(0,yaw or 0,0)
   local obj=O.make(state.root,key,f,s,O.P.shadows)
   if key=="Holo" then obj.Material=Enum.Material.Neon obj.Transparency=.14 end
   if kind then table.insert(state,{obj,f,kind}) end
   task.wait()
  end
  layouts[id](add)
  state.ready=true
 end
 while task.wait(.095) do
  local eye=workspace.CurrentCamera.CFrame.Position
  local t=os.clock()
  for id in pairs(layouts) do
   local r=B.Regions[id]
   local d=(eye-r.Center).Magnitude
   local state=states[id]
   if d<350+O.P.effective*82 and not state then
    state={root=Instance.new("Folder",O.root)}
    state.root.Name=id states[id]=state
    local yaw=id=="Ice" and 0 or id=="Jungle" and math.pi or -math.pi/2
    task.spawn(build,id,C(r.Center+V(0,10,0))*R(0,yaw,0),state)
   elseif state and state.ready then
    if d>435+O.P.effective*82 then state.root:Destroy() states[id]=nil
    elseif d<260 and O.P.motion and not O.P.reduced then
     for i,v in ipairs(state) do
      local obj,f,kind=v[1],v[2],v[3]
      if kind=="bob" then obj:PivotTo(f*C(0,math.sin(t*.62+i)*.76,0)*R(.025*math.cos(t+i),0,0))
      elseif kind=="fall" then obj:PivotTo(f*C(0,-(t*9)%4,0))
      elseif kind=="holo" then obj:PivotTo(f*C(0,math.sin(t*1.3+i)*.8,0)*R(0,.35*math.sin(t+i),0))
      elseif kind=="train" then obj:PivotTo(f*C(math.sin(t*.19)*59,0,0)) end
     end
    end
   end
  end
 end
end
