-- Vie en surface : oiseaux, manchots, papillons et drones. Un seul battement pour tous, aucun Humanoid, rien au serveur.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
-- espece : modele, numero dans le carnet (Atlas.animals), echelle, charniere d'aile, vitesse de battement
local kinds={
 Gull={19,1.25,.34,6.5,"glide"},Penguin={20,1.5,.7,2.4,"walk"},Toucan={21,1.35,.34,9,"glide"},
 Parrot={22,1.3,.34,11,"glide"},Butterfly={23,1.15,.04,13,"flutter"},SkyDrone={24,1.5,0,40,"hover"},
}
local flocks={
 Start={{"Gull",7},{"Butterfly",5}},Ice={{"Penguin",9},{"Gull",4}},
 Jungle={{"Toucan",5},{"Parrot",6},{"Butterfly",8}},Metropolis={{"SkyDrone",8},{"Gull",2}},
}
return function(O)
 local B=require(game.ReplicatedStorage.FishAHuman.Biomes)
 local kit=game.ReplicatedStorage:WaitForChild("LagoonKit")
 local birds={}
 local rng=Random.new(58)
 for id,list in pairs(flocks) do
  for _,v in ipairs(list) do for i=1,v[2] do
   table.insert(birds,{id=id,kind=v[1],i=i,t=rng:NextNumber(0,90),r=rng:NextNumber(.45,1),h=rng:NextNumber(0,1)})
  end end
 end
 O.birds=birds
 local yaw={Ice=0,Jungle=math.pi,Metropolis=-math.pi/2,Start=0}
 local function pose(b,t)
  local k=kinds[b.kind]
  local reg=B.Regions[b.id]
  local home=C(reg.Center+V(0,10,0))*R(0,yaw[b.id],0)
  local mode=k[5]
  if mode=="glide" then
   local u=(t+b.t*3)*(.13+.05*b.r)*(b.i%2==0 and 1 or -1)
   local rad=(58+34*b.r)
   local dir=b.i%2==0 and 1 or -1
   local p=V(cos(u)*rad*1.15,24+26*b.h+3*sin(t*.5+b.t),sin(u)*rad)
   return home*CFrame.lookAt(p,p+V(-sin(u)*dir,.12*cos(t*.5+b.t),cos(u)*dir))*R(0,0,-dir*.32),sin(t*.4+b.t)>.1 and .12 or 1
  elseif mode=="flutter" then
   local u=t*.35+b.t
   local p=V((b.i-3.5)*14+7*sin(u*1.3),3.4+1.8*sin(u*2.7),7+5*cos(u))
   return home*CFrame.lookAt(p,p+V(cos(u*1.3),.1,-sin(u)*.8)),1
  elseif mode=="walk" then
   -- dandinement en file le long de la banquise
   local span=112
   local s=(t*1.5+b.i*7.4+b.t*.2)%(span*2)
   local x=s<span and s or span*2-s
   local dir=s<span and 1 or -1
   local pause=sin(t*.23+b.t)>.72
   local p=V(x-span/2,.12,51.4+1.4*sin(b.i*2.1))
   return home*CFrame.lookAt(p,p+V(dir,0,pause and 1.6 or 0))*R(0,math.pi,.13*sin(t*6+b.i)),.5
  end
  local u=t*.22+b.t
  local p=V(62*sin(u+b.i),15+14*b.h+2*sin(t*.8+b.i),12*cos(u*1.7+b.i)+10)
  return home*CFrame.lookAt(p,p+V(cos(u+b.i),-.08,-.6*sin(u*1.7+b.i))),1
 end
 local acc=0
 game.RunService.Heartbeat:Connect(function(dt)
  acc+=dt
  if acc<1/({12,20,28,34})[O.P.effective] then return end
  acc=0
  local t=workspace:GetServerTimeNow()%86400
  local eye=workspace.CurrentCamera.CFrame.Position
  local reach=150+O.P.effective*45
  for _,b in ipairs(birds) do
   local k=kinds[b.kind]
   local away=(B.Regions[b.id].Center-eye).Magnitude
   local show=away<reach+60 and (b.i<=2+O.P.effective*2) and eye.Y>-30
   if not show then
    if b.o then b.o:Destroy() b.l:Destroy() b.w:Destroy() b.o=nil end
    continue
   end
   if not b.o then
    if not (kit:FindFirstChild(b.kind) and kit:FindFirstChild(b.kind.."WingL") and kit:FindFirstChild(b.kind.."WingR")) then continue end
    b.o=O.make(O.root,b.kind,C(0,-400,0),k[2]) b.l=O.make(O.root,b.kind.."WingL",C(0,-400,0),k[2]) b.w=O.make(O.root,b.kind.."WingR",C(0,-400,0),k[2])
   end
   local cf,beat=pose(b,t)
   b.cf=cf
   b.o:PivotTo(cf)
   local s=k[2]
   if k[5]=="hover" then
    b.l:PivotTo(cf) b.w:PivotTo(cf)
    b.l.Transparency=.3+.3*sin(t*40) b.w.Transparency=.3-.3*sin(t*40)
   else
    local flap=O.P.motion and sin(t*k[4]+b.t)*(k[5]=="flutter" and 1.1 or k[5]=="walk" and .3 or .62)*beat or .1
    local y=k[5]=="walk" and 1.85*s or .1*s
    b.l:PivotTo(cf*C(-k[3]*s,y,0)*R(0,0,-flap)) b.w:PivotTo(cf*C(k[3]*s,y,0)*R(0,0,flap))
   end
  end
 end)
end
