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

--NEXT
return function(O)
 local states={}
 local function build(id,cf,state)
  local function add(key,x,y,z,s,yaw,kind)
   local f=cf*C(x,y,z)*R(0,yaw or 0,0)
   local obj=O.make(state.root,key,f,s,O.P.shadows)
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
